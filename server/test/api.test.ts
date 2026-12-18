import test from "node:test";
import assert from "node:assert/strict";
import { createApp } from "../src/index.js";

const app = createApp();

test("POST /api/v1/extract-routine detects Glycolic Acid + Retinal clash from TikTok caption", async () => {
  const res = await app.request("/api/v1/extract-routine", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      url: "https://www.tiktok.com/@glowlab/video/741234567890",
      caption: "1. Gentle Cleanser\n2. Glycolic Acid 7% Toner\n3. Retinal 0.1% Serum\n4. Ceramide Cream"
    })
  });
  assert.equal(res.status, 200);
  const json = await res.json();
  assert.equal(json.sourcePlatform, "tiktok");
  assert.equal(json.domain, "skincare");
  assert.equal(json.steps.length, 4);
  assert.equal(json.conflicts.some((c: { severity: string }) => c.severity === "clash"), true);
  assert.equal(json.requiresAMSPF, true);
});

test("POST /api/v1/extract-routine parses hair wash-day and nail studio routines", async () => {
  const hairRes = await app.request("/api/v1/extract-routine", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      url: "https://www.instagram.com/reel/abc123/",
      caption: "Wash day routine: 1. Clarifying shampoo 60s 2. Bond builder mask 4 min 3. Heat protectant mist"
    })
  });
  assert.equal(hairRes.status, 200);
  const hairJson = await hairRes.json();
  assert.equal(hairJson.domain, "hair");
  assert.equal(hairJson.timeSlot, "washDay");

  const nailRes = await app.request("/api/v1/extract-routine", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      url: "https://youtube.com/shorts/xyz789",
      caption: "1. Nail prep dehydrator 15s 2. BIAB gel overlay 60s LED cure 3. Top coat 60s cure + cuticle oil"
    })
  });
  assert.equal(nailRes.status, 200);
  const nailJson = await nailRes.json();
  assert.equal(nailJson.domain, "nails");
  assert.equal(nailJson.timeSlot, "nailSession");
});

test("POST /api/v1/entitlements/claim validates 6-char Web-to-App pairing code", async () => {
  const okRes = await app.request("/api/v1/entitlements/claim", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ code: "GLAZE1" })
  });
  assert.equal(okRes.status, 200);
  const okJson = await okRes.json();
  assert.equal(okJson.valid, true);
  assert.equal(okJson.rcAppUserId, "web_user_glaze_001");

  const badRes = await app.request("/api/v1/entitlements/claim", {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ code: "BAD!" })
  });
  assert.equal(badRes.status, 400);
});
