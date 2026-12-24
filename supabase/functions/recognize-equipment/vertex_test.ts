import { deepStrictEqual, equal, ok, rejects } from "node:assert/strict";

import { SCHEMA, SYSTEM_PROMPT } from "../_shared/equipment_recognition.ts";
import {
  base64,
  claudeText,
  type Fetch,
  geminiText,
  GoogleTokens,
  ModelCallFailed,
  type ModelConfig,
  modelUrl,
  signedAssertion,
  TOKEN_URL,
  VertexClient,
} from "./vertex.ts";

// O cheie RSA generată în test: nicio cheie reală, niciun apel spre Google.
const pair = await crypto.subtle.generateKey(
  { name: "RSASSA-PKCS1-v1_5", modulusLength: 2048, publicExponent: new Uint8Array([1, 0, 1]), hash: "SHA-256" },
  true,
  ["sign", "verify"],
);
const pkcs8 = new Uint8Array(await crypto.subtle.exportKey("pkcs8", pair.privateKey));
const PEM = `-----BEGIN PRIVATE KEY-----\n${base64(pkcs8).replace(/(.{64})/g, "$1\n")}\n-----END PRIVATE KEY-----\n`;
const ACCOUNT = { clientEmail: "forma-scan@test-project.iam.gserviceaccount.com", privateKey: PEM };

const fromBase64url = (text: string) => {
  const binary = atob(text.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((text.length + 3) % 4));
  return Uint8Array.from(binary, (c) => c.charCodeAt(0));
};

interface Call {
  url: string;
  init: RequestInit;
}

function fakeFetch(respond: (call: Call) => Response): { fetch: Fetch; calls: Call[] } {
  const calls: Call[] = [];
  return {
    calls,
    fetch: (url, init = {}) => {
      const call = { url, init };
      calls.push(call);
      return Promise.resolve(respond(call));
    },
  };
}

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } });

const tokenResponse = () => json({ access_token: "ya29.test-token", expires_in: 3600, token_type: "Bearer" });

function config(family: "claude" | "gemini"): ModelConfig {
  return {
    model: family === "claude" ? "claude-haiku-5-5" : "gemini-3.8-flash",
    family,
    project: "forma-test-1",
    effort: "low",
    serviceAccount: ACCOUNT,
  };
}

Deno.test("JWT-ul pentru token e semnat RS256 și cere doar cloud-platform, o oră", async () => {
  const jwt = await signedAssertion(ACCOUNT, 1_800_000_000);
  const [header, claims, signature] = jwt.split(".");
  deepStrictEqual(JSON.parse(new TextDecoder().decode(fromBase64url(header))), { alg: "RS256", typ: "JWT" });
  deepStrictEqual(JSON.parse(new TextDecoder().decode(fromBase64url(claims))), {
    iss: ACCOUNT.clientEmail,
    scope: "https://www.googleapis.com/auth/cloud-platform",
    aud: TOKEN_URL,
    iat: 1_800_000_000,
    exp: 1_800_003_600,
  });
  ok(
    await crypto.subtle.verify(
      "RSASSA-PKCS1-v1_5",
      pair.publicKey,
      fromBase64url(signature),
      new TextEncoder().encode(`${header}.${claims}`),
    ),
  );
});

Deno.test("tokenul se cere la Google o dată și se refolosește până aproape de expirare", async () => {
  let now = 1_800_000_000_000;
  const { fetch, calls } = fakeFetch(() => tokenResponse());
  const tokens = new GoogleTokens(fetch, () => now);
  equal(await tokens.token(ACCOUNT), "ya29.test-token");
  equal(await tokens.token(ACCOUNT), "ya29.test-token");
  equal(calls.length, 1);
  equal(calls[0].url, TOKEN_URL);
  const form = new URLSearchParams(String(calls[0].init.body));
  equal(form.get("grant_type"), "urn:ietf:params:oauth:grant-type:jwt-bearer");
  equal(form.get("assertion")!.split(".").length, 3);
  now += 3_550_000;
  await tokens.token(ACCOUNT);
  equal(calls.length, 2, "cu mai puțin de un minut rămas, tokenul se reînnoiește");
});

Deno.test("o cheie greșită sau un refuz de la Google dau coduri, fără detalii", async () => {
  const { fetch } = fakeFetch(() => json({ error: "invalid_grant", error_description: "detalii" }, 400));
  await rejects(
    new GoogleTokens(fetch).token(ACCOUNT),
    (e: unknown) => e instanceof ModelCallFailed && e.code === "google_auth_failed" && e.status === 400,
  );
  await rejects(
    new GoogleTokens(fetch).token({
      ...ACCOUNT,
      privateKey: "-----BEGIN PRIVATE KEY-----\nAAAA\n-----END PRIVATE KEY-----",
    }),
    (e: unknown) => e instanceof ModelCallFailed && e.code === "google_key_invalid",
  );
});

Deno.test("Claude: rawPredict pe „eu”, cu promptul, schema și efortul din măsurătoare", async () => {
  const { fetch, calls } = fakeFetch(({ url }) =>
    url === TOKEN_URL ? tokenResponse() : json({
      content: [{ type: "thinking", thinking: "" }, { type: "text", text: '{"status":"none"}' }],
      stop_reason: "end_turn",
    })
  );
  const client = new VertexClient(config("claude"), fetch, new GoogleTokens(fetch));
  const reply = await client.classify(
    new Uint8Array([0xff, 0xd8, 0xff, 0xd9]),
    "Photo taken in a gym. Which equipment is it?",
  );
  equal(reply.text, '{"status":"none"}');
  const call = calls[1];
  equal(
    call.url,
    "https://aiplatform.eu.rep.googleapis.com/v1/projects/forma-test-1/locations/eu/publishers/anthropic/models/claude-haiku-5-5:rawPredict",
  );
  equal((call.init.headers as Record<string, string>).authorization, "Bearer ya29.test-token");
  const body = JSON.parse(String(call.init.body));
  equal(body.anthropic_version, "vertex-2023-10-16");
  equal(body.system, SYSTEM_PROMPT);
  deepStrictEqual(body.output_config, { effort: "low", format: { type: "json_schema", schema: SCHEMA } });
  deepStrictEqual(body.messages[0].content[0].source, { type: "base64", media_type: "image/jpeg", data: "/9j/2Q==" });
  equal(body.messages[0].content[1].text, "Photo taken in a gym. Which equipment is it?");
  equal(body.model, undefined, "modelul e în adresă, nu în corp");
});

Deno.test("Gemini: generateContent pe „eu”, fără părțile de gândire în răspuns", async () => {
  const { fetch, calls } = fakeFetch(({ url }) =>
    url === TOKEN_URL ? tokenResponse() : json({
      candidates: [{
        content: { parts: [{ text: "gând", thought: true }, { text: '{"status":' }, { text: '"none"}' }] },
      }],
    })
  );
  const client = new VertexClient(config("gemini"), fetch, new GoogleTokens(fetch));
  equal((await client.classify(new Uint8Array([1, 2, 3]), "Which equipment is it?")).text, '{"status":"none"}');
  equal(
    calls[1].url,
    "https://aiplatform.eu.rep.googleapis.com/v1/projects/forma-test-1/locations/eu/publishers/google/models/gemini-3.8-flash:generateContent",
  );
  const body = JSON.parse(String(calls[1].init.body));
  equal(body.systemInstruction.parts[0].text, SYSTEM_PROMPT);
  deepStrictEqual(body.contents[0].parts[0], { inlineData: { mimeType: "image/jpeg", data: "AQID" } });
  deepStrictEqual(body.generationConfig.responseJsonSchema, SCHEMA);
  equal(body.generationConfig.thinkingConfig.thinkingLevel, "LOW");
});

Deno.test("refuzurile modelului întorc fără text", () => {
  equal(claudeText({ stop_reason: "refusal", content: [] }), null);
  equal(geminiText({ candidates: [{ finishReason: "SAFETY" }] }), null);
  equal(geminiText({ promptFeedback: { blockReason: "OTHER" } }), null);
});

Deno.test("o eroare HTTP a modelului dă doar codul și statusul", async () => {
  const { fetch } = fakeFetch(({ url }) =>
    url === TOKEN_URL ? tokenResponse() : json({ error: { message: "quota" } }, 429)
  );
  const client = new VertexClient(config("claude"), fetch, new GoogleTokens(fetch));
  await rejects(
    client.classify(new Uint8Array([1]), "x"),
    (e: unknown) =>
      e instanceof ModelCallFailed && e.code === "model_http_error" && e.status === 429 &&
      e.message === "model_http_error",
  );
});

Deno.test("adresa folosește doar endpoint-ul „eu”", () => {
  ok(
    modelUrl(config("claude")).startsWith(
      "https://aiplatform.eu.rep.googleapis.com/v1/projects/forma-test-1/locations/eu/",
    ),
  );
});
