package ui

import "../input"
import mu "vendor:microui"

@(rodata)
MOUSE_BUTTONS := [input.Mouse_Button]mu.Mouse {
	.Left   = .LEFT,
	.Right  = .RIGHT,
	.Middle = .MIDDLE,
}

SCROLL_SPEED :: 30

process_input :: proc(ctx: ^UI_Context, inpt: ^input.Input) {
	mu.input_mouse_move(&ctx.mu_ctx, i32(inpt.mouse_pos.x), i32(inpt.mouse_pos.y))

	for btn in inpt.mouse_buttons.pressed {
		mu.input_mouse_down(
			&ctx.mu_ctx,
			i32(inpt.mouse_pos.x),
			i32(inpt.mouse_pos.y),
			MOUSE_BUTTONS[btn],
		)
	}

	for btn in inpt.mouse_buttons.released {
		mu.input_mouse_up(
			&ctx.mu_ctx,
			i32(inpt.mouse_pos.x),
			i32(inpt.mouse_pos.y),
			MOUSE_BUTTONS[btn],
		)
	}

	if inpt.mouse_scroll != {} {
		mu.input_scroll(
			&ctx.mu_ctx,
			i32(inpt.mouse_scroll.x * -SCROLL_SPEED),
			i32(inpt.mouse_scroll.y * -SCROLL_SPEED),
		)
	}
}

is_mouse_captured :: proc(ctx: ^UI_Context) -> bool {
	return ctx.mu_ctx.hover_root != nil || ctx.mu_ctx.focus_id != 0
}
