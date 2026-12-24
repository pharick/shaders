# shaders

A small playground for fragment shaders, in the spirit of [The Book of Shaders](https://thebookofshaders.com) and [Shadertoy](https://www.shadertoy.com). Written in [Odin](https://odin-lang.org) with OpenGL 4.1, GLFW and microui.

## Features

- Hot reload: save a shader file and the picture updates. If the shader fails to compile, the error is printed to the terminal and the last working version stays on screen.
- A shader list for switching between the files in `shaders/`.
- Built-in uniforms for time, resolution and mouse position.

## Build and run

You need the Odin compiler. GLFW, OpenGL and microui bindings come with it.

```sh
./build.sh
./build/shaders
```

Run it from the project root, because the app looks for the `shaders/` folder in the current directory.

## Controls

| Input                    | Action                       |
| ------------------------ | ---------------------------- |
| Click a name in the list | Show that shader             |
| Refresh                  | Rescan the `shaders/` folder |
| `L`                      | Hide or show the shader list |

## Writing a shader

Add a `.glsl` file to `shaders/` and press Refresh. A minimal shader:

```glsl
#version 410 core

layout(std140) uniform Uniforms {
    float u_time;       // seconds since start
    vec2 u_resolution;  // framebuffer size in pixels
    vec2 u_mouse;       // cursor in pixels, origin at the bottom left
};

out vec4 f_color;

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;
    f_color = vec4(st, 0.5 + 0.5 * sin(u_time), 1.0);
}
```

The uniform block is matched by position, not by name. You can leave out fields at the end, but not at the start or in the middle: to use `u_resolution` you must also declare `u_time` before it.

## Project layout

| Path              | Contents                                                 |
| ----------------- | -------------------------------------------------------- |
| `shaders/`        | Your fragment shaders                                    |
| `src/`            | The app: main loop, shader loading, uniforms, list panel |
| `src/ui/`         | microui renderer for OpenGL                              |
| `src/input/`      | Mouse and keyboard state from GLFW                       |
| `src/file_watch/` | File change detection by modification time               |
