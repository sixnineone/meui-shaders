struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
    clipPlanes: array<vec4f, 24>,
};

@group(1) @binding(0) var<uniform> u: Uniforms;

struct VsIn {
    @location(0) pos: vec2f,
    @location(1) local: vec2f,
    @location(2) half: vec2f,
    @location(3) radius: f32,
    @location(4) style: f32,
    @location(5) strokeW: f32,
    @location(6) color: vec4f,
    @location(7) clipMin: vec2f,
    @location(8) clipMax: vec2f,
    @location(9) uv: vec2f,
    @location(10) mode: f32,
    @location(11) texUnit: f32,
    @location(12) aa: f32,
    @location(13) clipRange: vec2f,
    @location(14) gradA: vec4f,
    @location(15) gradB: vec4f,
};

struct VsOut {
    @builtin(position) position: vec4f,
    @location(0) localHalf: vec4f,   // local.xy, half.xy
    @location(1) params: vec4f,     // radius, style, strokeW, mode
    @location(2) color: vec4f,
    @location(3) clipRect: vec4f,   // min.xy, max.xy
    @location(4) uvUnitAa: vec4f,   // uv.xy, texUnit, aa
    @location(5) clipRangeGradA: vec4f, // range.xy, gradA.xy
    @location(6) grad: vec4f,       // gradA.zw, gradB.xy
    @location(7) fragGradBz: vec4f, // fragPos.xy, gradB.z, unused
};

@vertex
fn vs_main(in: VsIn) -> VsOut {
    var out: VsOut;
    out.localHalf = vec4f(in.local, in.half);
    out.params = vec4f(in.radius, in.style, in.strokeW, in.mode);
    out.color = in.color;
    out.clipRect = vec4f(in.clipMin, in.clipMax);
    out.uvUnitAa = vec4f(in.uv, in.texUnit, in.aa);
    out.clipRangeGradA = vec4f(in.clipRange, in.gradA.xy);
    out.grad = vec4f(in.gradA.zw, in.gradB.xy);
    out.fragGradBz = vec4f(in.pos.x, u.screenSize.y - in.pos.y, in.gradB.z, 0.0);
    let ndc = in.pos / u.screenSize;
    out.position = vec4f(ndc.x * 2.0 - 1.0, 1.0 - ndc.y * 2.0, 0.0, 1.0);
    return out;
}
