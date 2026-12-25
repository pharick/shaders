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

    float exponent = mix(0.2, 5.0, 0.5 + 0.5 * sin(u_time));
    float y1 = pow(st.x, exponent);
    float y2 = log(st.x * (exp(1.0) - 1) + 1);

    float pct1 = plot(st, y1);
    float pct2 = plot(st, y2);

    vec3 color = vec3(y1);
    vec3 pct1_color = vec3(0.0, 1.0, 0.0);
    vec3 pct2_color = vec3(0.0, 0.0, 1.0);

    color = mix(mix(color, pct1_color, pct1), pct2_color, pct2);

    f_color = vec4(color, 1.0);
}
