// Prueba viva de FreeLLMAPI: lee la clave unificada de la base local y pregunta al router.
import { DatabaseSync } from "node:sqlite";
import { homedir } from "node:os";
import { join } from "node:path";

const dbPath = join(process.env.APPDATA || join(homedir(), "AppData", "Roaming"), "FreeLLMAPI", "freeapi.db");
const db = new DatabaseSync(dbPath, { readOnly: true });
const row = db.prepare("SELECT value FROM settings WHERE key='unified_api_key'").get();
if (!row) { console.error("unified_api_key not found in", dbPath); process.exit(1); }

const base = process.env.FREELLMAPI_URL || "http://127.0.0.1:31415/v1";
const body = { model: "auto", messages: [{ role: "user", content: "Answer only: ready" }] };
const t0 = Date.now();
const r = await fetch(base + "/chat/completions", {
  method: "POST",
  headers: { "content-type": "application/json", authorization: "Bearer " + row.value },
  body: JSON.stringify(body),
  signal: AbortSignal.timeout(90000),
});
const j = await r.json();
if (!r.ok) { console.error("HTTP", r.status, JSON.stringify(j).slice(0, 200)); process.exit(1); }
console.log("HTTP", r.status, "| model:", j.model, "|", Date.now() - t0, "ms");
console.log("answer:", j.choices?.[0]?.message?.content);
console.log("tokens:", j.usage?.total_tokens ?? "?");
