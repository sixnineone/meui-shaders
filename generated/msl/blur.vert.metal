// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct VsOut {
    metal::float4 position;
    metal::float2 uv;
    char _pad2[8];
};

struct vs_mainInput {
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float2 uv [[user(loc0), center_perspective]];
};
vertex vs_mainOutput vs_main(
  uint idx [[vertex_id]]
) {
    VsOut out = {};
    float x = static_cast<float>((idx << 1u) & 2u);
    float y = static_cast<float>(idx & 2u);
    out.uv = metal::float2(x, y);
    out.position = metal::float4((x * 2.0) - 1.0, 1.0 - (y * 2.0), 0.0, 1.0);
    VsOut _e24 = out;
    const auto _tmp = _e24;
    return vs_mainOutput { _tmp.position, _tmp.uv };
}
