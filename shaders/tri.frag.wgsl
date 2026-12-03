struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(3) @binding(0) var<uniform> u: Uniforms;

struct FsIn {
    @location(0) bary: vec3f,
    @location(1) color: vec4f,
    @location(2) clipMin: vec2f,
    @location(3) clipMax: vec2f,
    @location(4) fragPos: vec2f,
};

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    if (u.clipEnabled > 0.5 &&
        (in.fragPos.x < in.clipMin.x || in.fragPos.x >= in.clipMax.x ||
         in.fragPos.y < in.clipMin.y || in.fragPos.y >= in.clipMax.y)) {
        discard;
    }
    let fw = fwidth(in.bary);
    let px = in.bary / max(fw, vec3f(1e-6));
    let a = clamp(px + 0.5, vec3f(0.0), vec3f(1.0));
    let alpha = min(min(a.x, a.y), a.z);
    return vec4f(in.color.rgb, in.color.a * alpha);
}
