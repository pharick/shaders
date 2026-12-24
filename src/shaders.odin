package main

import "core:fmt"
import "core:os"
import "file_watch"
import gl "vendor:OpenGL"

VERTEX_SHADER_PATH :: "shader.vert"

Shader_Program :: struct {
	handle: u32,
	watch:  file_watch.File_Watcher,
}

make_shader_program :: proc() -> Shader_Program {
	return {watch = file_watch.make_watcher()}
}

delete_shader_program :: proc(program: ^Shader_Program) {
	gl.DeleteProgram(program.handle)
	file_watch.delete_watcher(&program.watch)
}

set_fragment_shader :: proc(program: ^Shader_Program, path: string) {
	file_watch.set_path(&program.watch, path)
}

current_fragment_shader :: proc(program: ^Shader_Program) -> string {
	return program.watch.path
}

reload_shaders_if_changed :: proc(program: ^Shader_Program) -> (updated: bool) {
	if !file_watch.poll_change(&program.watch) {
		return false
	}

	fmt.printfln(
		"Detected change in '%s', reloading shader program...",
		current_fragment_shader(program),
	)

	fragment_shader_data, err := os.read_entire_file(
		current_fragment_shader(program),
		context.temp_allocator,
	)
	if err != nil {
		fmt.eprintfln("Failed to read shader file '%s': %s", current_fragment_shader(program), err)
		return false
	}

	handle, loaded_ok := gl.load_shaders_source(
		#load(VERTEX_SHADER_PATH),
		string(fragment_shader_data),
	)
	if !loaded_ok {
		msg, kind := gl.get_last_error_message()
		fmt.eprintfln("Failed to load shaders (%v): %s", kind, msg)
		return false
	}

	gl.DeleteProgram(program.handle)
	program.handle = handle
	fmt.printfln("Shader program reloaded successfully (handle: %d)", program.handle)

	return true
}
