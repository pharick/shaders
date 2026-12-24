#version 410 core

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

void main() {
    float red_speed = 0.1;
    float green_speed = 0.3;
    float blue_speed = 0.5;
    f_color = vec4(abs(sin(u_time * red_speed)), abs(sin(u_time * green_speed)), abs(sin(u_time * blue_speed)), 1.0);
}
