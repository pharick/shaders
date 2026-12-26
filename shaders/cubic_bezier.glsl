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

float slope_from_t(float t, float A, float B, float C) {
    return 1.0 / (3.0 * A * t * t + 2.0 * B * t + C);
}

float x_from_t(float t, float A, float B, float C, float D) {
    return A * (t * t * t) + B * (t * t) + C * t + D;
}

float y_from_t(float t, float E, float F, float G, float H) {
    return E * (t * t * t) + F * (t * t) + G * t + H;
}

float cubic_bezier(float x, float a, float b, float c, float d) {
    float y0a = 0.00; // initial y
    float x0a = 0.00; // initial x
    float y1a = b; // 1st influence y
    float x1a = a; // 1st influence x
    float y2a = d; // 2nd influence y
    float x2a = c; // 2nd influence x
    float y3a = 1.00; // final y
    float x3a = 1.00; // final x

    float A = x3a - 3 * x2a + 3 * x1a - x0a;
    float B = 3 * x2a - 6 * x1a + 3 * x0a;
    float C = 3 * x1a - 3 * x0a;
    float D = x0a;

    float E = y3a - 3 * y2a + 3 * y1a - y0a;
    float F = 3 * y2a - 6 * y1a + 3 * y0a;
    float G = 3 * y1a - 3 * y0a;
    float H = y0a;

    // solve for t given x (using Newton-Raphelson), then solve for y given t
    // assume for the first guess that t = x
    float current_t = x;
    int n_refinement_iterations = 5;
    for (int i = 0; i < n_refinement_iterations; i++) {
        float current_x = x_from_t(current_t, A, B, C, D);
        float current_slope = slope_from_t(current_t, A, B, C);
        current_t -= (current_x - x) * current_slope;
        current_t = clamp(current_t, 0.0, 1.0);
    }

    return y_from_t(current_t, E, F, G, H);
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = cubic_bezier(st.x, 0.767, 0.160, 0.250, 0.750);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
