struct Uniforms {
    screenSize: vec2f,
    clipEnabled: f32,
    _pad: f32,
};

@group(0) @binding(0) var<uniform> u: Uniforms;

struct FsIn {
    @location(0) local: vec2f,
    @location(1) color: vec4f,
    @location(2) shapeType: f32,
    @location(3) clipMin: vec2f,
    @location(4) clipMax: vec2f,
    @location(5) fragPos: vec2f,
};

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    if (u.clipEnabled > 0.5 &&
        (in.fragPos.x < in.clipMin.x || in.fragPos.x >= in.clipMax.x ||
         in.fragPos.y < in.clipMin.y || in.fragPos.y >= in.clipMax.y)) {
        discard;
    }
    var edgeDist = 0.5 - max(abs(in.local.x), abs(in.local.y));
    if (in.shapeType > 0.5) {
        edgeDist = 0.5 - length(in.local);
    }
    let d = fwidth(edgeDist) * 1.5;
    let coverage = smoothstep(-d, d, edgeDist);
    return vec4f(in.color.rgb, in.color.a * coverage);
}
