struct Uniforms {
    color: vec4f,
    color2: vec4f,
    blendMode: u32,
    shapeType: u32,
    gradientType: u32,
    _pad: u32,
};

@group(3) @binding(0) var<uniform> u: Uniforms;

@fragment
fn fs_main(@location(0) local: vec2f) -> @location(0) vec4f {
    var src = u.color;
    if (u.gradientType > 0u) {
        var t = 0.5;
        if (u.gradientType == 1u) { t = clamp(local.x + 0.5, 0.0, 1.0); }
        else if (u.gradientType == 2u) { t = clamp(local.y + 0.5, 0.0, 1.0); }
        else if (u.gradientType == 3u) { t = clamp(length(local) * 1.414, 0.0, 1.0); }
        src = mix(u.color, u.color2, t);
    }
    var edgeDist = 0.5 - max(abs(local.x), abs(local.y));
    if (u.shapeType == 1u) { edgeDist = 0.5 - length(local); }
    let d = fwidth(edgeDist) * 1.5;
    let coverage = smoothstep(-d, d, edgeDist);
    return vec4f(src.rgb, src.a * coverage);
}
