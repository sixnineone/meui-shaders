// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct FsIn {
    metal::float4 localHalf;
    metal::float4 params;
    metal::float4 color;
};

struct fs_mainInput {
    metal::float4 localHalf [[user(loc0), center_perspective]];
    metal::float4 params [[user(loc1), center_perspective]];
    metal::float4 color [[user(loc2), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
) {
    const FsIn in = { varyings.localHalf, varyings.params, varyings.color };
    float alpha = {};
    metal::float2 local = in.localHalf.xy;
    metal::float2 half_ = in.localHalf.zw;
    float radius = in.params.x;
    float style = in.params.y;
    float strokeW = in.params.z;
    metal::float2 q = metal::abs(local) - (half_ - metal::float2(radius));
    float d = (metal::length(metal::max(q, metal::float2(0.0))) + metal::min(metal::max(q.x, q.y), 0.0)) - radius;
    float _e26 = metal::fwidth(d);
    float aa = metal::max(_e26, 0.00001);
    if (style < 0.5) {
        alpha = metal::clamp(0.5 - (d / aa), 0.0, 1.0);
    } else {
        if (style < 2.5) {
            float sw = metal::max(strokeW, 1.0);
            float outer = metal::clamp(0.5 - (d / aa), 0.0, 1.0);
            float inner = metal::clamp(0.5 - ((d + sw) / aa), 0.0, 1.0);
            alpha = outer - inner;
        } else {
            alpha = metal::clamp(0.5 + (d / aa), 0.0, 1.0);
        }
    }
    float _e64 = alpha;
    float _e68 = alpha;
    return fs_mainOutput { metal::float4(in.color.xyz * _e64, in.color.w * _e68) };
}
