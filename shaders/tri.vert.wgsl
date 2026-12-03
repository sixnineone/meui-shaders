struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(2) @binding(0) var<uniform> u: Uniforms;

struct VsIn {
    @location(0) pos: vec2f,
    @location(1) bary: vec3f,
    @location(2) color: vec4f,
    @location(3) clipMin: vec2f,
    @location(4) clipMax: vec2f,
};

struct VsOut {
    @builtin(position) position: vec4f,
    @location(0) bary: vec3f,
    @location(1) color: vec4f,
    @location(2) clipMin: vec2f,
    @location(3) clipMax: vec2f,
    @location(4) fragPos: vec2f,
};

@vertex
fn vs_main(in: VsIn) -> VsOut {
    var out: VsOut;
    out.fragPos = vec2f(in.pos.x, u.screenSize.y - in.pos.y);
    let ndc = in.pos / u.screenSize;
    out.position = vec4f(ndc.x * 2.0 - 1.0, 1.0 - ndc.y * 2.0, 0.0, 1.0);
    out.bary = in.bary;
    out.color = in.color;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    return out;
}
