// rectclip.frag — rect.frag plus path-clip plane discard (SDL GPU
// pipeline variant; canonical rect.frag is unchanged and scissor-only).
// Uniform layout: rect fields first (offsets identical to rect.frag's
// block prefixes used by the shared push code), then screenSize,
// clipEnabled, clipPlanes[24], clipRangeUnused.
struct Uniforms {
    color: vec4f,
    color2: vec4f,
    blendMode: u32,
    shapeType: u32,
    gradientType: u32,
    _pad: u32,
    screenSize: vec2f,
    clipEnabled: f32,
    _pad2: f32,
    clipPlanes: array<vec4f, 24>,
};

@group(3) @binding(0) var<uniform> u: Uniforms;

struct FsIn {
    @location(0) local: vec2f,
    @location(1) fragPos: vec2f,
    @location(2) clipRange: vec2f,
};

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    if (u.clipEnabled > 0.5) {
        let base = u32(in.clipRange.x + 0.5);
        let count = u32(in.clipRange.y + 0.5);
        for (var i: u32 = 0u; i < 24u; i = i + 1u) {
            if (i >= count) { break; }
            let pl = u.clipPlanes[base + i];
            if (dot(pl.xy, in.fragPos) + pl.z < 0.0) { discard; }
        }
    }
    var src = u.color;
    if (u.gradientType > 0u) {
        var t = 0.5;
        if (u.gradientType == 1u) { t = clamp(in.local.x + 0.5, 0.0, 1.0); }
        else if (u.gradientType == 2u) { t = clamp(in.local.y + 0.5, 0.0, 1.0); }
        else if (u.gradientType == 3u) { t = clamp(length(in.local) * 1.414, 0.0, 1.0); }
        src = mix(u.color, u.color2, t);
    }
    var edgeDist = 0.5 - max(abs(in.local.x), abs(in.local.y));
    if (u.shapeType == 1u) { edgeDist = 0.5 - length(in.local); }
    let d = fwidth(edgeDist) * 1.5;
    let coverage = smoothstep(-d, d, edgeDist);
    return vec4f(src.rgb, src.a * coverage);
}
