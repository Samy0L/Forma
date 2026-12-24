// Apelul spre model pe Vertex AI, doar endpoint-ul multi-regiune „eu”, fără SDK-uri.
//
// - Claude: `rawPredict` (Messages API), cu același prompt, aceeași schemă și același efort ca
//   tool/vision_eval;
// - Gemini: `generateContent`, cu aceleași texte;
// - autentificarea: cheia contului de serviciu din secretele funcției, semnată cu WebCrypto
//   (JWT RS256) și schimbată pe un token de acces la Google. Tokenul stă doar în memorie.
//
// Nicio eroare nu poartă textul cererii sau al răspunsului: doar coduri și statusul HTTP.

import { SCHEMA, SYSTEM_PROMPT } from "../_shared/equipment_recognition.ts";

export const REGION = "eu";
export const HOST = "aiplatform.eu.rep.googleapis.com";
export const TOKEN_URL = "https://oauth2.googleapis.com/token";
export const SCOPE = "https://www.googleapis.com/auth/cloud-platform";
export const MAX_OUTPUT_TOKENS = 4000;
export const EFFORTS = ["low", "medium", "high"] as const;
export type Effort = typeof EFFORTS[number];
export type Family = "claude" | "gemini";

const MODEL_TIMEOUT_MS = 20_000;
const TOKEN_TIMEOUT_MS = 10_000;

export type Fetch = (input: string, init?: RequestInit) => Promise<Response>;

export interface ServiceAccount {
  clientEmail: string;
  privateKey: string;
}

export interface ModelConfig {
  model: string;
  family: Family;
  project: string;
  effort: Effort;
  serviceAccount: ServiceAccount;
}

/** Ce a întors modelul: textul sau un refuz (filtru de siguranță, fără text). */
export interface ModelReply {
  text: string | null;
}

export interface ModelClient {
  classify(jpeg: Uint8Array, userText: string): Promise<ModelReply>;
}

/** Apelul n-a reușit; `code` ajunge în jurnal, `status` e statusul HTTP (0 fără răspuns). */
export class ModelCallFailed extends Error {
  constructor(readonly code: string, readonly status = 0) {
    super(code);
    this.name = "ModelCallFailed";
  }
}

// Base64 -------------------------------------------------------------------------------------------

export function base64(bytes: Uint8Array): string {
  let binary = "";
  for (let i = 0; i < bytes.length; i += 0x8000) {
    binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(binary);
}

const base64url = (bytes: Uint8Array) => base64(bytes).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const utf8 = (text: string) => new TextEncoder().encode(text);

// Tokenul Google ------------------------------------------------------------------------------------

function pemToDer(pem: string): Uint8Array<ArrayBuffer> {
  const body = pem.replace(/-----(BEGIN|END) PRIVATE KEY-----/g, "").replace(/\s+/g, "");
  const binary = atob(body);
  const der = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) der[i] = binary.charCodeAt(i);
  return der;
}

/** JWT-ul semnat pentru schimbul pe token (RFC 7523), valabil o oră. */
export async function signedAssertion(account: ServiceAccount, nowSeconds: number): Promise<string> {
  const key = await crypto.subtle.importKey(
    "pkcs8",
    pemToDer(account.privateKey),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const header = base64url(utf8(JSON.stringify({ alg: "RS256", typ: "JWT" })));
  const claims = base64url(utf8(JSON.stringify({
    iss: account.clientEmail,
    scope: SCOPE,
    aud: TOKEN_URL,
    iat: nowSeconds,
    exp: nowSeconds + 3600,
  })));
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, utf8(`${header}.${claims}`));
  return `${header}.${claims}.${base64url(new Uint8Array(signature))}`;
}

interface CachedToken {
  email: string;
  token: string;
  expiresAt: number;
}

/** Tokenurile de acces, ținute în memorie până cu un minut înainte de expirare. */
export class GoogleTokens {
  #cached: CachedToken | null = null;

  constructor(private readonly fetchFn: Fetch, private readonly now: () => number = Date.now) {}

  async token(account: ServiceAccount): Promise<string> {
    const now = this.now();
    const cached = this.#cached;
    if (cached && cached.email === account.clientEmail && cached.expiresAt - 60_000 > now) return cached.token;

    let assertion: string;
    try {
      assertion = await signedAssertion(account, Math.floor(now / 1000));
    } catch {
      throw new ModelCallFailed("google_key_invalid");
    }
    let response: Response;
    try {
      response = await this.fetchFn(TOKEN_URL, {
        method: "POST",
        headers: { "content-type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }).toString(),
        signal: AbortSignal.timeout(TOKEN_TIMEOUT_MS),
      });
    } catch {
      throw new ModelCallFailed("google_auth_unreachable");
    }
    const data = await response.json().catch(() => null) as { access_token?: unknown; expires_in?: unknown } | null;
    if (!response.ok || typeof data?.access_token !== "string") {
      throw new ModelCallFailed("google_auth_failed", response.status);
    }
    const seconds = typeof data.expires_in === "number" ? data.expires_in : 3600;
    this.#cached = { email: account.clientEmail, token: data.access_token, expiresAt: now + seconds * 1000 };
    return data.access_token;
  }
}

// Cererile ------------------------------------------------------------------------------------------

export function modelUrl(config: Pick<ModelConfig, "family" | "project" | "model">): string {
  const publisher = config.family === "claude" ? "anthropic" : "google";
  const method = config.family === "claude" ? "rawPredict" : "generateContent";
  return `https://${HOST}/v1/projects/${config.project}/locations/${REGION}/publishers/${publisher}/models/${config.model}:${method}`;
}

export function claudeBody(imageBase64: string, userText: string, effort: Effort) {
  return {
    anthropic_version: "vertex-2023-10-16",
    max_tokens: MAX_OUTPUT_TOKENS,
    system: SYSTEM_PROMPT,
    messages: [{
      role: "user",
      content: [
        { type: "image", source: { type: "base64", media_type: "image/jpeg", data: imageBase64 } },
        { type: "text", text: userText },
      ],
    }],
    output_config: { effort, format: { type: "json_schema", schema: SCHEMA } },
  };
}

export function geminiBody(imageBase64: string, userText: string, effort: Effort) {
  return {
    contents: [{
      role: "user",
      parts: [{ inlineData: { mimeType: "image/jpeg", data: imageBase64 } }, { text: userText }],
    }],
    systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: SCHEMA,
      thinkingConfig: { thinkingLevel: effort.toUpperCase() },
      maxOutputTokens: MAX_OUTPUT_TOKENS,
    },
  };
}

// deno-lint-ignore no-explicit-any
type Json = any;

export function claudeText(data: Json): string | null {
  if (data?.stop_reason === "refusal") return null;
  const block = Array.isArray(data?.content)
    ? data.content.find((b: Json) => b?.type === "text" && typeof b.text === "string")
    : undefined;
  return block ? block.text : null;
}

export function geminiText(data: Json): string | null {
  const parts = data?.candidates?.[0]?.content?.parts;
  if (!Array.isArray(parts)) return null;
  const texts = parts.filter((p: Json) => !p?.thought && typeof p?.text === "string").map((p: Json) => p.text);
  return texts.length ? texts.join("") : null;
}

export class VertexClient implements ModelClient {
  constructor(
    private readonly config: ModelConfig,
    private readonly fetchFn: Fetch,
    private readonly tokens: GoogleTokens,
  ) {}

  async classify(jpeg: Uint8Array, userText: string): Promise<ModelReply> {
    const token = await this.tokens.token(this.config.serviceAccount);
    const image = base64(jpeg);
    const body = this.config.family === "claude"
      ? claudeBody(image, userText, this.config.effort)
      : geminiBody(image, userText, this.config.effort);
    let response: Response;
    try {
      response = await this.fetchFn(modelUrl(this.config), {
        method: "POST",
        headers: { "authorization": `Bearer ${token}`, "content-type": "application/json" },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(MODEL_TIMEOUT_MS),
      });
    } catch {
      throw new ModelCallFailed("model_unreachable");
    }
    if (!response.ok) {
      await response.body?.cancel();
      throw new ModelCallFailed("model_http_error", response.status);
    }
    const data = await response.json().catch(() => {
      throw new ModelCallFailed("model_bad_response", response.status);
    });
    return { text: this.config.family === "claude" ? claudeText(data) : geminiText(data) };
  }
}
