package main

import rl "vendor:raylib"
import math "core:math"

pixel_pos_to_idx :: proc(x, y: int) -> (idx: int, out_of_bounds: bool) {
    if x < 0 || x >= WIDTH || y < 0 || y >= HEIGHT {
        return 0, true
    }

    return x + WIDTH * y, false
}

pixel_index_to_pos :: proc(idx: int) -> rl.Vector2 {
    x := idx%WIDTH
    y := idx/WIDTH

    return rl.Vector2{f32(x), f32(y)}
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

            vx := px - p1.x
            vy := py - p1.y

            t: f32 = 0

            if length_sq > 0 {
                t = (vx*dx + vy*dy) / length_sq
                t = max(0, min(1, t))
            }

            closest_x := p1.x + t*dx
            closest_y := p1.y + t*dy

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