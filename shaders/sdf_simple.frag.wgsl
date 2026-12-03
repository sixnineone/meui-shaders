// Simplified solid SDF fragment for backends whose full SDF shader hits a
// pipeline-compiler limit. No textures, no clip loop, no discard: rounded
// rectangle/ellipse fill and stroke only.
struct FsIn {
    @location(0) localHalf: vec4f,
    @location(1) params: vec4f, // radius, style, strokeW, mode
    @location(2) color: vec4f,
};

@fragment
fn fs_main(in: FsIn) -> @location(0) vec4f {
    let local = in.localHalf.xy;
    let half = in.localHalf.zw;
    let radius = in.params.x;
    let style = in.params.y;
    let strokeW = in.params.z;

    let q = abs(local) - (half - vec2f(radius));
    let d = length(max(q, vec2f(0.0))) + min(max(q.x, q.y), 0.0) - radius;
    let aa = max(fwidth(d), 1e-5);

    var alpha: f32;
    if (style < 0.5) {
        alpha = clamp(0.5 - d / aa, 0.0, 1.0);
    } else if (style < 2.5) {
        let sw = max(strokeW, 1.0);
        let outer = clamp(0.5 - d / aa, 0.0, 1.0);
        let inner = clamp(0.5 - (d + sw) / aa, 0.0, 1.0);
        alpha = outer - inner;
    } else {
        alpha = clamp(0.5 + d / aa, 0.0, 1.0);
    }
    return vec4f(in.color.rgb * alpha, in.color.a * alpha);
}
