package main

import rl "vendor:raylib"
import "core:math"

brush_size: f32 = 5
changing_brush_size := false
size_anchor: rl.Vector2

update_pixels :: proc(pixels: []rl.Color, brush_color: rl.Color, BG_color: rl.Color) {
    @(static) prev_mouse_pos: rl.Vector2
    @(static) has_prev := false
    @(static)prev_dist: rl.Vector2
    brush_size = clamp(brush_size, 0.5, 350)
    mouse_pos := rl.GetMousePosition()
    dist := mouse_pos - size_anchor

    if !has_prev {
        prev_mouse_pos = mouse_pos
        prev_dist = dist
        has_prev = true
    }

    if rl.IsKeyDown(rl.KeyboardKey.LEFT_SHIFT) {
        if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
            if !changing_brush_size {
                changing_brush_size = true
                size_anchor = mouse_pos
            }
            

            if math.abs(mouse_pos.x - prev_mouse_pos.x) > 0.1 {
                if math.abs(prev_dist.x) < math.abs(dist.x) {
                    brush_size += dist.x * 0.1
                }
                else if math.abs(prev_dist.x) > math.abs(dist.x) {
                    brush_size -= dist.x * 0.025
                }

            }
        }

        if rl.IsKeyPressed(rl.KeyboardKey.LEFT_CONTROL) {
            brush_size = 5
        }
        
    }
    else {
        changing_brush_size = false
    }
    if !changing_brush_size {
        if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
            draw_line(mouse_pos, prev_mouse_pos, brush_size*2, brush_color, pixels)
        }
        if rl.IsMouseButtonDown(rl.MouseButton.RIGHT) {
            draw_line(mouse_pos, prev_mouse_pos, brush_size*2, BG_color, pixels)
        }
    }

    prev_mouse_pos = mouse_pos
    prev_dist = dist
}