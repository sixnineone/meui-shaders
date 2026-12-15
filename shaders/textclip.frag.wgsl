// textclip.frag — text.frag plus path-clip plane discard (SDL GPU
// pipeline variant; canonical text.frag is unchanged). Uniform layout
// extends text.frag's block at the tail: clipPlanes[24] after
// colorMatrix, so the first 24 floats are identical to text.frag's.
struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    hasMatrix: f32,
    colorMatrix: array<vec4f, 5>,
    clipPlanes: array<vec4f, 24>,
};

@group(3) @binding(0) var<uniform> u: Uniforms;
@group(2) @binding(0) var tex: texture_2d<f32>;
@group(2) @binding(1) var samp: sampler;

struct FsIn {
    @location(0) uv: vec2f,
    @location(1) color: vec4f,
    @location(2) clipMin: vec2f,
    @location(3) clipMax: vec2f,
    @location(4) fragPos: vec2f,
    @location(5) clipRange: vec2f,
};

fn applyColorMatrix(c: vec4f) -> vec4f {
    let r = dot(u.colorMatrix[0], c) + u.colorMatrix[4].x;
    let g = dot(u.colorMatrix[1], c) + u.colorMatrix[4].y;
    let b = dot(u.colorMatrix[2], c) + u.colorMatrix[4].z;
    let a = dot(u.colorMatrix[3], c) + u.colorMatrix[4].w;
    return vec4f(clamp(r, 0.0, 1.0), clamp(g, 0.0, 1.0), clamp(b, 0.0, 1.0), clamp(a, 0.0, 1.0));
}

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    if (u.clipEnabled > 0.5) {
        if (in.fragPos.x < in.clipMin.x || in.fragPos.x >= in.clipMax.x ||
            in.fragPos.y < in.clipMin.y || in.fragPos.y >= in.clipMax.y) {
            discard;
        }
        let base = u32(in.clipRange.x + 0.5);
        let count = u32(in.clipRange.y + 0.5);
        for (var i: u32 = 0u; i < 24u; i = i + 1u) {
            if (i >= count) { break; }
            let pl = u.clipPlanes[base + i];
            if (dot(pl.xy, in.fragPos) + pl.z < 0.0) { discard; }
        }
    }
    let t = textureSample(tex, samp, in.uv);
    if (u.hasMatrix > 0.5) {
        let invA = 1.0 / max(t.a, 1e-4);
        let straightRGB = select(vec3f(0.0), t.rgb * invA, t.a > 1e-4);
        let straight = vec4f(straightRGB, t.a);
        let filtered = applyColorMatrix(straight) * vec4f(t.a, t.a, t.a, 1.0);
        return filtered * in.color;
    }
    let m = t.rgb;
    let a = (m.r + m.g + m.b) / 3.0 * in.color.a;
    return vec4f(in.color.rgb * m * in.color.a, a);
}
