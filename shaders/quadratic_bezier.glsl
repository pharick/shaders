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

float quadratic_bezier(float x, float a, float b) {
    float epsilon = 0.00001;
    a = max(0, min(1, a));
    b = max(0, min(1, b));
    if (a == 0.5) {
        a += epsilon;
    }

    float om2a = 1 - 2 * a;
    float t = (sqrt(a * a + om2a * x) - a) / om2a;
    float y = (1 - 2 * b) * (t * t) + (2 * b) * t;
    return y;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = quadratic_bezier(st.x, 0.940, 0.280);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
