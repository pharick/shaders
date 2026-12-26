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

float circular_ease_in(float x) {
    return 1 - sqrt(1 - x * x);
}

float circular_ease_out(float x) {
    float v = 1 - x;
    return sqrt(1 - v * v);
}

float double_circle_seat(float x, float a) {
    float min_param_a = 0.0;
    float max_param_a = 1.0;

    a = max(min_param_a, min(max_param_a, a));

    float y = 0;
    if (x <= a) {
        y = sqrt(a * a - (x - a) * (x - a));
    } else {
        y = 1 - sqrt((1 - a) * (1 - a) - (x - a) * (x - a));
    }

    return y;
}

float double_circle_sigmoid(float x, float a) {
    float min_param_a = 0.0;
    float max_param_a = 1.0;

    a = max(min_param_a, min(max_param_a, a));

    float y = 0;
    if (x <= a) {
        y = a - sqrt(a * a - x * x);
    } else {
        y = a + sqrt((1 - a) * (1 - a) - (x - 1) * (x - 1));
    }

    return y;
}

float double_elliptic_seat(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = max(min_param_a, min(max_param_a, a));
    b = max(min_param_b, min(max_param_b, b));

    float y = 0;
    if (x <= a) {
        y = (b / a) * sqrt(a * a - (x - a) * (x - a));
    } else {
        y = 1 - ((1 - b) / (1 - a)) * sqrt((1 - a) * (1 - a) - (x - a) * (x - a));
    }

    return y;
}

float double_elliptic_sigmoid(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;

    float min_param_b = 0.0;
    float max_param_b = 1.0;

    a = max(min_param_a, min(max_param_a, a));
    b = max(min_param_b, min(max_param_b, b));

    float y = 0;
    if (x <= a) {
        y = b * (1 - sqrt(a * a - x * x) / a);
    } else {
        y = b + ((1 - b) / (1 - a)) * sqrt((1 - a) * (1 - a) - (x - 1) * (x - 1));
    }

    return y;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = double_elliptic_sigmoid(st.x, 0.693, 0.507);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
