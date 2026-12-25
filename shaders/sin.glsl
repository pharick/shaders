#version 410 core

#define PI 3.14159265359

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

float plot(vec2 st, float pct) {
    return smoothstep(pct - 0.02, pct, st.y) - smoothstep(pct, pct + 0.02, st.y);
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = fract(sin(st.x * PI * 10)) * 0.4 + 0.5;

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
