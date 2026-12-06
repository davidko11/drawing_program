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

draw_rectangle :: proc(pos: rl.Vector2, width: f32, height: f32, rotation: f32, pixels: []rl.Color, color: rl.Color) {
    cos_r := math.cos(rotation)
    sin_r := math.sin(rotation)

    cx := pos.x + width/2
    cy := pos.y + height/2

    bound_w := math.abs(width*cos_r) + math.abs(height*sin_r)
    bound_h := math.abs(width*sin_r) + math.abs(height*cos_r)

    min_x := int(math.floor(cx - bound_w / 2))
    max_x := int(math.ceil(cx + bound_w / 2))
    min_y := int(math.floor(cy - bound_h / 2))
    max_y := int(math.ceil(cy + bound_h / 2))

    for x in min_x..<max_x {
        for y in min_y..<max_y {
            dx := f32(x) + 0.5 - cx
            dy := f32(y) + 0.5 - cy

            rx := dx*cos_r + dy*sin_r
            ry := -dx*sin_r + dy*cos_r

            px := int(math.round(cx + rx))
            py := int(math.round(cy + ry))

            if math.abs(rx) <= width/2 && math.abs(ry) <= height/2 {
                idx, out_of_bounds := pixel_pos_to_idx(x, y)

                if !out_of_bounds {
                    pixels[idx] = color
                }
            }
        }
    }
}

draw_line :: proc(p1: rl.Vector2, p2: rl.Vector2, thickness: f32, color: rl.Color, pixels: []rl.Color,) {
    dx := p2.x - p1.x
    dy := p2.y - p1.y

    length_sq := dx*dx + dy*dy

    half := thickness / 2

    // Bounding box.
    min_x := int(math.floor(min(p1.x, p2.x) - half))
    max_x := int(math.ceil(max(p1.x, p2.x) + half))
    min_y := int(math.floor(min(p1.y, p2.y) - half))
    max_y := int(math.ceil(max(p1.y, p2.y) + half))

    for y in min_y..<max_y {
        for x in min_x..<max_x {
            // Pixel center.
            px := f32(x) + 0.5
            py := f32(y) + 0.5

            // Vector from p1 to pixel.
            vx := px - p1.x
            vy := py - p1.y

            // Project pixel onto line segment.
            t: f32 = 0

            if length_sq > 0 {
                t = (vx*dx + vy*dy) / length_sq
                t = max(0, min(1, t))
            }

            // Closest point on line segment.
            closest_x := p1.x + t*dx
            closest_y := p1.y + t*dy

            // Distance to closest point.
            dist_x := px - closest_x
            dist_y := py - closest_y

            distance_sq := dist_x*dist_x + dist_y*dist_y

            if distance_sq <= half*half {
                idx, out_of_bounds := pixel_pos_to_idx(x, y)

                if !out_of_bounds {
                    pixels[idx] = color
                }
            }
        }
    }
}

update_pixels :: proc(pixels: []rl.Color, brush_color: rl.Color) {
    @(static) prev_mouse_pos: rl.Vector2
    @(static) has_prev := false
    @(static)brush_size: f32 = 5
    @(static)changing_brush_size := false
    @(static)size_anchor: rl.Vector2
    @(static)prev_dist: rl.Vector2
    brush_size = clamp(brush_size, 0.5, 350)
    mouse_pos := rl.GetMousePosition()
    dist := mouse_pos - size_anchor

    if !has_prev {
        prev_mouse_pos = mouse_pos
        prev_dist = dist
        has_prev = true
    }

    if changing_brush_size {
        rl.DrawRing(size_anchor, brush_size-1, brush_size, 0, 360, 32, rl.BLUE)
    }
     else {
        rl.DrawRing(rl.GetMousePosition(), brush_size-1, brush_size, 0, 360, 32, rl.BLUE)
    }

    if rl.IsKeyDown(rl.KeyboardKey.LEFT_SHIFT) && rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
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
    else {
        changing_brush_size = false
    }
    if !changing_brush_size {
        if rl.IsMouseButtonDown(rl.MouseButton.LEFT) {
            draw_line(mouse_pos, prev_mouse_pos, brush_size*2, brush_color, pixels)
        }
        if rl.IsMouseButtonDown(rl.MouseButton.RIGHT) {
            draw_line(mouse_pos, prev_mouse_pos, brush_size*2, rl.BLANK, pixels)
        }
    }

    prev_mouse_pos = mouse_pos
    prev_dist = dist
}

main :: proc() {
    rl.InitWindow(WIDTH, HEIGHT, "thingy")

    pixels := make([]rl.Color, WIDTH * HEIGHT)
    defer delete(pixels)

    slice.fill(pixels, rl.BLANK)
    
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
        
        update_pixels(pixels, rl.BLUE)
        rl.BeginDrawing()
        rl.ClearBackground(rl.BLACK)

        rl.DrawTexture(texture, 0, 0, rl.WHITE)
        rl.UpdateTexture(texture, raw_data(pixels))

        rl.EndDrawing()
    }
}