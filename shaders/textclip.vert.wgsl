// textclip.vert — text.vert plus a per-vertex clipPlane range
// (SDL GPU pipeline variant; canonical text.vert is unchanged).
struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(1) @binding(0) var<uniform> u: Uniforms;

struct VsIn {
    @location(0) pos: vec2f,
    @location(1) uv: vec2f,
    @location(2) color: vec4f,
    @location(3) clipMin: vec2f,
    @location(4) clipMax: vec2f,
    @location(5) clipRange: vec2f,
};

struct VsOut {
    @builtin(position) position: vec4f,
    @location(0) uv: vec2f,
    @location(1) color: vec4f,
    @location(2) clipMin: vec2f,
    @location(3) clipMax: vec2f,
    @location(4) fragPos: vec2f,
    @location(5) clipRange: vec2f,
};

@vertex
fn vs_main(in: VsIn) -> VsOut {
    var out: VsOut;
    out.uv = in.uv;
    out.color = in.color;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    out.clipRange = in.clipRange;
    out.fragPos = vec2f(in.pos.x, u.screenSize.y - in.pos.y);
    let ndc = in.pos / u.screenSize;
    out.position = vec4f(ndc.x * 2.0 - 1.0, 1.0 - ndc.y * 2.0, 0.0, 1.0);
    return out;
}
