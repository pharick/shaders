#version 410 core

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;
    f_color = vec4(st.x, st.y, 0.0, 1.0);
}
