#version 410 core

uniform sampler2D u_font_atlas;

in vec4 v_color;
in vec2 v_uv;

out vec4 f_color;

void main() {
    f_color = vec4(v_color.rgb, v_color.a * texture(u_font_atlas, v_uv).r);
}
