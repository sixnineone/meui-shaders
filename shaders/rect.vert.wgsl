struct Uniforms {
    pos: vec2f,
    size: vec2f,
    screenSize: vec2f,
    angle: f32,
    _pad: f32,
};

@group(1) @binding(0) var<uniform> u: Uniforms;

struct VsIn {
    @location(0) pos: vec2f,
};

struct VsOut {
    @builtin(position) position: vec4f,
    @location(0) local: vec2f,
};

@vertex
fn vs_main(in: VsIn) -> VsOut {
    var out: VsOut;
    let p = in.pos * u.size;
    let c = cos(u.angle);
    let s = sin(u.angle);
    let rotated = vec2f(p.x * c - p.y * s, p.x * s + p.y * c);
    out.local = in.pos;
    let finalPos = u.pos + rotated;
    let ndc = finalPos / u.screenSize;
    out.position = vec4f(ndc.x * 2.0 - 1.0, 1.0 - ndc.y * 2.0, 0.0, 1.0);
    return out;
}
