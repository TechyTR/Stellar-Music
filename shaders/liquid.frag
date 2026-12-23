#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 dimensions;
    float time;
    float pressure;
} ubuf;

float roundedBoxDistance(vec2 p, vec2 halfSize, float radius)
{
    vec2 q = abs(p) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void main()
{
    vec2 uv = qt_TexCoord0;
    float aspect = ubuf.dimensions.x / max(ubuf.dimensions.y, 1.0);
    vec2 p = (uv - 0.5) * vec2(aspect, 1.0);

    float stretch = clamp(ubuf.pressure, 0.0, 1.0);
    vec2 halfSize = vec2(max(0.05, aspect * 0.5 - 0.035), 0.43);
    float radius = 0.34;
    float d = roundedBoxDistance(p, halfSize, radius);
    float alpha = 1.0 - smoothstep(-0.012, 0.018, d);

    float edge = 1.0 - smoothstep(0.0, 0.075, abs(d));
    float upperSheen = exp(-pow((uv.y - 0.16) / 0.12, 2.0));
    float lowerShade = smoothstep(0.45, 1.0, uv.y);
    float movingGlint = exp(-pow((uv.x - (0.22 + 0.04 * sin(ubuf.time * 1.3))) / 0.16, 2.0));
    vec3 glass = vec3(0.025, 0.16, 0.115);
    glass += vec3(0.035, 0.15, 0.095) * upperSheen;
    glass += vec3(0.06, 0.18, 0.12) * edge;
    glass += vec3(0.12, 0.34, 0.23) * movingGlint * 0.30;
    glass *= 1.0 - lowerShade * 0.20;
    glass += vec3(0.015, 0.055, 0.040) * stretch;

    float finalAlpha = alpha * (0.78 + edge * 0.18);
    fragColor = vec4(glass * finalAlpha, finalAlpha) * ubuf.qt_Opacity;
}
