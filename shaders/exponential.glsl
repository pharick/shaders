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

float exponential_easing(float x, float a) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    a = max(min_param_a, min(max_param_a, a));

    if (a < 0.5) {
        // emhasis
        a = 2.0 * a;
        float y = pow(x, a);
        return y;
    } else {
        // de-emphasis
        a = 2.0 * (a - 0.5);
        float y = pow(x, 1.0 / (1 - a));
        return y;
    }
}

float double_exponential_seat(float x, float a) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    a = min(max_param_a, max(min_param_a, a));

    float y = 0;
    if (x <= 0.5) {
        y = pow(2.0 * x, 1 - a) / 2.0;
    } else {
        y = 1.0 - pow(2.0 * (1.0 - x), 1 - a) / 2.0;
    }

    return y;
}

float double_exponential_sigmoid(float x, float a) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    a = min(max_param_a, max(min_param_a, a));
    a = 1.0 - a; // for sensible results

    float y = 0;
    if (x <= 0.5) {
        y = pow(2.0 * x, 1.0 / a) / 2.0;
    } else {
        y = 1.0 - pow(2.0 * (1.0 - x), 1.0 / a) / 2.0;
    }

    return y;
}

float logistic_sigmoid(float x, float a) {
    // n.b.: this Logistic Sigmoid has been normalized

    float epsilon = 0.0001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    a = max(min_param_a, min(max_param_a, a));
    a = (1 / (1 - a) - 1);

    float A = 1.0 / (1.0 + exp(0 - (x - 0.5) * a * 2.0));
    float B = 1.0 / (1.0 + exp(a));
    float C = 1.0 / (1.0 + exp(0 - a));

    return (A - B) / (C - B);
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = logistic_sigmoid(st.x, 0.92);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    color = mix(color, vec3(0.0, 1.0, 0.0), pct);

    f_color = vec4(color, 1.0);
}
