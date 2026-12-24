// Promptul, schema și validarea răspunsului modelului, din fișierul comun cu tool/vision_eval.
//
// Niciun text de prompt nu se scrie aici: totul vine din `equipment_recognition.json`, ca
// măsurătoarea (Python) și funcția să trimită exact aceleași cuvinte. Validarea face aceleași
// verificări ca `answer.parse_answer` din Python; amândouă trec `equipment_recognition_cases.json`.

import spec from "./equipment_recognition.json" with { type: "json" };

export type Status = "confident" | "unsure" | "none";
export type Profile = "sala" | "acasa";

export const STATUSES: readonly Status[] = ["confident", "unsure", "none"];
export const TYPES: readonly string[] = spec.types.map((t) => t.id);
export const MAX_ALTERNATIVES: number = spec.max_alternatives;
export const CONFIDENT_THRESHOLD: number = spec.confident_threshold;

if (spec.statuses.join() !== STATUSES.join()) {
  throw new Error("equipment_recognition.json: stările nu se potrivesc cu codul");
}

const TYPE_LINES = spec.types
  .map((t) => spec.type_line.replaceAll("{id}", t.id).replaceAll("{prompt}", t.prompt))
  .join("\n");

export const SYSTEM_PROMPT: string = spec.system_prompt.join("\n").replaceAll("{types}", TYPE_LINES);

/** Textul de lângă poză: profilul (sală / acasă) e cunoscut în aplicație. */
export function userPrompt(profile: Profile | null): string {
  return profile === "sala" || profile === "acasa" ? spec.user_prompt[profile] : spec.user_prompt.default;
}

export const SCHEMA = {
  type: "object",
  properties: {
    status: { type: "string", enum: [...STATUSES] },
    type: { anyOf: [{ type: "string", enum: [...TYPES] }, { type: "null" }] },
    alternatives: { type: "array", items: { type: "string", enum: [...TYPES] } },
    confidence: { type: "number" },
  },
  required: ["status", "type", "alternatives", "confidence"],
  additionalProperties: false,
} as const;

export interface Answer {
  status: Status;
  /** La „unsure”, prima variantă dacă modelul n-a dat tipul; la „none”, `null`. */
  type: string | null;
  alternatives: string[];
  confidence: number;
}

/** Răspunsul nu e JSON sau nu respectă regulile. Mesajul e un cod scurt, fără textul modelului. */
export class InvalidAnswer extends Error {
  constructor(readonly reason: string) {
    super(reason);
    this.name = "InvalidAnswer";
  }
}

const isType = (value: unknown): value is string => typeof value === "string" && TYPES.includes(value);

export function parseModelAnswer(text: string | null | undefined): Answer {
  if (typeof text !== "string" || !text.trim()) throw new InvalidAnswer("empty");
  let raw = text.trim();
  // Unele modele pun JSON-ul între ``` chiar și cu schemă; conținutul se verifică oricum.
  if (raw.startsWith("```")) {
    raw = raw.replace(/^`+/, "").replace(/`+$/, "");
    if (raw.toLowerCase().startsWith("json")) raw = raw.slice(4);
  }
  let data: unknown;
  try {
    data = JSON.parse(raw);
  } catch {
    throw new InvalidAnswer("not_json");
  }
  if (typeof data !== "object" || data === null || Array.isArray(data)) throw new InvalidAnswer("not_object");
  const keys = Object.keys(data).sort();
  if (keys.join() !== [...SCHEMA.required].sort().join()) throw new InvalidAnswer("wrong_fields");

  const { status, type, alternatives, confidence } = data as Record<string, unknown>;
  if (!STATUSES.includes(status as Status)) throw new InvalidAnswer("unknown_status");
  if (type !== null && !isType(type)) throw new InvalidAnswer("unknown_type");
  if (!Array.isArray(alternatives) || !alternatives.every(isType)) throw new InvalidAnswer("bad_alternatives");
  if (new Set(alternatives).size !== alternatives.length) throw new InvalidAnswer("repeated_alternatives");
  if (typeof confidence !== "number" || !Number.isFinite(confidence)) throw new InvalidAnswer("bad_confidence");
  if (confidence < 0 || confidence > 1) throw new InvalidAnswer("confidence_out_of_range");

  let kind = type as string | null;
  if (status === "confident") {
    if (kind === null) throw new InvalidAnswer("confident_without_type");
    if (alternatives.length) throw new InvalidAnswer("confident_with_alternatives");
  } else if (status === "unsure") {
    if (alternatives.length < 2 || alternatives.length > MAX_ALTERNATIVES) {
      throw new InvalidAnswer("unsure_alternatives_count");
    }
    if (kind !== null && !alternatives.includes(kind)) throw new InvalidAnswer("unsure_type_not_in_alternatives");
    kind = kind ?? alternatives[0];
  } else if (kind !== null || alternatives.length) {
    throw new InvalidAnswer("none_with_type");
  }
  return { status: status as Status, type: kind, alternatives: [...alternatives], confidence };
}
