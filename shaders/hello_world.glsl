#version 410 core

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

void main() {
    f_color = vec4(1.0, 0.0, 1.0, 1.0);
}
