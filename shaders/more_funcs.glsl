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

    float y = mod(st.x, 0.5); // return x modulo of 0.5
    // float y = fract(st.x * 3); // return only the fraction part of a number
    // float y = ceil(st.x); // nearest integer that is greater than or equal to x
    // float y = floor(st.x); // nearest integer less than or equal to x
    // float y = sign(st.x); // extract the sign of x
    // float y = abs(st.x); // return the absolute value of x
    // float y = clamp(st.x, 0.2, 0.8); // constrain x to lie between 0.0 and 1.0
    // float y = min(0.0, st.x); // return the lesser of x and 0.0
    // float y = max(0.0, st.x); // return the greater of x and 0.0

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
