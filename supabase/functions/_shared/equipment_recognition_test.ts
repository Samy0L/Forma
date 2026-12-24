import { deepStrictEqual, equal, ok, throws } from "node:assert/strict";

import spec from "./equipment_recognition.json" with { type: "json" };
import cases from "./equipment_recognition_cases.json" with { type: "json" };
import {
  InvalidAnswer,
  MAX_ALTERNATIVES,
  parseModelAnswer,
  SCHEMA,
  SYSTEM_PROMPT,
  TYPES,
  userPrompt,
} from "./equipment_recognition.ts";

async function sha256(text: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.test("cazurile comune valide dau același rezultat ca în Python", () => {
  for (const c of cases.valid) {
    deepStrictEqual(parseModelAnswer(c.text), c.answer, c.name);
  }
});

Deno.test("cazurile comune invalide sunt refuzate, ca în Python", () => {
  for (const c of cases.invalid) {
    throws(() => parseModelAnswer(c.text), InvalidAnswer, c.name);
  }
});

Deno.test("promptul compus e identic cu cel din tool/vision_eval", async () => {
  equal(await sha256(SYSTEM_PROMPT), cases.system_prompt_sha256);
  ok(!SYSTEM_PROMPT.includes("{types}"));
  for (const id of TYPES) ok(SYSTEM_PROMPT.includes(`- ${id}: `), id);
});

Deno.test("tipurile, schema și textele vin din fișierul comun", () => {
  equal(TYPES.length, 21);
  deepStrictEqual([...TYPES], spec.types.map((t) => t.id));
  deepStrictEqual(SCHEMA.properties.type.anyOf[0].enum, [...TYPES]);
  deepStrictEqual(SCHEMA.properties.alternatives.items.enum, [...TYPES]);
  equal(MAX_ALTERNATIVES, 3);
  equal(userPrompt("sala"), spec.user_prompt.sala);
  equal(userPrompt("acasa"), spec.user_prompt.acasa);
  equal(userPrompt(null), spec.user_prompt.default);
});

Deno.test("mesajul erorii e un cod, fără textul modelului", () => {
  const secret = "poza-mea-base64";
  try {
    parseModelAnswer(`{"status": "${secret}"}`);
  } catch (e) {
    ok(e instanceof InvalidAnswer);
    ok(!e.message.includes(secret));
  }
});
