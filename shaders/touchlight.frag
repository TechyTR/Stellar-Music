#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 resolution;
    vec2 pointerPosition;
    float pointerStrength;
    vec2 rippleOrigin;
    float rippleProgress;
    float time;
} ubuf;

float hash21(vec2 p)
{
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float softBlob(vec2 p, vec2 center, float radius)
{
    float d = length(p - center);
    return exp(-pow(d / radius, 2.0));
}

void main()
{
    vec2 uv = qt_TexCoord0;
    float aspect = ubuf.resolution.x / max(ubuf.resolution.y, 1.0);
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0);

    vec3 color = vec3(0.008, 0.014, 0.016);
    color += vec3(0.004, 0.028, 0.024) * (1.0 - uv.y);

    float ambientA = softBlob(p, vec2(-0.42, 0.30), 0.62);
    float ambientB = softBlob(p, vec2(0.48, -0.32), 0.56);
    float ambientC = softBlob(p, vec2(0.02, 0.60), 0.72);
    color += vec3(0.005, 0.060, 0.045) * ambientA;
    color += vec3(0.004, 0.038, 0.046) * ambientB;
    color += vec3(0.010, 0.052, 0.030) * ambientC;

    vec2 pointerUv = ubuf.pointerPosition / max(ubuf.resolution, vec2(1.0));
    vec2 pointerP = (uv - pointerUv) * vec2(aspect, 1.0);
    float pointerDistance = length(pointerP);
    float pointerGlow = exp(-pow(pointerDistance / 0.34, 2.0));
    float pointerEdge = exp(-pow((pointerDistance - 0.22) / 0.055, 2.0));
    color += vec3(0.035, 0.24, 0.16) * pointerGlow * ubuf.pointerStrength;
    color += vec3(0.10, 0.30, 0.20) * pointerEdge * ubuf.pointerStrength * 0.24;

    if (ubuf.rippleProgress >= 0.0 && ubuf.rippleProgress <= 1.0) {
        vec2 rippleUv = ubuf.rippleOrigin / max(ubuf.resolution, vec2(1.0));
        float rippleDistance = length((uv - rippleUv) * vec2(aspect, 1.0));
        float radius = ubuf.rippleProgress * 0.58;
        float ring = exp(-pow((rippleDistance - radius) / 0.009, 2.0));
        float fade = 1.0 - smoothstep(0.08, 1.0, ubuf.rippleProgress);
        float bloom = exp(-pow(rippleDistance / max(radius + 0.10, 0.10), 2.0));
        color += vec3(0.10, 0.38, 0.25) * ring * fade * 0.42;
        color += vec3(0.025, 0.12, 0.075) * bloom * fade * 0.10;
    }

    float grain = (hash21(uv * ubuf.resolution + ubuf.time) - 0.5) * 0.008;
    color += grain;
    color *= 0.92 + 0.08 * smoothstep(0.0, 0.8, uv.y);

    fragColor = vec4(color, 1.0) * ubuf.qt_Opacity;
}
