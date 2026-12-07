package main

WIDTH :: 800
HEIGHT :: 600

import "core:slice"
import rl "vendor:raylib"
import "core:math"

draw_brush_ring :: proc() {
    if changing_brush_size {
        rl.DrawRing(size_anchor, brush_size-1, brush_size, 0, 360, 32, rl. BLUE)
    }
     else {
        rl.DrawRing(rl.GetMousePosition(), brush_size-1, brush_size, 0, 360, 32, rl.BLUE)
    }
}

main :: proc() {
    rl.InitWindow(WIDTH, HEIGHT, "thingy")

    pixels := make([]rl.Color, WIDTH * HEIGHT)
    defer delete(pixels)

    BG_color: rl.Color = rl.DARKGRAY

    slice.fill(pixels, BG_color)
    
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
        

        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        update_pixels(pixels, rl.BLUE, BG_color)
        rl.DrawTexture(texture, 0, 0, rl.WHITE)
        draw_brush_ring()
        rl.UpdateTexture(texture, raw_data(pixels))

        rl.EndDrawing()
    }
}