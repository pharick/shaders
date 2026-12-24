#version 410 core

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
    vec2 u_mouse;
};

out vec4 f_color;

void main() {
    vec2 normalized_coord = gl_FragCoord.xy / u_resolution;
    vec2 normalized_mouse = u_mouse / u_resolution;

    float radius = 0.8;
    float d = distance(normalized_coord, normalized_mouse);
    float t = clamp(d / radius, 0.0, 1.0);

    vec2 color = mix(normalized_coord.xy, normalized_coord.yx, abs(sin(u_time)));
    f_color = mix(vec4(color, 0.0, 1.0), vec4(0.0, 0.0, 0.0, 1.0), t);
}
