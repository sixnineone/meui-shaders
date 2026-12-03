struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(0) @binding(0) var<uniform> u: Uniforms;

struct VsIn {
    @location(0) center: vec2f,
    @location(1) local: vec2f,
    @location(2) half: vec2f,
    @location(3) angle: f32,
    @location(4) color: vec4f,
    @location(5) shapeType: f32,
    @location(6) clipMin: vec2f,
    @location(7) clipMax: vec2f,
};

struct VsOut {
    @builtin(position) position: vec4f,
    @location(0) local: vec2f,
    @location(1) color: vec4f,
    @location(2) shapeType: f32,
    @location(3) clipMin: vec2f,
    @location(4) clipMax: vec2f,
    @location(5) fragPos: vec2f,
};

@vertex
fn vs_main(in: VsIn) -> VsOut {
    var out: VsOut;
    out.local = in.local;
    out.color = in.color;
    out.shapeType = in.shapeType;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    let c = cos(in.angle);
    let s = sin(in.angle);
    let off = in.local * 2.0 * in.half;
    let world = in.center + vec2f(c * off.x - s * off.y, s * off.x + c * off.y);
    out.fragPos = vec2f(world.x, u.screenSize.y - world.y);
    let ndc = world / u.screenSize;
    out.position = vec4f(ndc.x * 2.0 - 1.0, 1.0 - ndc.y * 2.0, 0.0, 1.0);
    return out;
}
