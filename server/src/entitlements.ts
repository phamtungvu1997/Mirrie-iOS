import { z } from "zod";

export const ClaimEntitlementRequestSchema = z.object({
  code: z.string().trim().regex(/^[A-Z0-9]{6}$/, "Pairing code must be 6 uppercase alphanumeric characters"),
  deviceId: z.string().min(4).optional()
});

export const ClaimEntitlementResponseSchema = z.object({
  valid: z.boolean(),
  rcAppUserId: z.string().nullable(),
  plan: z.enum(["annual_pro", "weekly_trial", "none"]),
  expiresAt: z.string().nullable(),
  message: z.string()
});

export type ClaimEntitlementResponse = z.infer<typeof ClaimEntitlementResponseSchema>;

const DEMO_CODES: Record<string, { rcAppUserId: string; plan: "annual_pro" | "weekly_trial" }> = {
  "GLAZE1": { rcAppUserId: "web_user_glaze_001", plan: "annual_pro" },
  "PEACH6": { rcAppUserId: "web_user_peach_006", plan: "annual_pro" },
  "MIRRIE": { rcAppUserId: "web_user_mirrie_vip", plan: "weekly_trial" }
};

export function claimPairingCode(rawCode: string): ClaimEntitlementResponse {
  const normalized = rawCode.trim().toUpperCase();
  const parsed = ClaimEntitlementRequestSchema.safeParse({ code: normalized });
  if (!parsed.success) {
    return ClaimEntitlementResponseSchema.parse({
      valid: false,
      rcAppUserId: null,
      plan: "none",
      expiresAt: null,
      message: "Enter a valid 6-character pairing code."
    });
  }

  const entry = DEMO_CODES[normalized];
  if (!entry) {
    return ClaimEntitlementResponseSchema.parse({
      valid: false,
      rcAppUserId: null,
      plan: "none",
      expiresAt: null,
      message: "Pairing code not recognized or expired."
    });
  }

  const expires = new Date(Date.now() + 365 * 24 * 60 * 60 * 1000).toISOString();
  return ClaimEntitlementResponseSchema.parse({
    valid: true,
    rcAppUserId: entry.rcAppUserId,
    plan: entry.plan,
    expiresAt: expires,
    message: "Web subscription linked to RevenueCat profile."
  });
}
