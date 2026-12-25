package main

import "core:fmt"
import "core:mem"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "input"
import "ui"
import gl "vendor:OpenGL"
import "vendor:glfw"

WINDOW_INITIAL_WIDTH :: 800
WINDOW_INITIAL_HEIGHT :: 600
SHADER_DIR :: "shaders"

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)
		defer report_and_destroy_tracking_allocator(&track)
	}

	if !run() {
		os.exit(1)
	}
}

run :: proc() -> bool {
	if !glfw.Init() {
		return false
	}
	defer glfw.Terminate()

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 4)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 1)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)

	when ODIN_OS == .Darwin {
		glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, glfw.TRUE)
	}

	window := glfw.CreateWindow(WINDOW_INITIAL_WIDTH, WINDOW_INITIAL_HEIGHT, "Shader", nil, nil)
	if window == nil {
		fmt.eprintln("Failed to create window")
		return false
	}
	defer glfw.DestroyWindow(window)

	glfw.MakeContextCurrent(window)
	gl.load_up_to(4, 1, glfw.gl_set_proc_address)

	framebuffer_width, framebuffer_height := glfw.GetFramebufferSize(window)
	gl.Viewport(0, 0, framebuffer_width, framebuffer_height)

	glfw.SetFramebufferSizeCallback(window, framebuffer_size_callback)

	uniforms: Uniforms
	shader_program := make_shader_program()
	defer delete_shader_program(&shader_program)

	vao: u32
	gl.GenVertexArrays(1, &vao)
	gl.BindVertexArray(vao)
	defer {
		gl.BindVertexArray(0)
		gl.DeleteVertexArrays(1, &vao)
	}

	ubo := make_ubo()
	defer gl.DeleteBuffers(1, &ubo)

	ui_ctx := ui.make_context()
	if ui_ctx == nil {
		return false
	}
	defer ui.delete_context(ui_ctx)

	shader_paths := make([dynamic]string)
	reload_shader_paths(&shader_paths)
	defer {
		clear_shader_paths(&shader_paths)
		delete(shader_paths)
	}

	inpt := input.init(window)

	start := f32(glfw.GetTime())

	for !glfw.WindowShouldClose(window) {
		glfw.PollEvents()
		input.update(&inpt, window)
		process_input(ui_ctx, &inpt)

		ui_layout(&ui_ctx.mu_ctx, &shader_program, &shader_paths)

		gl.ClearColor(0.1, 0.1, 0.1, 1.0)
		gl.Clear(gl.COLOR_BUFFER_BIT)

		if reload_shaders_if_changed(&shader_program) {
			attach_uniform_block(shader_program.handle)
			start = f32(glfw.GetTime())
		}

		window_width, window_height := glfw.GetWindowSize(window)
		framebuffer_width, framebuffer_height = glfw.GetFramebufferSize(window)
		window_size := [2]f32{f32(window_width), f32(window_height)}
		framebuffer_size := [2]f32{f32(framebuffer_width), f32(framebuffer_height)}

		if shader_program.handle != 0 {
			gl.BindVertexArray(vao)

			update_uniforms(
				&uniforms,
				f32(glfw.GetTime()) - start,
				window_size,
				framebuffer_size,
				inpt.mouse_pos,
				ui.is_mouse_captured(ui_ctx),
			)
			upload_uniforms(ubo, &uniforms)
			gl.UseProgram(shader_program.handle)
			gl.DrawArrays(gl.TRIANGLES, 0, 3)
		}

		ui.render(ui_ctx, window_size, framebuffer_size)
		free_all(context.temp_allocator)

		glfw.SwapBuffers(window)
	}

	return true
}

process_input :: proc(ctx: ^ui.UI_Context, inpt: ^input.Input) {
	ui.process_input(ctx, inpt)
	if .L in inpt.keyboard_buttons.pressed {
		toggle_list_window(&ctx.mu_ctx)
	}
}

clear_shader_paths :: proc(paths: ^[dynamic]string) {
	for path in paths {
		delete(path)
	}
	clear(paths)
}

reload_shader_paths :: proc(paths: ^[dynamic]string, loc := #caller_location) -> (ok: bool) {
	files, err := os.read_all_directory_by_path(SHADER_DIR, context.temp_allocator)
	if err != nil {
		fmt.eprintfln("Failed to read shader directory '%s': %s", SHADER_DIR, err)
		return false
	}

	clear_shader_paths(paths)

	for file in files {
		if filepath.ext(file.fullpath) == ".glsl" {
			append(paths, strings.clone(file.fullpath, loc = loc), loc)
		}
	}

	slice.sort(paths[:])
	return true
}

framebuffer_size_callback :: proc "c" (window: glfw.WindowHandle, width: i32, height: i32) {
	gl.Viewport(0, 0, width, height)
}

report_and_destroy_tracking_allocator :: proc(tracking_allocator: ^mem.Tracking_Allocator) {
	n := len(tracking_allocator.allocation_map)
	if n > 0 {
		fmt.eprintfln("=== %d allocation(s) not freed ===", n)
		for _, entry in tracking_allocator.allocation_map {
			fmt.eprintfln("  %v bytes at %v", entry.size, entry.location)
		}
	}
	mem.tracking_allocator_destroy(tracking_allocator)
}
