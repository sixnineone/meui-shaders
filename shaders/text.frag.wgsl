struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(2) @binding(0) var<uniform> u: Uniforms;
@group(0) @binding(0) var tex: texture_2d<f32>;
@group(0) @binding(1) var samp: sampler;

struct FsIn {
    @location(0) uv: vec2f,
    @location(1) color: vec4f,
    @location(2) clipMin: vec2f,
    @location(3) clipMax: vec2f,
    @location(4) fragPos: vec2f,
    @builtin(position) position: vec4f,
};

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    if (u.clipEnabled > 0.5 &&
        (in.fragPos.x < in.clipMin.x || in.fragPos.x >= in.clipMax.x ||
         in.fragPos.y < in.clipMin.y || in.fragPos.y >= in.clipMax.y)) {
        discard;
    }
    let t = textureSample(tex, samp, in.uv);
    // Glyph atlas stores per-channel coverage; image textures are already
    // premultiplied. The pipeline selects one path with a specialization
    // constant in the integrated renderer.
    let m = t.rgb;
    let a = (m.r + m.g + m.b) / 3.0 * in.color.a;
    return vec4f(in.color.rgb * m * in.color.a, a);
}
