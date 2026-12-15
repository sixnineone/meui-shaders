// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Uniforms {
    metal::float2 screenSize;
    float clipEnabled;
    float _pad;
};
struct VsIn {
    metal::float2 pos;
    metal::float2 uv;
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 clipRange;
    char _pad6[8];
};
struct VsOut {
    metal::float4 position;
    metal::float2 uv;
    char _pad2[8];
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
    metal::float2 clipRange;
};

struct vs_mainInput {
    metal::float2 pos [[attribute(0)]];
    metal::float2 uv [[attribute(1)]];
    metal::float4 color [[attribute(2)]];
    metal::float2 clipMin [[attribute(3)]];
    metal::float2 clipMax [[attribute(4)]];
    metal::float2 clipRange [[attribute(5)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float2 uv [[user(loc0), center_perspective]];
    metal::float4 color [[user(loc1), center_perspective]];
    metal::float2 clipMin [[user(loc2), center_perspective]];
    metal::float2 clipMax [[user(loc3), center_perspective]];
    metal::float2 fragPos [[user(loc4), center_perspective]];
    metal::float2 clipRange [[user(loc5), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.pos, varyings.uv, varyings.color, varyings.clipMin, varyings.clipMax, varyings.clipRange };
    VsOut out = {};
    out.uv = in.uv;
    out.color = in.color;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    out.clipRange = in.clipRange;
    float _e18 = u.screenSize.y;
    out.fragPos = metal::float2(in.pos.x, _e18 - in.pos.y);
    metal::float2 _e26 = u.screenSize;
    metal::float2 ndc = in.pos / _e26;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    VsOut _e42 = out;
    const auto _tmp = _e42;
    return vs_mainOutput { _tmp.position, _tmp.uv, _tmp.color, _tmp.clipMin, _tmp.clipMax, _tmp.fragPos, _tmp.clipRange };
}
