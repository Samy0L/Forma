// Edge Function „recognize-equipment” (Etapa 7, 7E). Deocamdată doar pe serverul local.
// Logica e în `handler.ts`; aici se leagă de mediul real.

import { createHandler, type LogFields } from "./handler.ts";

function log(event: string, fields: LogFields = {}): void {
  console.log(JSON.stringify({ fn: "recognize-equipment", event, ...fields }));
}

Deno.serve(createHandler({ env: (name) => Deno.env.get(name), fetch: (input, init) => fetch(input, init), log }));
