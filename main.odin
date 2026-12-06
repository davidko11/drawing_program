package main

WIDTH :: 800
HEIGHT :: 600


import "core:fmt"
import "core:slice"
import rl "vendor:raylib"
import "core:math"

pixel_index_to_pos :: proc(idx: int) -> rl.Vector2 {
    x := idx%WIDTH
    y := idx/WIDTH

    return rl.Vector2{f32(x), f32(y)}
}

pixel_pos_to_idx :: proc(x, y: int) -> (idx: int, out_of_bounds: bool) {
    if x < 0 || x >= WIDTH || y < 0 || y >= HEIGHT {
        return 0, true
    }

    return x + WIDTH * y, false
}



draw_circle :: proc(pixels: []rl.Color, center: rl.Vector2, radius: f32, color: rl.Color) {

    top_left := center - rl.Vector2{radius, radius}
    bottom_right := center + rl.Vector2{radius, radius}

    for x in int(math.floor(top_left.x))..=int(math.ceil(bottom_right.x)) {
        for y in int(math.floor(top_left.y))..=int(math.ceil(bottom_right.y)) {

            i, out_of_bounds := pixel_pos_to_idx(x, y)

            if rl.Vector2Distance(pixel_index_to_pos(i), center) <= radius && !out_of_bounds {
                pixels[i] = color
            }
        }
    }
}

point_between_points :: proc(p1: rl.Vector2, p2: rl.Vector2, t: f32) -> rl.Vector2 {
    out := (1-t)*p1 + t*p2
    return out
}

draw_line :: proc(p1: rl.Vector2, p2: rl.Vector2, radius: f32, color: rl.Color, pixels: []rl.Color) {
    for i: f32 = 0.0; i <= 1; i+=0.01 {
        draw_circle(pixels, point_between_points(p1, p2, i), radius, color)
    } 
}

update_pixels :: proc(pixels: []rl.Color) {
    @(static) prev_mouse_pos: rl.Vector2
    @(static) has_prev := false

    mouse_pos := rl.GetMousePosition()

    if !has_prev {
        prev_mouse_pos = mouse_pos
        has_prev = true
    }

    if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
        draw_line(mouse_pos, prev_mouse_pos, 5, rl.BLUE, pixels)
    }

    prev_mouse_pos = mouse_pos
}

main :: proc() {
    rl.InitWindow(WIDTH, HEIGHT, "thingy")

    pixels := make([]rl.Color, WIDTH * HEIGHT)
    defer delete(pixels)

    slice.fill(pixels, rl.BLACK)
    
    img := rl.Image{
        raw_data(pixels),
        WIDTH,
        HEIGHT,
        1,
        .UNCOMPRESSED_R8G8B8A8
    }

    texture := rl.LoadTextureFromImage(img)
    defer rl.UnloadTexture(texture)

    defer rl.CloseWindow()

    for !rl.WindowShouldClose() {
        update_pixels(pixels)
        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        rl.DrawTexture(texture, 0, 0, rl.WHITE)
        rl.UpdateTexture(texture, raw_data(pixels))

        rl.EndDrawing()
    }
}