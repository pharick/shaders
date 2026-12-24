package main

import "core:fmt"
import gl "vendor:OpenGL"
import "vendor:glfw"

Uniforms :: struct #align (16) {
	time:       f32,
	_:          [4]u8, // padding
	resolution: [2]f32,
	mouse:      [2]f32,
}

#assert(offset_of(Uniforms, time) == 0)
#assert(offset_of(Uniforms, resolution) == 8)
#assert(offset_of(Uniforms, mouse) == 16)
#assert(size_of(Uniforms) % 16 == 0)

BINDING_POINT :: 0
UNIFORM_BLOCK_NAME :: "Uniforms"

make_ubo :: proc() -> u32 {
	ubo: u32
	gl.GenBuffers(1, &ubo)
	gl.BindBuffer(gl.UNIFORM_BUFFER, ubo)
	gl.BufferData(gl.UNIFORM_BUFFER, size_of(Uniforms), nil, gl.DYNAMIC_DRAW)
	gl.BindBufferBase(gl.UNIFORM_BUFFER, BINDING_POINT, ubo)
	return ubo
}

attach_uniform_block :: proc(shader_program: u32) {
	block_index := gl.GetUniformBlockIndex(shader_program, UNIFORM_BLOCK_NAME)
	if block_index == gl.INVALID_INDEX {
		fmt.printfln("Uniform block '%s' not found in shader program", UNIFORM_BLOCK_NAME)
		return
	}
	gl.UniformBlockBinding(shader_program, block_index, BINDING_POINT)
}

update_uniforms :: proc(
	uniforms: ^Uniforms,
	window_size: [2]f32,
	framebuffer_size: [2]f32,
	mouse_pos: [2]f32,
	mouse_captured: bool,
) {
	time := glfw.GetTime()
	uniforms.time = f32(time)
	uniforms.resolution = framebuffer_size

	if !mouse_captured {
		width_pixels_per_point := framebuffer_size.x / window_size.x
		height_pixels_per_point := framebuffer_size.y / window_size.y
		uniforms.mouse[0] = mouse_pos.x * width_pixels_per_point
		uniforms.mouse[1] = framebuffer_size.y - mouse_pos.y * height_pixels_per_point
	}
}

upload_uniforms :: proc(ubo: u32, uniforms: ^Uniforms) {
	gl.BindBuffer(gl.UNIFORM_BUFFER, ubo)
	gl.BufferSubData(gl.UNIFORM_BUFFER, 0, size_of(Uniforms), uniforms)
}
