struct Uniforms {
    dir: vec2f,
    pixelSize: vec2f,
};

@group(3) @binding(0) var<uniform> u: Uniforms;
@group(2) @binding(0) var tex: texture_2d<f32>;
@group(2) @binding(1) var samp: sampler;

@fragment
fn fs_main(@location(0) uv: vec2f) -> @location(0) vec4f {
    var col = textureSample(tex, samp, uv) * 0.271;
    let o1 = u.dir * u.pixelSize;
    let o2 = o1 * 2.0;
    let o3 = o1 * 3.0;
    col += textureSample(tex, samp, uv + o1) * 0.217;
    col += textureSample(tex, samp, uv - o1) * 0.217;
    col += textureSample(tex, samp, uv + o2) * 0.111;
    col += textureSample(tex, samp, uv - o2) * 0.111;
    col += textureSample(tex, samp, uv + o3) * 0.037;
    col += textureSample(tex, samp, uv - o3) * 0.037;
    return col;
}
