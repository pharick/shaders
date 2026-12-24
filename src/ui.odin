package main

import "core:path/filepath"
import mu "vendor:microui"

LIST_WINDOW_TITLE :: "Shader List"

ui_layout :: proc(
	ctx: ^mu.Context,
	shader_program: ^Shader_Program,
	shader_paths: ^[dynamic]string,
) {
	mu.begin(ctx)
	if mu.window(ctx, LIST_WINDOW_TITLE, {50, 50, 300, 200}, {}) {
		mu.layout_row(ctx, {-1}, -25)
		mu.begin_panel(ctx, LIST_WINDOW_TITLE)
		mu.layout_row(ctx, {16, -1})
		for path in shader_paths {
			if current_fragment_shader(shader_program) == path {
				mu.draw_icon(ctx, .CHECK, mu.layout_next(ctx), ctx.style.colors[.TEXT])
			} else {
				mu.layout_next(ctx)
			}
			if .SUBMIT in mu.button(ctx, filepath.stem(path)) {
				set_fragment_shader(shader_program, path)
			}
		}
		mu.end_panel(ctx)

		mu.layout_row(ctx, {80}, 0)
		if .SUBMIT in mu.button(ctx, "Refresh") {
			reload_shader_paths(shader_paths)
		}
	}
	mu.end(ctx)
}

toggle_list_window :: proc(ctx: ^mu.Context) {
	window := mu.get_container(ctx, LIST_WINDOW_TITLE)
	window.open = !window.open
}
