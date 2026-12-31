import { deepStrictEqual, equal, ok } from "node:assert/strict";

import { createHandler, type LogFields } from "./handler.ts";
import { base64, type Fetch, ModelCallFailed, type ModelClient } from "./vertex.ts";

const testdata = new URL("./testdata/", import.meta.url);
const PHOTO = await Deno.readFile(new URL("prepared_by_app.jpg", testdata));
const PHOTO_B64 = base64(PHOTO);
const EXIF_B64 = base64(await Deno.readFile(new URL("with_exif.jpg", testdata)));

const SUPABASE = "http://supabase.test";
const ENV: Record<string, string> = {
  SUPABASE_URL: SUPABASE,
  SUPABASE_ANON_KEY: "anon-test",
  RECOGNITION_MODEL: "claude-haiku-5-5",
  RECOGNITION_REGION: "eu",
  GOOGLE_CLOUD_PROJECT: "forma-test-1",
  // Doar forma cheii: modelul e fals, deci nimic nu se semnează.
  GOOGLE_SERVICE_ACCOUNT_JSON: JSON.stringify({
    type: "service_account",
    client_email: "scan@forma-test-1.iam.gserviceaccount.com",
    private_key: "-----BEGIN PRIVATE KEY-----\nfals\n-----END PRIVATE KEY-----\n",
  }),
};

interface Log {
  event: string;
  fields?: LogFields;
}

/** Toate jurnalele din toate testele: la final se verifică să nu conțină nicio bucată de poză. */
const allLogs: Log[] = [];
const allResponses: string[] = [];

interface Setup {
  env?: Record<string, string | undefined>;
  consent?: boolean;
  used?: number;
  modelText?: string | null;
  modelError?: Error;
}

function harness(setup: Setup = {}) {
  const state = { consent: setup.consent ?? true, used: setup.used ?? 0 };
  const urls: string[] = [];
  const logs: Log[] = [];
  const modelCalls: { jpeg: Uint8Array; text: string }[] = [];

  const fetch: Fetch = (url, init = {}) => {
    urls.push(url);
    const headers = init.headers as Record<string, string>;
    const token = headers.authorization?.replace("Bearer ", "");
    const json = (body: unknown, status = 200) => Promise.resolve(new Response(JSON.stringify(body), { status }));
    if (headers.apikey !== "anon-test") return json({ message: "no apikey" }, 401);
    if (url === `${SUPABASE}/auth/v1/user`) {
      return token === "good" ? json({ id: "u1", email: "ana@test.ro" }) : json({ msg: "invalid JWT" }, 401);
    }
    if (url === `${SUPABASE}/rest/v1/rpc/begin_equipment_recognition`) {
      if (!state.consent) return json({ code: "P0001", message: "recognition_consent_required" }, 400);
      if (state.used >= 30) return json({ code: "P0001", message: "recognition_daily_limit" }, 400);
      state.used++;
      return json(30 - state.used);
    }
    return json({ message: "unexpected" }, 404);
  };

  const model: ModelClient = {
    classify(jpeg, text) {
      modelCalls.push({ jpeg, text });
      if (setup.modelError) return Promise.reject(setup.modelError);
      return Promise.resolve({
        text: setup.modelText === undefined
          ? '{"status": "confident", "type": "romanChair", "alternatives": [], "confidence": 0.91}'
          : setup.modelText,
      });
    },
  };

  const env = { ...ENV, ...setup.env };
  const handler = createHandler({
    env: (name) => env[name],
    fetch,
    log: (event, fields) => {
      const entry = fields === undefined ? { event } : { event, fields };
      logs.push(entry);
      allLogs.push(entry);
    },
    model: () => model,
  });

  async function call(
    body: unknown = { image: PHOTO_B64, profile: "sala" },
    { token = "good", method = "POST" }: { token?: string | null; method?: string } = {},
  ) {
    const headers: Record<string, string> = { "content-type": "application/json" };
    if (token) headers.authorization = `Bearer ${token}`;
    const init: RequestInit = { method, headers };
    if (method === "POST") init.body = typeof body === "string" ? body : JSON.stringify(body);
    const response = await handler(new Request("http://localhost/recognize-equipment", init));
    const text = await response.text();
    allResponses.push(text);
    return { status: response.status, body: JSON.parse(text), headers: response.headers };
  }

  return { call, urls, logs, modelCalls, state };
}

const rpcCalled = (urls: string[]) => urls.some((u) => u.endsWith("/rpc/begin_equipment_recognition"));

Deno.test("sigur: tipul ajunge la aplicație, cu scanările rămase", async () => {
  const h = harness({ used: 4 });
  const r = await h.call();
  equal(r.status, 200);
  deepStrictEqual(r.body, {
    status: "confident",
    type: "romanChair",
    alternatives: [],
    confidence: 0.91,
    remaining: 25,
  });
  equal(r.headers.get("cache-control"), "no-store");
  equal(h.modelCalls.length, 1);
  deepStrictEqual(h.modelCalls[0].jpeg, PHOTO, "modelul primește exact poza verificată");
  equal(h.modelCalls[0].text, "Photo taken in a gym. Which equipment is it?");
  deepStrictEqual(h.logs, [{
    event: "recognized",
    fields: { result: "confident", remaining: 25, ms: h.logs[0].fields!.ms },
  }]);
});

Deno.test("nesigur: variantele, cu prima ca tip când modelul nu-l dă", async () => {
  const h = harness({
    modelText: '{"status":"unsure","type":null,"alternatives":["barbell","ezBar"],"confidence":0.4}',
  });
  const r = await h.call({ image: PHOTO_B64, profile: "acasa" });
  deepStrictEqual(r.body, {
    status: "unsure",
    type: "barbell",
    alternatives: ["barbell", "ezBar"],
    confidence: 0.4,
    remaining: 29,
  });
  equal(h.modelCalls[0].text, "Photo taken at home. Which equipment is it?");
});

Deno.test("nimic: fără tip", async () => {
  const r = await harness({ modelText: '{"status":"none","type":null,"alternatives":[],"confidence":0.8}' }).call();
  deepStrictEqual(r.body, { status: "none", type: null, alternatives: [], confidence: 0.8, remaining: 29 });
});

Deno.test("doar POST, doar cu token", async () => {
  const h = harness();
  equal((await h.call(undefined, { method: "GET" })).status, 405);
  const r = await h.call(undefined, { token: null });
  deepStrictEqual([r.status, r.body], [401, { error: "unauthorized" }]);
  deepStrictEqual(h.urls, [], "fără token nu se cheamă nimic");
});

Deno.test("sesiunea invalidă: refuzat înainte de poză, fără scanare numărată", async () => {
  const h = harness();
  const r = await h.call(undefined, { token: "expired" });
  deepStrictEqual([r.status, r.body], [401, { error: "unauthorized" }]);
  ok(!rpcCalled(h.urls));
  equal(h.modelCalls.length, 0);
});

Deno.test("configurarea: regiunea doar „eu”; altfel nimic nu pleacă", async () => {
  for (
    const [env, event] of [
      [{ RECOGNITION_REGION: "europe-west4" }, "region_refused"],
      [{ RECOGNITION_REGION: "us" }, "region_refused"],
      [{ RECOGNITION_REGION: undefined }, "region_refused"],
      [{ RECOGNITION_MODEL: undefined }, "missing_model"],
      [{ RECOGNITION_MODEL: "gpt-5" }, "unknown_model"],
      [{ RECOGNITION_EFFORT: "max" }, "bad_effort"],
      [{ GOOGLE_CLOUD_PROJECT: "X" }, "bad_project"],
      [{ GOOGLE_SERVICE_ACCOUNT_JSON: "{}" }, "bad_service_account"],
      [{ GOOGLE_SERVICE_ACCOUNT_JSON: undefined }, "bad_service_account"],
      [{ SUPABASE_ANON_KEY: undefined }, "missing_supabase"],
    ] as const
  ) {
    const h = harness({ env });
    const r = await h.call();
    deepStrictEqual([r.status, r.body], [503, { error: "not_configured" }], event);
    deepStrictEqual(h.urls, [], `${event}: niciun apel`);
    equal(h.modelCalls.length, 0);
    deepStrictEqual(h.logs, [{ event }]);
  }
});

Deno.test("cererea greșită: 400, fără scanare numărată", async () => {
  for (
    const body of ["nu e json", "[]", { image: PHOTO_B64 }, { image: PHOTO_B64, profile: "gym" }, {
      image: PHOTO_B64,
      profile: "sala",
      lat: 46.7,
    }]
  ) {
    const h = harness();
    const r = await h.call(body);
    deepStrictEqual([r.status, r.body], [400, { error: "bad_request" }]);
    ok(!rpcCalled(h.urls));
  }
});

Deno.test("poza cu EXIF sau care nu e JPEG: 422, nici scanare numărată, nici model", async () => {
  for (const image of [EXIF_B64, btoa("nu e o poza"), "%%%%"]) {
    const h = harness();
    const r = await h.call({ image, profile: "sala" });
    deepStrictEqual([r.status, r.body], [422, { error: "bad_image" }]);
    ok(!rpcCalled(h.urls));
    equal(h.modelCalls.length, 0);
  }
});

Deno.test("poza prea mare: 413", async () => {
  // Cadrul declară 2048 px: refuzat din antet, fără să conteze pixelii.
  const big = PHOTO.slice();
  for (let i = 2; i < big.length - 8; i++) {
    if (big[i] === 0xff && big[i + 1] === 0xc0) {
      big[i + 7] = 0x08;
      big[i + 8] = 0x00;
      break;
    }
  }
  const h = harness();
  deepStrictEqual((await h.call({ image: base64(big), profile: "sala" })).status, 413);
  ok(!rpcCalled(h.urls));
  const huge = harness();
  equal((await huge.call({ image: "A".repeat(2_200_000), profile: "sala" })).status, 413);
});

Deno.test("fără acord: 403, modelul nu e chemat", async () => {
  const h = harness({ consent: false });
  const r = await h.call();
  deepStrictEqual([r.status, r.body], [403, { error: "consent_required" }]);
  equal(h.modelCalls.length, 0);
});

Deno.test("limita zilnică: a 31-a scanare e refuzată cu 429", async () => {
  const h = harness({ used: 29 });
  equal((await h.call()).body.remaining, 0);
  const r = await h.call();
  deepStrictEqual([r.status, r.body], [429, { error: "daily_limit" }]);
  equal(h.modelCalls.length, 1);
});

Deno.test("răspuns invalid de la model: 502; scanarea rămâne numărată", async () => {
  const h = harness({ modelText: '{"status":"confident","type":"rowingMachine","alternatives":[],"confidence":0.9}' });
  const r = await h.call();
  deepStrictEqual([r.status, r.body], [502, { error: "model_error" }]);
  equal(h.state.used, 1);
  equal(h.logs[0].event, "invalid_answer");
});

Deno.test("refuzul modelului și erorile lui: 502, cu codul în jurnal", async () => {
  const refused = harness({ modelText: null });
  equal((await refused.call()).status, 502);
  equal(refused.logs[0].event, "model_refused");
  const http = harness({ modelError: new ModelCallFailed("model_http_error", 429) });
  equal((await http.call()).status, 502);
  deepStrictEqual(http.logs[0], { event: "model_http_error", fields: { http: 429, ms: http.logs[0].fields!.ms } });
});

Deno.test("o eroare cu poza în mesaj nu ajunge nici în răspuns, nici în jurnal", async () => {
  const h = harness({ modelError: new Error(`eșec la ${PHOTO_B64}`) });
  const r = await h.call();
  deepStrictEqual([r.status, r.body], [502, { error: "model_error" }]);
  equal(h.logs[0].event, "model_failed");
});

Deno.test("poza nu pleacă nicăieri în afară de model (nici Storage, nici altă adresă)", async () => {
  const h = harness();
  await h.call();
  deepStrictEqual(h.urls, [`${SUPABASE}/auth/v1/user`, `${SUPABASE}/rest/v1/rpc/begin_equipment_recognition`]);
});

// Rulează ultimul: testele Deno merg în ordinea din fișier.
Deno.test("în toate testele: nicio bucată de poză în jurnale sau în răspunsuri, doar câmpurile permise", () => {
  ok(allLogs.length > 20);
  const sample = PHOTO_B64.slice(100, 140);
  const exifSample = EXIF_B64.slice(40, 80);
  for (const text of [...allLogs.map((l) => JSON.stringify(l)), ...allResponses]) {
    ok(!text.includes(sample) && !text.includes(exifSample), text.slice(0, 80));
    ok(text.length < 200, "jurnalele și erorile sunt scurte");
  }
  for (const log of allLogs) {
    ok(/^[a-z0-9_]+$/.test(log.event), log.event);
    for (const key of Object.keys(log.fields ?? {})) ok(["http", "ms", "result", "remaining"].includes(key), key);
  }
});
