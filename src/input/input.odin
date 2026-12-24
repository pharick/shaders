package input

import "vendor:glfw"

Keyboard_Key :: enum u8 {
	L,
}

@(rodata)
KEYBOARD_KEY_TO_GLFW := [Keyboard_Key]i32 {
	.L = glfw.KEY_L,
}

Mouse_Button :: enum u8 {
	Left,
	Right,
	Middle,
}

@(rodata)
MOUSE_BUTTON_TO_GLFW := [Mouse_Button]i32 {
	.Left   = glfw.MOUSE_BUTTON_LEFT,
	.Right  = glfw.MOUSE_BUTTON_RIGHT,
	.Middle = glfw.MOUSE_BUTTON_MIDDLE,
}

Buttons :: struct($E: typeid) {
	down:     bit_set[E], // held right now
	pressed:  bit_set[E], // went down this frame
	released: bit_set[E], // went up this frame
}

Input :: struct {
	keyboard_buttons: Buttons(Keyboard_Key),
	mouse_buttons:    Buttons(Mouse_Button),
	mouse_pos:        [2]f32,
	mouse_delta:      [2]f32,
	mouse_scroll:     [2]f32,
}

@(private = "file")
scroll_accum: [2]f32

@(private = "file")
scroll_callback :: proc "c" (window: glfw.WindowHandle, x, y: f64) {
	scroll_accum += {f32(x), f32(y)}
}

init :: proc(window: glfw.WindowHandle) -> (input: Input) {
	glfw.SetInputMode(window, glfw.STICKY_KEYS, 1)
	glfw.SetInputMode(window, glfw.STICKY_MOUSE_BUTTONS, 1)
	glfw.SetScrollCallback(window, scroll_callback)

	x, y := glfw.GetCursorPos(window)
	input.mouse_pos = {f32(x), f32(y)}
	return
}

update :: proc(input: ^Input, window: glfw.WindowHandle) {
	keys: bit_set[Keyboard_Key]
	for glfw_key, key in KEYBOARD_KEY_TO_GLFW {
		if glfw.GetKey(window, glfw_key) == glfw.PRESS do keys += {key}
	}
	update_buttons(&input.keyboard_buttons, keys)

	mouse: bit_set[Mouse_Button]
	for glfw_button, button in MOUSE_BUTTON_TO_GLFW {
		if glfw.GetMouseButton(window, glfw_button) == glfw.PRESS do mouse += {button}
	}
	update_buttons(&input.mouse_buttons, mouse)

	x, y := glfw.GetCursorPos(window)
	pos := [2]f32{f32(x), f32(y)}
	input.mouse_delta = pos - input.mouse_pos
	input.mouse_pos = pos

	input.mouse_scroll = scroll_accum
	scroll_accum = {}
}

@(private = "file")
update_buttons :: proc(b: ^Buttons($E), now: bit_set[E]) {
	b.pressed = now - b.down
	b.released = b.down - now
	b.down = now
}
