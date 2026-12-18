import { Hono } from "hono";
import { serve } from "@hono/node-server";
import { ExtractRequestSchema, extractRoutine } from "./extractor.js";
import { ClaimEntitlementRequestSchema, claimPairingCode } from "./entitlements.js";

export function createApp() {
  const app = new Hono();

  app.get("/health", (c) => c.json({ status: "ok", service: "mirrie-extraction-server" }));

  app.post("/api/v1/extract-routine", async (c) => {
    const body = await c.req.json().catch(() => null);
    const parsed = ExtractRequestSchema.safeParse(body);
    if (!parsed.success) {
      return c.json({ error: "Invalid request", details: parsed.error.flatten() }, 400);
    }
    const routine = await extractRoutine(parsed.data);
    return c.json(routine, 200);
  });

  app.post("/api/v1/entitlements/claim", async (c) => {
    const body = await c.req.json().catch(() => null);
    const parsed = ClaimEntitlementRequestSchema.safeParse(body);
    if (!parsed.success) {
      return c.json({ valid: false, error: "Invalid pairing code format" }, 400);
    }
    const result = claimPairingCode(parsed.data.code);
    return c.json(result, result.valid ? 200 : 404);
  });

  return app;
}

const isDirectRun = process.argv[1]?.endsWith("index.js");
if (isDirectRun) {
  const port = Number(process.env.PORT ?? 8787);
  serve({ fetch: createApp().fetch, port });
  console.log(`Mirrie extraction server listening on http://localhost:${port}`);
}
