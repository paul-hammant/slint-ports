// The settings, by the keys that effect.toml gives them.
struct Params {
    strength: f32,
    seconds: f32,
    lean: f32,
    tint: vec4<f32>,
}

// How bright the band is at `d` from its middle.
fn band(d: f32) -> f32 {
    return exp(-d * d * 90.0);
}

// The colour at `uv`, 0 to 1 across and down, in light.
fn effect(uv: vec2<f32>) -> vec4<f32> {
    let c = sample(uv);
    // From just off one side to just off the other.
    let at = fract(frame.clip_time / params.seconds) * 1.8 - 0.4;
    let x = uv.x + select(0.0, (uv.y - 0.5) * 0.35, params.lean > 0.5);
    let lit = band(x - at) * params.strength * 0.012;
    let tint = from_display(params.tint.rgb);
    return vec4<f32>(c.rgb * (1.0 + lit) + tint * lit * 0.35 * c.a, c.a);
}
