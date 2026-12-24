// Configurarea din secretele funcției. Modelul e doar o setare, completată după măsurătoare.
//
// - RECOGNITION_MODEL: id-ul modelului pe Vertex AI (`claude-…` sau `gemini-…`);
// - RECOGNITION_REGION: doar „eu” (multi-regiunea UE); orice altceva oprește funcția;
// - RECOGNITION_EFFORT: low / medium / high (implicit low, ca în măsurătoare);
// - GOOGLE_CLOUD_PROJECT: proiectul Google Cloud;
// - GOOGLE_SERVICE_ACCOUNT_JSON: cheia contului de serviciu (doar aici, niciodată în repo sau în
//   aplicație);
// - SUPABASE_URL și SUPABASE_ANON_KEY: puse de Supabase. Funcția nu folosește cheia service_role.
//
// O configurare lipsă sau greșită dă un cod de jurnal (fără valori) și „not_configured” spre aplicație.

import { type Effort, EFFORTS, type Family, type ModelConfig, REGION } from "./vertex.ts";

export interface Config extends ModelConfig {
  supabaseUrl: string;
  anonKey: string;
}

export type ConfigProblem =
  | "missing_supabase"
  | "missing_model"
  | "unknown_model"
  | "region_refused"
  | "bad_effort"
  | "bad_project"
  | "bad_service_account";

const MODEL_ID = /^(claude|gemini)-[a-z0-9][a-z0-9.@-]{0,62}$/;
const PROJECT_ID = /^[a-z][a-z0-9-]{4,28}[a-z0-9]$/;

export function readConfig(env: (name: string) => string | undefined): Config | ConfigProblem {
  const read = (name: string) => env(name)?.trim() ?? "";

  const supabaseUrl = read("SUPABASE_URL");
  const anonKey = read("SUPABASE_ANON_KEY");
  if (!supabaseUrl || !anonKey) return "missing_supabase";

  const model = read("RECOGNITION_MODEL");
  if (!model) return "missing_model";
  const match = MODEL_ID.exec(model);
  if (!match) return "unknown_model";
  const family = match[1] as Family;

  if (read("RECOGNITION_REGION") !== REGION) return "region_refused";

  const effort = (read("RECOGNITION_EFFORT") || "low") as Effort;
  if (!EFFORTS.includes(effort)) return "bad_effort";

  const project = read("GOOGLE_CLOUD_PROJECT");
  if (!PROJECT_ID.test(project)) return "bad_project";

  let account: { type?: unknown; client_email?: unknown; private_key?: unknown };
  try {
    account = JSON.parse(env("GOOGLE_SERVICE_ACCOUNT_JSON") ?? "");
  } catch {
    return "bad_service_account";
  }
  if (
    account?.type !== "service_account" ||
    typeof account.client_email !== "string" || !account.client_email.includes("@") ||
    typeof account.private_key !== "string" || !account.private_key.includes("PRIVATE KEY")
  ) {
    return "bad_service_account";
  }

  return {
    supabaseUrl: supabaseUrl.replace(/\/+$/, ""),
    anonKey,
    model,
    family,
    project,
    effort,
    serviceAccount: { clientEmail: account.client_email, privateKey: account.private_key },
  };
}
