package ai.opencode.feature.settings.onboarding

/**
 * The field's ground: paper or black, a whisper of light pooled under the mark, the failure's
 * ember, and a step of dither. Premultiplied; [ground] fades it out over the camera.
 */
internal const val ResonanceGroundShaderSource = """
uniform float k;
uniform float2 mc;
uniform float dark;
uniform float wc;
uniform float we;
uniform float vis;
uniform float ground;
uniform float3 paper;
uniform float3 ember;

float ign(float2 p) {
    return fract(52.9829189 * fract(dot(p, float2(0.06711056, 0.00583715))));
}

half4 main(float2 fragCoord) {
    float2 p = fragCoord / k;
    float rm = length(p - mc);
    float pool = exp(-rm * rm / (165.0 * 165.0)) * vis;
    float3 col = paper;
    col += mix(float3(0.03, 0.03, 0.028), float3(0.040, 0.040, 0.046), dark) * pool * (1.0 + 0.5 * wc);
    col = mix(col, ember, we * pool * mix(0.05, 0.035, dark));
    col += float3((ign(fragCoord) + ign(fragCoord + float2(47.0, 17.0)) - 1.0) / 255.0);
    return half4(half3(clamp(col, 0.0, 1.0) * ground), half(ground));
}
"""

/**
 * S’more flame, with the pairing and error feedback drawn over the needles.
 */
internal const val ResonanceMarkShaderSource = """
uniform float k;
uniform float2 mc;
uniform float mu;
uniform float dark;
uniform float wp;
uniform float wc;
uniform float we;
uniform float vis;
uniform float tc;
uniform float te;
uniform float phase;
uniform float breath;
uniform float alpha;
uniform float3 ember;

float sat(float x) { return clamp(x, 0.0, 1.0); }

float ign(float2 p) {
    return fract(52.9829189 * fract(dot(p, float2(0.06711056, 0.00583715))));
}

float4 over(float4 layer, float3 color, float a) {
    return float4(color * a, a) + layer * (1.0 - a);
}

half4 main(float2 fragCoord) {
    float2 p = fragCoord / k;
    float uu = mu * (1.0 + 0.03 * wc * exp(-tc * 6.0) * sin(tc * 15.0));
    float2 q = p - mc - float2(we * 3.0 * exp(-te * 7.0) * sin(te * 36.0), 0.0);
    // Tangent sides meet the round base at the same radius.
    float od = q.y < 0.0373 * uu
        ? 0.8703 * abs(q.x) - 0.49254 * (q.y + 2.5 * uu)
        : length(q - float2(0.0, 0.85 * uu)) - 1.65 * uu;
    float away = max(od, 0.0);

    float4 layer = float4(0.0);
    float flash = exp(-tc * 1.4);
    float bloom = wc * (0.085 + 0.2 * flash) * exp(-away / (1.5 * uu));
    layer = over(layer, mix(float3(1.0), float3(0.92, 0.93, 1.0), dark), sat(bloom) * vis);
    layer = over(layer, ember, we * 0.12 * exp(-away / (1.3 * uu)) * vis);
    layer = over(layer, float3(1.0, 1.0, 1.0), 0.05 * exp(-away / 7.0) * dark * vis);

    float3 flame = float3(1.0, 106.0 / 255.0, 43.0 / 255.0);
    float glow = wp * (0.10 + 0.09 * sin(phase * 1.1)) + 0.24 * wc;
    flame = mix(flame, float3(1.0, 0.83, 0.47), glow);
    flame = mix(flame, ember * (0.94 + 0.06 * sin(breath * 1.6)), we);
    layer = over(layer, flame, sat(0.5 - od * k) * vis);
    float3 dither = float3((ign(fragCoord) + ign(fragCoord + float2(47.0, 17.0)) - 1.0) / 255.0);
    layer.rgb = clamp(layer.rgb + dither * layer.a, 0.0, layer.a);
    return half4(layer * alpha);
}
"""
