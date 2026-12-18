import { z } from "zod";

export const RoutineDomainSchema = z.enum(["skincare", "hair", "nails"]);
export const RoutineTimeSlotSchema = z.enum(["am", "pm", "washDay", "nailSession"]);

export const ExtractedStepSchema = z.object({
  order: z.number().int().min(1),
  title: z.string().min(1),
  productName: z.string().min(1),
  dosage: z.string().min(1),
  activeIngredient: z.string().nullable(),
  concentration: z.string().nullable(),
  waitSeconds: z.number().int().min(0).default(0),
  notes: z.string().default("")
});

export const ConflictWarningSchema = z.object({
  severity: z.enum(["clash", "caution", "synergy"]),
  ingredients: z.array(z.string()).min(1),
  summary: z.string().min(1),
  recommendation: z.string().min(1)
});

export const ExtractedRoutineResponseSchema = z.object({
  sourcePlatform: z.enum(["tiktok", "instagram", "youtube", "inci", "web"]),
  sourceUrl: z.string().nullable(),
  creatorHandle: z.string().nullable(),
  title: z.string().min(1),
  domain: RoutineDomainSchema,
  timeSlot: RoutineTimeSlotSchema,
  steps: z.array(ExtractedStepSchema).min(1),
  conflicts: z.array(ConflictWarningSchema),
  requiresAMSPF: z.boolean(),
  estimatedMinutes: z.number().int().min(1),
  extractionMode: z.enum(["llm", "deterministic"])
});

export type ExtractedRoutineResponse = z.infer<typeof ExtractedRoutineResponseSchema>;

export const ExtractRequestSchema = z.object({
  url: z.string().url().optional(),
  caption: z.string().optional(),
  inciList: z.string().optional(),
  preferredDomain: RoutineDomainSchema.optional()
}).refine((v) => Boolean(v.url || v.caption || v.inciList), {
  message: "Provide at least one of url, caption, or inciList"
});

export type ExtractRequest = z.infer<typeof ExtractRequestSchema>;

export function detectPlatform(url?: string): ExtractedRoutineResponse["sourcePlatform"] {
  if (!url) return "inci";
  const lower = url.toLowerCase();
  if (lower.includes("tiktok.com")) return "tiktok";
  if (lower.includes("instagram.com") || lower.includes("instagr.am")) return "instagram";
  if (lower.includes("youtube.com") || lower.includes("youtu.be")) return "youtube";
  return "web";
}

function detectDomain(text: string, preferred?: z.infer<typeof RoutineDomainSchema>): z.infer<typeof RoutineDomainSchema> {
  if (preferred) return preferred;
  const lower = text.toLowerCase();
  if (/(biab|led cure|gel polish|cuticle|dehydrator|nail prep|builder gel|top coat)/.test(lower)) {
    return "nails";
  }
  if (/(clarifying shampoo|scalp serum|bond builder|hair mask|heat protectant|wash day|leave-in)/.test(lower)) {
    return "hair";
  }
  return "skincare";
}

function extractConcentration(segment: string): string | null {
  const m = segment.match(/(\d+(?:\.\d+)?%)/);
  return m ? m[1] : null;
}

function extractActive(segment: string): string | null {
  const actives: Array<[RegExp, string]> = [
    [/retinal/i, "Retinal"],
    [/tretinoin/i, "Tretinoin"],
    [/retinol/i, "Retinol"],
    [/adapalene/i, "Adapalene"],
    [/glycolic/i, "Glycolic Acid"],
    [/salicylic|bha/i, "Salicylic Acid"],
    [/lactic/i, "Lactic Acid"],
    [/mandelic/i, "Mandelic Acid"],
    [/benzoyl peroxide/i, "Benzoyl Peroxide"],
    [/l-ascorbic|vitamin c|ascorbic/i, "L-Ascorbic Acid"],
    [/copper peptide|ghk-cu/i, "Copper Peptides"],
    [/niacinamide/i, "Niacinamide"],
    [/azelaic/i, "Azelaic Acid"],
    [/hyaluronic/i, "Hyaluronic Acid"],
    [/ceramide/i, "Ceramides"],
    [/spf\s*\d+|sunscreen/i, "Broad-Spectrum SPF"]
  ];
  for (const [pattern, label] of actives) {
    if (pattern.test(segment)) return label;
  }
  return null;
}

export function deterministicExtractRoutine(input: ExtractRequest): ExtractedRoutineResponse {
  const rawText = [input.caption ?? "", input.inciList ?? "", input.url ?? ""].join("\n").trim();
  const platform = detectPlatform(input.url);
  const domain = detectDomain(rawText, input.preferredDomain);
  const lower = rawText.toLowerCase();

  const creatorMatch = rawText.match(/@([a-zA-Z0-9._]{2,30})/);
  const creatorHandle = creatorMatch ? `@${creatorMatch[1]}` : null;

  const rawLines = rawText
    .split(/[\n•|→>]+|\d+\)\s+|\d+\.\s+/)
    .map((s) => s.replace(/^[-*]\s*/, "").trim())
    .filter((s) => s.length >= 4 && !/^https?:\/\//i.test(s));

  const steps: Array<z.infer<typeof ExtractedStepSchema>> = [];

  if (domain === "hair") {
    const hairDefaults = [
      { title: "Clarifying Scalp Cleanse", productName: "Gentle Clarifying Shampoo", dosage: "1 coin-size", activeIngredient: "Salicylic Acid", concentration: "1.5%", waitSeconds: 60, notes: "Massage scalp for 60s before rinsing." },
      { title: "Bond-Building Treatment", productName: "Peptide Bond Mask", dosage: "2 pumps", activeIngredient: "Peptides", concentration: null, waitSeconds: 240, notes: "Leave on towel-dried lengths for 4 minutes." },
      { title: "Moisture Seal & Heat Shield", productName: "Glaze Heat Protectant Mist", dosage: "6 sprays", activeIngredient: null, concentration: null, waitSeconds: 0, notes: "Mist evenly before blow-dry or silk press." }
    ];
    if (rawLines.length >= 2) {
      rawLines.slice(0, 6).forEach((line, idx) => {
        const waitMatch = line.match(/(\d+)\s*(?:min|m)\b/i);
        const secMatch = line.match(/(\d+)\s*(?:sec|s)\b/i);
        const waitSeconds = waitMatch ? Number(waitMatch[1]) * 60 : secMatch ? Number(secMatch[1]) : idx === 1 ? 240 : 0;
        steps.push({
          order: idx + 1,
          title: line.slice(0, 44),
          productName: line.slice(0, 60),
          dosage: idx === 0 ? "1 coin-size" : "2 pumps",
          activeIngredient: extractActive(line),
          concentration: extractConcentration(line),
          waitSeconds,
          notes: "Extracted from hair wash-day breakdown."
        });
      });
    } else {
      hairDefaults.forEach((d, idx) => steps.push({ order: idx + 1, ...d }));
    }

    return ExtractedRoutineResponseSchema.parse({
      sourcePlatform: platform,
      sourceUrl: input.url ?? null,
      creatorHandle,
      title: "Glossy Hair Wash-Day Cycle",
      domain: "hair",
      timeSlot: "washDay",
      steps,
      conflicts: [],
      requiresAMSPF: false,
      estimatedMinutes: Math.max(8, Math.ceil(steps.reduce((acc, s) => acc + s.waitSeconds, 300) / 60)),
      extractionMode: "deterministic"
    });
  }

  if (domain === "nails") {
    const nailDefaults = [
      { title: "Cuticle Prep & Dehydrate", productName: "pH Nail Dehydrator", dosage: "1 thin coat", activeIngredient: null, concentration: null, waitSeconds: 15, notes: "Air-dry until matte." },
      { title: "BIAB Builder Overlay", productName: "Peach Glaze BIAB Gel", dosage: "1 slip + apex bead", activeIngredient: null, concentration: null, waitSeconds: 60, notes: "Full 60s LED cure." },
      { title: "High-Gloss Top Coat & Cuticle Oil", productName: "Mirror Glaze Top Coat", dosage: "1 sealing coat", activeIngredient: null, concentration: null, waitSeconds: 60, notes: "60s LED cure, then massage cuticle oil." }
    ];
    if (rawLines.length >= 2) {
      rawLines.slice(0, 6).forEach((line, idx) => {
        const secMatch = line.match(/(\d+)\s*(?:sec|s)\b/i);
        const waitSeconds = secMatch ? Number(secMatch[1]) : /flash/i.test(line) ? 10 : /cure|led|gel|biab|top coat/i.test(line) ? 60 : 15;
        steps.push({
          order: idx + 1,
          title: line.slice(0, 44),
          productName: line.slice(0, 60),
          dosage: /oil/i.test(line) ? "1 drop per nail" : "1 thin coat",
          activeIngredient: null,
          concentration: null,
          waitSeconds,
          notes: waitSeconds >= 60 ? "Full LED cure timer." : "Quick prep / flash-cure step."
        });
      });
    } else {
      nailDefaults.forEach((d, idx) => steps.push({ order: idx + 1, ...d }));
    }

    return ExtractedRoutineResponseSchema.parse({
      sourcePlatform: platform,
      sourceUrl: input.url ?? null,
      creatorHandle,
      title: "Peach Glaze Nail Studio Prep",
      domain: "nails",
      timeSlot: "nailSession",
      steps,
      conflicts: [],
      requiresAMSPF: false,
      estimatedMinutes: Math.max(10, Math.ceil(steps.reduce((acc, s) => acc + s.waitSeconds, 420) / 60)),
      extractionMode: "deterministic"
    });
  }

  // Skincare extraction
  if (rawLines.length >= 2) {
    rawLines.slice(0, 7).forEach((line, idx) => {
      const active = extractActive(line);
      const conc = extractConcentration(line);
      const waitSeconds = active && /(Glycolic|Salicylic|Retinal|Retinol|Tretinoin|L-Ascorbic)/.test(active) ? 60 : 0;
      steps.push({
        order: idx + 1,
        title: active ? `${active} Step` : line.slice(0, 40),
        productName: line.slice(0, 64),
        dosage: /cream|moisturizer|balm/i.test(line) ? "pea-size" : /spf|sunscreen/i.test(line) ? "2 finger lengths" : "2–3 drops",
        activeIngredient: active,
        concentration: conc,
        waitSeconds,
        notes: waitSeconds > 0 ? "Allow 60s dry-down before layering." : "Press gently into skin."
      });
    });
  } else {
    steps.push(
      { order: 1, title: "Velvet Cream Cleanse", productName: "Amino Cloud Cleanser", dosage: "1 pump", activeIngredient: null, concentration: null, waitSeconds: 0, notes: "Lukewarm rinse, pat damp." },
      { order: 2, title: "Exfoliating Acid Toner", productName: "Glycolic Acid 7% Toning Glaze", dosage: "3 drops", activeIngredient: "Glycolic Acid", concentration: "7%", waitSeconds: 60, notes: "Dry down 60s before next step." },
      { order: 3, title: "Retinoid Night Serum", productName: "Encapsulated Retinal 0.1%", dosage: "pea-size", activeIngredient: "Retinal", concentration: "0.1%", waitSeconds: 90, notes: "Buffer with ceramides if reactive." },
      { order: 4, title: "Barrier Seal Cream", productName: "Triple Ceramide Glaze Cream", dosage: "1 pearl scoop", activeIngredient: "Ceramides", concentration: null, waitSeconds: 0, notes: "Locks in hydration overnight." }
    );
  }

  const activeSet = new Set(steps.map((s) => s.activeIngredient).filter((x): x is string => Boolean(x)));
  const conflicts: Array<z.infer<typeof ConflictWarningSchema>> = [];
  const hasRetinoid = ["Retinol", "Retinal", "Tretinoin", "Adapalene"].some((a) => activeSet.has(a));
  const hasAHA = ["Glycolic Acid", "Lactic Acid", "Mandelic Acid"].some((a) => activeSet.has(a));
  const hasBPO = activeSet.has("Benzoyl Peroxide");
  const hasVitC = activeSet.has("L-Ascorbic Acid");
  const hasCopper = activeSet.has("Copper Peptides");
  const hasSPF = activeSet.has("Broad-Spectrum SPF") || /spf/i.test(lower);

  if (hasRetinoid && hasAHA) {
    conflicts.push({
      severity: "clash",
      ingredients: ["Retinoid", "AHA"],
      summary: "Layering AHA exfoliants with retinoids in the same night elevates barrier irritation risk.",
      recommendation: "Split into a 4-night skin cycle: Night 1 Exfoliation, Night 2 Retinoid, Nights 3–4 Barrier Recovery."
    });
  }
  if (hasBPO && (activeSet.has("Tretinoin") || activeSet.has("Retinol"))) {
    conflicts.push({
      severity: "clash",
      ingredients: ["Benzoyl Peroxide", "Retinoid"],
      summary: "Benzoyl Peroxide can oxidize Tretinoin/Retinol and amplify dryness.",
      recommendation: "Use Benzoyl Peroxide in AM wash and Retinoid in PM."
    });
  }
  if (hasVitC && hasCopper) {
    conflicts.push({
      severity: "caution",
      ingredients: ["L-Ascorbic Acid", "Copper Peptides"],
      summary: "Low-pH L-Ascorbic Acid can destabilize Copper Peptides.",
      recommendation: "Keep L-Ascorbic Acid in AM and Copper Peptides in PM."
    });
  }

  const isAM = /\b(am|morning|daytime|spf)\b/i.test(lower) && !hasRetinoid;
  const requiresAMSPF = (hasRetinoid || hasAHA || activeSet.has("Salicylic Acid")) && !hasSPF;

  return ExtractedRoutineResponseSchema.parse({
    sourcePlatform: platform,
    sourceUrl: input.url ?? null,
    creatorHandle,
    title: isAM ? "AM Glass-Glaze Skincare" : "PM Glass-Skin Routine",
    domain: "skincare",
    timeSlot: isAM ? "am" : "pm",
    steps,
    conflicts,
    requiresAMSPF,
    estimatedMinutes: Math.max(3, Math.ceil(steps.reduce((acc, s) => acc + s.waitSeconds, 120) / 60)),
    extractionMode: "deterministic"
  });
}

export async function extractRoutine(input: ExtractRequest): Promise<ExtractedRoutineResponse> {
  // Deterministic extraction runs immediately when no external LLM key is configured,
  // and acts as a guaranteed fallback if an upstream LLM call fails.
  const openAiKey = process.env.OPENAI_API_KEY;
  if (!openAiKey) {
    return deterministicExtractRoutine(input);
  }
  try {
    const res = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${openAiKey}`
      },
      body: JSON.stringify({
        model: "gpt-4o-mini",
        response_format: { type: "json_object" },
        messages: [
          {
            role: "system",
            content: "Extract a structured beauty routine JSON matching sourcePlatform, sourceUrl, creatorHandle, title, domain, timeSlot, steps, conflicts, requiresAMSPF, estimatedMinutes, extractionMode='llm'."
          },
          { role: "user", content: JSON.stringify(input) }
        ]
      })
    });
    if (!res.ok) return deterministicExtractRoutine(input);
    const data = (await res.json()) as { choices?: Array<{ message?: { content?: string } }> };
    const raw = data.choices?.[0]?.message?.content;
    if (!raw) return deterministicExtractRoutine(input);
    return ExtractedRoutineResponseSchema.parse(JSON.parse(raw));
  } catch {
    return deterministicExtractRoutine(input);
  }
}
