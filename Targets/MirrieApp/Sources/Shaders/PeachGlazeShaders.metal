#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

static inline float hash12(float2 p) {
    float3 p3 = fract(float3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

/// 1. velvetStudioBackdrop
/// Smooth diagonal #3A1045 (topLeading) -> #1C0626 (bottomTrailing) gradient
/// with #E89382 top-left ambient studio falloff and microscopic film dither (0.015).
[[ stitchable ]] half4 velvetStudioBackdrop(
    float2 position,
    half4 currentColor,
    float2 size,
    float warmth
) {
    (void)currentColor;
    float2 safeSize = max(size, float2(1.0, 1.0));
    float2 uv = clamp(position / safeSize, float2(0.0), float2(1.0));

    float3 deepPlum = float3(0.2275, 0.0627, 0.2706);      // #3A1045
    float3 darkAubergine = float3(0.1098, 0.0235, 0.1490); // #1C0626
    float3 peachGlaze = float3(0.9098, 0.5765, 0.5098);    // #E89382
    float3 specularRose = float3(0.9804, 0.8314, 0.7843);  // #FAD4C8

    float diag = smoothstep(0.0, 1.0, clamp(uv.x * 0.52 + uv.y * 0.68, 0.0, 1.0));
    float3 baseColor = mix(deepPlum, darkAubergine, diag);

    // Top-left studio ambient falloff
    float distTopLeft = length((uv - float2(0.16, 0.12)) * float2(1.0, 1.35));
    float keyLight = exp(-distTopLeft * 2.35) * clamp(warmth, 0.05, 0.24);
    float3 lit = baseColor + peachGlaze * keyLight + specularRose * (keyLight * 0.28);

    // Microscopic film dither (0.015) to eliminate OLED banding
    float dither = (hash12(position) - 0.5) * 0.015;
    float3 finalRGB = clamp(lit + dither, 0.0, 1.0);
    return half4(half3(finalRGB), half(1.0));
}

/// 2. subsurfacePeachGlaze
/// Simulates rounded 3D capsule thickness using UV edge distance:
/// #E89382 glaze core, internal subsurface diffusion brightest toward float2(0.22, 0.18),
/// crisp #FAD4C8 top-left specular ridge, and lower-right #1C0626 inner refraction depth.
[[ stitchable ]] half4 subsurfacePeachGlaze(
    float2 position,
    half4 currentColor,
    float2 size,
    float intensity
) {
    float2 safeSize = max(size, float2(1.0, 1.0));
    float2 uv = clamp(position / safeSize, float2(0.0), float2(1.0));

    float3 peachCore = float3(0.9098, 0.5765, 0.5098);     // #E89382
    float3 specularRose = float3(0.9804, 0.8314, 0.7843);  // #FAD4C8
    float3 darkAubergine = float3(0.1098, 0.0235, 0.1490); // #1C0626

    // Subsurface scattering brightest toward (0.22, 0.18)
    float subDist = length((uv - float2(0.22, 0.18)) * float2(1.15, 1.4));
    float sss = exp(-subDist * 2.4);

    // Crisp top-left specular highlight ridge
    float ridge = exp(-pow(uv.y - 0.14, 2.0) * 65.0) * smoothstep(0.95, 0.05, uv.x);

    // Lower-right inner refraction depth
    float depthShade = smoothstep(0.35, 1.0, uv.x * 0.45 + uv.y * 0.75);

    float3 col = mix(peachCore, specularRose, clamp(sss * 0.55 + ridge * 0.52, 0.0, 0.85));
    col = mix(col, darkAubergine, depthShade * 0.22);
    col *= clamp(intensity, 0.75, 1.15);

    return half4(half3(clamp(col, 0.0, 1.0)), currentColor.a);
}

/// 3. frostedIridescentRim
/// Subtle view-angle iridescent micro-sheen shifting gently between #FAD4C8, #E89382,
/// and soft plum-orchid #7A3B7E paired with frosted micro-roughness.
[[ stitchable ]] half4 frostedIridescentRim(
    float2 position,
    half4 currentColor,
    float2 size
) {
    float2 safeSize = max(size, float2(1.0, 1.0));
    float2 uv = clamp(position / safeSize, float2(0.0), float2(1.0));

    float3 specularRose = float3(0.9804, 0.8314, 0.7843);  // #FAD4C8
    float3 peachGlaze = float3(0.9098, 0.5765, 0.5098);    // #E89382
    float3 plumOrchid = float3(0.4784, 0.2314, 0.4941);    // #7A3B7E
    float3 darkAubergine = float3(0.1098, 0.0235, 0.1490); // #1C0626

    float t = clamp(uv.x * 0.55 + uv.y * 0.65, 0.0, 1.0);
    float sheenWave = 0.5 + 0.5 * sin((uv.x * 2.2 - uv.y * 1.6) * 3.14159);
    float3 rim = mix(specularRose, peachGlaze, smoothstep(0.0, 0.52, t));
    rim = mix(rim, plumOrchid, smoothstep(0.45, 0.88, t) * (0.55 + 0.35 * sheenWave));
    rim = mix(rim, darkAubergine, smoothstep(0.82, 1.0, t) * 0.45);

    float microRoughness = (hash12(position * 0.75) - 0.5) * 0.04;
    float directionalAlpha = mix(0.66, 0.18, t);
    half finalAlpha = currentColor.a * half(clamp(directionalAlpha + microRoughness, 0.12, 0.78));

    return half4(half3(clamp(rim + microRoughness, 0.0, 1.0)), finalAlpha);
}
