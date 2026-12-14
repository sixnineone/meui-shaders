struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    hasMatrix: f32,
    clipPlanes: array<vec4f, 24>,
    colorMatrix: array<vec4f, 5>,
};

@group(3) @binding(0) var<uniform> u: Uniforms;
@group(2) @binding(0) var tex0: texture_2d<f32>;
@group(2) @binding(1) var tex1: texture_2d<f32>;
@group(2) @binding(2) var tex2: texture_2d<f32>;
@group(2) @binding(3) var tex3: texture_2d<f32>;
@group(2) @binding(4) var tex4: texture_2d<f32>;
@group(2) @binding(5) var tex5: texture_2d<f32>;
@group(2) @binding(6) var tex6: texture_2d<f32>;
@group(2) @binding(7) var tex7: texture_2d<f32>;
@group(2) @binding(8) var samp: sampler;

struct FsIn {
    @location(0) localHalf: vec4f,
    @location(1) params: vec4f,
    @location(2) color: vec4f,
    @location(3) clipRect: vec4f,
    @location(4) uvUnitAa: vec4f,
    @location(5) clipRangeGradA: vec4f,
    @location(6) grad: vec4f,
    @location(7) fragGradBz: vec4f,
};

fn sampleUnit(unit: f32, uv: vec2f) -> vec4f {
    let u = u32(unit + 0.5);
    if (u == 0u) { return textureSampleLevel(tex0, samp, uv, 0.0); }
    if (u == 1u) { return textureSampleLevel(tex1, samp, uv, 0.0); }
    if (u == 2u) { return textureSampleLevel(tex2, samp, uv, 0.0); }
    if (u == 3u) { return textureSampleLevel(tex3, samp, uv, 0.0); }
    if (u == 4u) { return textureSampleLevel(tex4, samp, uv, 0.0); }
    if (u == 5u) { return textureSampleLevel(tex5, samp, uv, 0.0); }
    if (u == 6u) { return textureSampleLevel(tex6, samp, uv, 0.0); }
    return textureSampleLevel(tex7, samp, uv, 0.0);
}

fn gradientT(fragPos: vec2f, gradA: vec4f, gradB: vec4f) -> f32 {
    let kind = gradA.x;
    if (kind < 1.5) {
        let d = gradB.xy - gradA.yz;
        let dd = dot(d, d);
        if (dd < 1e-6) { return 0.0; }
        return dot(fragPos - gradA.yz, d) / dd;
    }
    if (kind < 2.5) {
        return length(fragPos - gradA.yz) / max(gradA.w, 1e-6);
    }
    let d = fragPos - gradA.yz;
    let a = atan2(d.y, d.x) - radians(gradA.w);
    let t = a / 6.28318530718;
    return t - floor(t);
}

fn baseColor(fragPos: vec2f, gradA: vec4f, gradB: vec4f, texUnit: f32, mode: f32, color: vec4f) -> vec4f {
    var rgb = color.rgb;
    var a = color.a;
    if (gradA.x > 0.5 && (mode < 0.5 || (mode > 2.5 && mode < 3.5))) {
        let g = sampleUnit(texUnit, vec2f(clamp(gradientT(fragPos, gradA, gradB), 0.0, 1.0), gradB.z));
        rgb = g.rgb;
        a = g.a * color.a;
    }
    return vec4f(rgb, a);
}

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    let fragPos = in.fragGradBz.xy;
    let gradA = vec4f(in.clipRangeGradA.zw, in.grad.xy);
    let gradB = vec4f(in.grad.zw, in.fragGradBz.z, 0.0);
    let mode = in.params.w;
    let clipMin = in.clipRect.xy;
    let clipMax = in.clipRect.zw;

    if (u.clipEnabled > 0.5) {
        if (fragPos.x < clipMin.x || fragPos.x >= clipMax.x ||
            fragPos.y < clipMin.y || fragPos.y >= clipMax.y) {
            discard;
        }
        let base = u32(in.clipRangeGradA.x + 0.5);
        let count = u32(in.clipRangeGradA.y + 0.5);
        for (var i: u32 = 0u; i < 24u; i = i + 1u) {
            if (i >= count) { break; }
            let pl = u.clipPlanes[base + i];
            if (dot(pl.xy, fragPos) + pl.z < 0.0) { discard; }
        }
    }

    if (mode > 0.5) {
        if (mode < 1.5) {
            let t = sampleUnit(in.uvUnitAa.z, in.uvUnitAa.xy);
            let m = t.rgb;
            let a = (m.r + m.g + m.b) / 3.0 * in.color.a;
            return vec4f(in.color.rgb * m * in.color.a, a);
        }
        if (mode < 2.5) {
            var img = sampleUnit(in.uvUnitAa.z, in.uvUnitAa.xy) * in.color;
            if (u.hasMatrix > 0.5) {
                let invA = 1.0 / max(img.a, 1e-4);
                let straight = vec4f(select(vec3f(0.0), img.rgb * invA, img.a > 1e-4), img.a);
                let f = vec4f(
                    clamp(dot(u.colorMatrix[0], straight) + u.colorMatrix[4].x, 0.0, 1.0),
                    clamp(dot(u.colorMatrix[1], straight) + u.colorMatrix[4].y, 0.0, 1.0),
                    clamp(dot(u.colorMatrix[2], straight) + u.colorMatrix[4].z, 0.0, 1.0),
                    clamp(dot(u.colorMatrix[3], straight) + u.colorMatrix[4].w, 0.0, 1.0));
                img = vec4f(f.rgb * f.a, f.a);
            }
            return img;
        }
        let bary = vec3f(in.localHalf.xy, in.localHalf.z);
        let fw = fwidth(bary);
        let px = bary / max(fw, vec3f(1e-6));
        var ac = step(vec3f(0.0), bary);
        if (in.uvUnitAa.w > 0.5) {
            ac = clamp(px + 0.5, vec3f(0.0), vec3f(1.0));
        }
        let base = baseColor(fragPos, gradA, gradB, in.uvUnitAa.z, mode, in.color);
        let ta = min(min(ac.x, ac.y), ac.z) * base.a;
        return vec4f(base.rgb * ta, ta);
    }

    let local = in.localHalf.xy;
    let half = in.localHalf.zw;
    let radius = in.params.x;
    let style = in.params.y;
    let strokeW = in.params.z;
    let q = abs(local) - (half - vec2f(radius));
    let d = length(max(q, vec2f(0.0))) + min(max(q.x, q.y), 0.0) - radius;
    let aa = select(1e-5, max(fwidth(d), 1e-5), in.uvUnitAa.w > 0.5);

    var alpha: f32;
    if (style < 0.5) {
        alpha = clamp(0.5 - d / aa, 0.0, 1.0);
    } else if (style < 1.5) {
        let sw = max(strokeW, 1.0);
        let outer = clamp(0.5 - d / aa, 0.0, 1.0);
        let inner = clamp(0.5 - (d + sw) / aa, 0.0, 1.0);
        alpha = outer - inner;
    } else if (style < 2.5) {
        let sw = max(strokeW, 1.0);
        let outer = clamp(0.5 - d / aa, 0.0, 1.0);
        let inner = clamp(0.5 - (d + sw) / aa, 0.0, 1.0);
        alpha = max(outer - inner, inner);
    } else {
        alpha = clamp(0.5 + d / aa, 0.0, 1.0);
    }
    let base = baseColor(fragPos, gradA, gradB, in.uvUnitAa.z, mode, in.color);
    let a = base.a * alpha;
    return vec4f(base.rgb * a, a);
}
