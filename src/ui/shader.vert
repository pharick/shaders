#version 410 core

layout(location = 0) in vec2 a_pos;
layout(location = 1) in vec4 a_color;
layout(location = 2) in vec2 a_uv;

uniform vec2 u_window_size;

out vec4 v_color;
out vec2 v_uv;

void main() {
    vec2 normalized_pos = (a_pos / u_window_size) * 2.0 - 1.0;
    normalized_pos.y = -normalized_pos.y; // Flip Y axis for OpenGL coordinates
    gl_Position = vec4(normalized_pos, 0.0, 1.0);
    v_color = a_color;
    v_uv = a_uv;
}
