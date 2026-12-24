// Funcția „recognize-equipment”: o poză pregătită pe telefon intră, un tip de aparat iese.
//
// Ordinea verificărilor (fiecare se oprește înainte de pasul care costă):
// 1. configurarea din secrete (modelul, regiunea doar „eu”, proiectul, cheia); fără ea, același
//    „not_configured” pentru oricine;
// 2. sesiunea: `/auth/v1/user` cu tokenul utilizatorului;
// 3. cererea și poza: JSON `{image, profile}`, JPEG de cel mult 1024 px, fără EXIF, cel mult 1,5 MB;
// 4. `begin_equipment_recognition()` cu tokenul utilizatorului: acordul și limita de 30 pe zi;
// 5. modelul pe Vertex AI;
// 6. validarea răspunsului, cu aceleași reguli ca tool/vision_eval.
//
// Poza nu se scrie nicăieri: nici în Storage, nici în jurnal, nici în erori. Jurnalul primește doar
// coduri fixe și numere; aplicația primește doar coduri fixe.

import {
  type Answer,
  InvalidAnswer,
  parseModelAnswer,
  type Profile,
  userPrompt,
} from "../_shared/equipment_recognition.ts";
import { type Config, readConfig } from "./config.ts";
import { inspectJpeg, JpegRejected, MAX_BYTES } from "./jpeg.ts";
import { type Fetch, GoogleTokens, ModelCallFailed, type ModelClient, VertexClient } from "./vertex.ts";

export interface LogFields {
  http?: number;
  ms?: number;
  result?: Answer["status"];
  remaining?: number;
}

export interface Deps {
  env: (name: string) => string | undefined;
  fetch: Fetch;
  /** Doar coduri și numere; niciodată poza, corpul cererii sau textul modelului. */
  log: (event: string, fields?: LogFields) => void;
  /** Pentru teste: un model fals în locul celui de pe Vertex AI. */
  model?: (config: Config) => ModelClient;
  now?: () => number;
}

/** Răspunsul spre aplicație (`CloudAnswer` din Dart). */
export interface WireAnswer {
  status: Answer["status"];
  type: string | null;
  alternatives: string[];
  confidence: number;
  remaining: number;
}

const MAX_BODY_CHARS = Math.ceil(MAX_BYTES / 3) * 4 + 1024;
const SUPABASE_TIMEOUT_MS = 5_000;
const BASE64 = /^[A-Za-z0-9+/]*={0,2}$/;

class Refusal extends Error {
  constructor(readonly status: number, readonly code: string, readonly event = code, readonly http?: number) {
    super(code);
  }
}

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" },
  });
}

export function toWire(answer: Answer, remaining: number): WireAnswer {
  return {
    status: answer.status,
    type: answer.type,
    alternatives: answer.status === "unsure" ? answer.alternatives : [],
    confidence: answer.confidence,
    remaining,
  };
}

function bearer(req: Request): string | null {
  const match = /^Bearer\s+(\S+)$/i.exec(req.headers.get("authorization") ?? "");
  return match ? match[1] : null;
}

async function readCapped(req: Request, max: number): Promise<string> {
  const declared = Number(req.headers.get("content-length") ?? "0");
  if (declared > max) throw new Refusal(413, "image_too_large", "body_too_large");
  if (!req.body) return "";
  const reader = req.body.getReader();
  const chunks: Uint8Array[] = [];
  let total = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.length;
    if (total > max) {
      await reader.cancel();
      throw new Refusal(413, "image_too_large", "body_too_large");
    }
    chunks.push(value);
  }
  const all = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    all.set(chunk, offset);
    offset += chunk.length;
  }
  return new TextDecoder("utf-8", { fatal: true }).decode(all);
}

async function readRequest(req: Request): Promise<{ jpeg: Uint8Array; profile: Profile }> {
  let data: unknown;
  try {
    data = JSON.parse(await readCapped(req, MAX_BODY_CHARS));
  } catch (e) {
    if (e instanceof Refusal) throw e;
    throw new Refusal(400, "bad_request", "body_not_json");
  }
  const body = data as Record<string, unknown> | null;
  if (
    typeof body !== "object" || body === null || Array.isArray(body) ||
    Object.keys(body).sort().join() !== "image,profile" ||
    typeof body.image !== "string" || (body.profile !== "sala" && body.profile !== "acasa")
  ) {
    throw new Refusal(400, "bad_request", "body_fields");
  }
  const image = body.image;
  if (image.length % 4 !== 0 || !BASE64.test(image)) throw new Refusal(422, "bad_image", "image_not_base64");
  const binary = atob(image);
  const jpeg = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) jpeg[i] = binary.charCodeAt(i);
  try {
    inspectJpeg(jpeg);
  } catch (e) {
    if (!(e instanceof JpegRejected)) throw e;
    const tooBig = e.problem === "too_large" || e.problem === "too_many_bytes";
    throw new Refusal(tooBig ? 413 : 422, tooBig ? "image_too_large" : "bad_image", `image_${e.problem}`);
  }
  return { jpeg, profile: body.profile };
}

async function checkSession(config: Config, token: string, fetchFn: Fetch): Promise<void> {
  let response: Response;
  try {
    response = await fetchFn(`${config.supabaseUrl}/auth/v1/user`, {
      headers: { apikey: config.anonKey, authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(SUPABASE_TIMEOUT_MS),
    });
  } catch {
    throw new Refusal(503, "unavailable", "auth_unreachable");
  }
  const user = await response.json().catch(() => null) as { id?: unknown } | null;
  if (response.status === 401 || response.status === 403) throw new Refusal(401, "unauthorized", "session_invalid");
  if (!response.ok || typeof user?.id !== "string") {
    throw new Refusal(503, "unavailable", "auth_error", response.status);
  }
}

/** Acordul și limita zilnică, verificate și numărate atomic de server. Întoarce câte rămân. */
async function beginRecognition(config: Config, token: string, fetchFn: Fetch): Promise<number> {
  let response: Response;
  try {
    response = await fetchFn(`${config.supabaseUrl}/rest/v1/rpc/begin_equipment_recognition`, {
      method: "POST",
      headers: { apikey: config.anonKey, authorization: `Bearer ${token}`, "content-type": "application/json" },
      body: "{}",
      signal: AbortSignal.timeout(SUPABASE_TIMEOUT_MS),
    });
  } catch {
    throw new Refusal(503, "unavailable", "rpc_unreachable");
  }
  const data = await response.json().catch(() => null) as unknown;
  if (response.ok && typeof data === "number" && Number.isInteger(data) && data >= 0) return data;
  const message = (data as { message?: unknown } | null)?.message;
  if (message === "recognition_consent_required") throw new Refusal(403, "consent_required");
  if (message === "recognition_daily_limit") throw new Refusal(429, "daily_limit");
  if (response.status === 401 || message === "not_authenticated") {
    throw new Refusal(401, "unauthorized", "rpc_unauthorized");
  }
  throw new Refusal(503, "unavailable", "rpc_error", response.status);
}

export function createHandler(deps: Deps): (req: Request) => Promise<Response> {
  const tokens = new GoogleTokens(deps.fetch, deps.now);
  const modelFor = deps.model ?? ((config: Config) => new VertexClient(config, deps.fetch, tokens));
  const now = deps.now ?? Date.now;

  return async (req: Request): Promise<Response> => {
    const started = now();
    try {
      if (req.method !== "POST") throw new Refusal(405, "method_not_allowed");
      const token = bearer(req);
      if (!token) throw new Refusal(401, "unauthorized", "no_token");

      const config = readConfig(deps.env);
      if (typeof config === "string") {
        // Fără configurare nu se citește nici sesiunea: răspunsul e același pentru oricine.
        deps.log(config);
        return reply(503, { error: "not_configured" });
      }
      await checkSession(config, token, deps.fetch);
      const { jpeg, profile } = await readRequest(req);
      const remaining = await beginRecognition(config, token, deps.fetch);

      let text: string | null;
      try {
        text = (await modelFor(config).classify(jpeg, userPrompt(profile))).text;
      } catch (e) {
        throw e instanceof ModelCallFailed
          ? new Refusal(502, "model_error", e.code, e.status || undefined)
          : new Refusal(502, "model_error", "model_failed");
      }
      if (text === null) throw new Refusal(502, "model_error", "model_refused");
      let answer: Answer;
      try {
        answer = parseModelAnswer(text);
      } catch (e) {
        if (e instanceof InvalidAnswer) throw new Refusal(502, "model_error", "invalid_answer");
        throw e;
      }
      deps.log("recognized", { result: answer.status, remaining, ms: now() - started });
      return reply(200, toWire(answer, remaining));
    } catch (e) {
      if (e instanceof Refusal) {
        deps.log(e.event, e.http === undefined ? { ms: now() - started } : { http: e.http, ms: now() - started });
        return reply(e.status, { error: e.code });
      }
      deps.log("internal_error");
      return reply(500, { error: "internal" });
    }
  };
}
