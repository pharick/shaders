package ui

import "base:runtime"
import "core:fmt"
import gl "vendor:OpenGL"
import mu "vendor:microui"

VERTEX_SHADER_PATH :: "shader.vert"
FRAGMENT_SHADER_PATH :: "shader.frag"

UI_Context :: struct {
	allocator:                    runtime.Allocator,
	mu_ctx:                       mu.Context,
	vao, vbo:                     u32,
	shader:                       u32,
	window_size_uniform_location: i32,
	font_atlas_uniform_location:  i32,
	font_atlas_texture:           u32,
}

UI_Vertex :: struct {
	pos:   [2]i32,
	color: mu.Color,
	uv:    [2]f32,
}

UI_Range :: struct {
	clip:   mu.Rect,
	offset: i32,
	len:    i32,
}

make_context :: proc(allocator := context.allocator, loc := #caller_location) -> ^UI_Context {
	shader, ok := gl.load_shaders_source(#load(VERTEX_SHADER_PATH), #load(FRAGMENT_SHADER_PATH))
	if !ok {
		msg, kind := gl.get_last_error_message()
		fmt.eprintfln("Failed to load UI shaders (%v): %s", kind, msg)
		return nil
	}

	ctx := new(UI_Context, allocator, loc)
	ctx.allocator = allocator
	ctx.shader = shader
	ctx.window_size_uniform_location = gl.GetUniformLocation(ctx.shader, "u_window_size")
	ctx.font_atlas_uniform_location = gl.GetUniformLocation(ctx.shader, "u_font_atlas")

	mu.init(&ctx.mu_ctx)
	ctx.mu_ctx.text_width = mu.default_atlas_text_width
	ctx.mu_ctx.text_height = mu.default_atlas_text_height

	gl.GenVertexArrays(1, &ctx.vao)
	gl.BindVertexArray(ctx.vao)
	gl.GenBuffers(1, &ctx.vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, ctx.vbo)

	gl.EnableVertexAttribArray(0)
	gl.VertexAttribPointer(0, 2, gl.INT, false, size_of(UI_Vertex), offset_of(UI_Vertex, pos))

	gl.EnableVertexAttribArray(1)
	gl.VertexAttribPointer(
		1,
		4,
		gl.UNSIGNED_BYTE,
		true,
		size_of(UI_Vertex),
		offset_of(UI_Vertex, color),
	)

	gl.EnableVertexAttribArray(2)
	gl.VertexAttribPointer(2, 2, gl.FLOAT, false, size_of(UI_Vertex), offset_of(UI_Vertex, uv))

	gl.BindVertexArray(0)
	gl.BindBuffer(gl.ARRAY_BUFFER, 0)

	gl.GenTextures(1, &ctx.font_atlas_texture)
	gl.BindTexture(gl.TEXTURE_2D, ctx.font_atlas_texture)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST)
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST)
	gl.TexImage2D(
		gl.TEXTURE_2D,
		0,
		gl.R8,
		mu.DEFAULT_ATLAS_WIDTH,
		mu.DEFAULT_ATLAS_HEIGHT,
		0,
		gl.RED,
		gl.UNSIGNED_BYTE,
		raw_data(&mu.default_atlas_alpha),
	)
	gl.BindTexture(gl.TEXTURE_2D, 0)

	return ctx
}

delete_context :: proc(ctx: ^UI_Context, loc := #caller_location) {
	gl.BindVertexArray(0)
	gl.DeleteVertexArrays(1, &ctx.vao)
	gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.DeleteBuffers(1, &ctx.vbo)
	gl.DeleteProgram(ctx.shader)
	gl.DeleteTextures(1, &ctx.font_atlas_texture)
	free(ctx, ctx.allocator, loc)
}

render :: proc(ctx: ^UI_Context, window_size: [2]f32, framebuffer_size: [2]f32) {
	runtime.DEFAULT_TEMP_ALLOCATOR_TEMP_GUARD()

	if window_size.x <= 0 || window_size.y <= 0 {
		return
	}

	pixels_per_point_w := framebuffer_size.x / window_size.x
	pixels_per_point_h := framebuffer_size.y / window_size.y

	vertices := make([dynamic]UI_Vertex, context.temp_allocator)
	ranges := make([dynamic]UI_Range, context.temp_allocator)
	append(&ranges, {offset = 0, clip = mu.unclipped_rect})

	white := mu.default_atlas[mu.DEFAULT_ATLAS_WHITE]
	solid := mu.Rect{white.x + 1, white.y + 1, 1, 1}

	command_backing: ^mu.Command
	for variant in mu.next_command_iterator(&ctx.mu_ctx, &command_backing) {
		switch v in variant {
		case ^mu.Command_Jump:
			unreachable()
		case ^mu.Command_Clip:
			prev_range := &ranges[len(ranges) - 1]
			prev_range.len = i32(len(vertices)) - prev_range.offset
			append(&ranges, UI_Range{offset = i32(len(vertices)), clip = v.rect})
		case ^mu.Command_Rect:
			append_quad(&vertices, v.rect, solid, v.color)
		case ^mu.Command_Text:
			x := v.pos.x
			for ch in v.str {
				if ch & 0xc0 == 0x80 {continue}
				r := min(int(ch), 127)
				src := mu.default_atlas[mu.DEFAULT_ATLAS_FONT + r]
				dst := mu.Rect{x, v.pos.y, src.w, src.h}
				append_quad(&vertices, dst, src, v.color)
				x += src.w
			}
		case ^mu.Command_Icon:
			src := mu.default_atlas[v.id]
			x := v.rect.x + (v.rect.w - src.w) / 2
			y := v.rect.y + (v.rect.h - src.h) / 2
			dst := mu.Rect{x, y, src.w, src.h}
			append_quad(&vertices, dst, src, v.color)
		}
	}

	last_range := &ranges[len(ranges) - 1]
	last_range.len = i32(len(vertices)) - last_range.offset

	gl.Enable(gl.BLEND)
	gl.Enable(gl.SCISSOR_TEST)
	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA)
	gl.UseProgram(ctx.shader)

	gl.Uniform2f(ctx.window_size_uniform_location, f32(window_size.x), f32(window_size.y))

	gl.ActiveTexture(gl.TEXTURE0)
	gl.BindTexture(gl.TEXTURE_2D, ctx.font_atlas_texture)
	gl.Uniform1i(ctx.font_atlas_uniform_location, 0)

	gl.BindVertexArray(ctx.vao)
	gl.BindBuffer(gl.ARRAY_BUFFER, ctx.vbo)
	gl.BufferData(
		gl.ARRAY_BUFFER,
		len(vertices) * size_of(UI_Vertex),
		raw_data(vertices),
		gl.STREAM_DRAW,
	)

	for range in ranges {
		left := i32(f32(range.clip.x) * pixels_per_point_w)
		right := i32(f32(range.clip.x + range.clip.w) * pixels_per_point_w)
		bottom := i32((window_size.y - f32(range.clip.y) - f32(range.clip.h)) * pixels_per_point_h)
		top := i32((window_size.y - f32(range.clip.y)) * pixels_per_point_h)

		gl.Scissor(left, bottom, right - left, top - bottom)
		gl.DrawArrays(gl.TRIANGLES, range.offset, range.len)
	}

	gl.BindVertexArray(0)
	gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.BindTexture(gl.TEXTURE_2D, 0)
	gl.UseProgram(0)
	gl.Disable(gl.SCISSOR_TEST)
	gl.Disable(gl.BLEND)
}

@(private = "file")
append_quad :: proc(vertices: ^[dynamic]UI_Vertex, dst: mu.Rect, src: mu.Rect, color: mu.Color) {
	d0 := [2]i32{dst.x, dst.y}
	d1 := [2]i32{dst.x, dst.y + dst.h}
	d2 := [2]i32{dst.x + dst.w, dst.y}
	d3 := [2]i32{dst.x + dst.w, dst.y + dst.h}

	u0 := f32(src.x) / f32(mu.DEFAULT_ATLAS_WIDTH)
	v0 := f32(src.y) / f32(mu.DEFAULT_ATLAS_HEIGHT)
	u1 := f32(src.x + src.w) / f32(mu.DEFAULT_ATLAS_WIDTH)
	v1 := f32(src.y + src.h) / f32(mu.DEFAULT_ATLAS_HEIGHT)

	append(
		vertices,
		// Triangle 1: TL → BL → TR
		{pos = d0, color = color, uv = [2]f32{u0, v0}},
		{pos = d1, color = color, uv = [2]f32{u0, v1}},
		{pos = d2, color = color, uv = [2]f32{u1, v0}},
		// Triangle 2: TR → BL → BR
		{pos = d2, color = color, uv = [2]f32{u1, v0}},
		{pos = d1, color = color, uv = [2]f32{u0, v1}},
		{pos = d3, color = color, uv = [2]f32{u1, v1}},
	)
}
