#version 410 core

#define PI 3.14159265359

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

float plot(vec2 st, float pct) {
    return smoothstep(pct - 0.005, pct, st.y) - smoothstep(pct, pct + 0.005, st.y);
}

float blinn_wyvill_cosine_approximation(float x) {
    float x2 = x * x;
    float x4 = x2 * x2;
    float x6 = x4 * x2;

    float fa = 4.0 / 9.0;
    float fb = 17.0 / 9.0;
    float fc = 22.0 / 9.0;

    return fa * x6 - fb * x4 + fc * x2;
}

float double_cubic_seat(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = min(max_param_a, max(min_param_a, a));
    b = min(max_param_b, max(min_param_b, b));

    float y = 0;
    if (x <= a) {
        y = b - b * pow(1 - x / a, 3.0);
    } else {
        y = b + (1 - b) * pow((x - a) / (1 - a), 3.0);
    }

    return y;
}

float double_cubic_seat_with_linear_blend(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = min(max_param_a, max(min_param_a, a));
    b = min(max_param_b, max(min_param_b, b));
    b = 1.0 - b;

    float y = 0;
    if (x <= a) {
        y = b * x + (1 - b) * a * (1 - pow(1 - x / a, 3.0));
    } else {
        y = b * x + (1 - b) * (a + (1 - a) * pow((x - a) / (1 - a), 3.0));
    }

    return y;
}

float double_odd_polynomial_seat(float x, float a, float b, int n) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = min(max_param_a, max(min_param_a, a));
    b = min(max_param_b, max(min_param_b, b));

    int p = 2 * n + 1;
    float y = 0;
    if (x <= a) {
        y = b - b * pow(1 - x / a, p);
    } else {
        y = b + (1 - b) * pow((x - a) / (1 - a), p);
    }

    return y;
}

float double_polynomial_sigmoid(float x, float a, float b, int n) {
    float y = 0;
    if (n % 2 == 0) {
        // even polynomial
        if (x <= 0.5) {
            y = pow(2.0 * x, n) / 2.0;
        } else {
            y = 1.0 - pow(2 * (x - 1), n) / 2.0;
        }
    } else {
        // odd polynomial
        if (x <= 0.5) {
            y = pow(2.0 * x, n) / 2.0;
        } else {
            y = 1.0 + pow(2.0 * (x - 1), n) / 2.0;
        }
    }

    return y;
}

float quadratic_through_a_given_point(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = min(max_param_a, max(min_param_a, a));
    b = min(max_param_b, max(min_param_b, b));

    float A = (1 - b) / (1 - a) - (b / a);
    float B = (A * (a * a) - b) / a;

    float y = A * (x * x) - B * x;
    y = min(1, max(0, y));

    return y;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = quadratic_through_a_given_point(st.x, 0.2, 0.3);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
