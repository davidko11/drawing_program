package main

WIDTH :: 800
HEIGHT :: 600


import "core:fmt"
import "core:slice"
import rl "vendor:raylib"

pixel_index_to_pos :: proc(idx: int) -> rl.Vector2 {
    x := idx%WIDTH
    y := idx/WIDTH

    return rl.Vector2{f32(x), f32(y)}
}



draw_circle :: proc(pixels: []rl.Color, center: rl.Vector2, radius: f32, color: rl.Color) {
    i: int = 0
    for i < WIDTH * HEIGHT {
        if rl.Vector2Distance(pixel_index_to_pos(i), center) <= radius {
            pixels[i] = color
        }
        i+=1
    }
}

point_between_points :: proc(p1: rl.Vector2, p2: rl.Vector2, t: f32) -> rl.Vector2 {
    out := (1-t)*p1 + t*p2
    return out
}

draw_line :: proc(p1: rl.Vector2, p2: rl.Vector2, radius: f32, color: rl.Color) {
    for i:=0.0; i <= 1; i+=0.01 {
        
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

   

    i: int = 0
    for i < WIDTH * HEIGHT {
        if rl.Vector2Distance(pixel_index_to_pos(i), mouse_pos) <= 5 && rl.IsMouseButtonDown(rl.MouseButton.LEFT){
            pixels[i] = rl.BLUE
        }
        i+=1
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