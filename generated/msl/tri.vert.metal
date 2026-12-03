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
    char _pad1[8];
    metal::float3 bary;
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
};
struct VsOut {
    metal::float4 position;
    metal::float3 bary;
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
    char _pad6[8];
};

struct vs_mainInput {
    metal::float2 pos [[attribute(0)]];
    metal::float3 bary [[attribute(1)]];
    metal::float4 color [[attribute(2)]];
    metal::float2 clipMin [[attribute(3)]];
    metal::float2 clipMax [[attribute(4)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float3 bary [[user(loc0), center_perspective]];
    metal::float4 color [[user(loc1), center_perspective]];
    metal::float2 clipMin [[user(loc2), center_perspective]];
    metal::float2 clipMax [[user(loc3), center_perspective]];
    metal::float2 fragPos [[user(loc4), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.pos, {}, varyings.bary, varyings.color, varyings.clipMin, varyings.clipMax };
    VsOut out = {};
    float _e8 = u.screenSize.y;
    out.fragPos = metal::float2(in.pos.x, _e8 - in.pos.y);
    metal::float2 _e16 = u.screenSize;
    metal::float2 ndc = in.pos / _e16;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    out.bary = in.bary;
    out.color = in.color;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    VsOut _e40 = out;
    const auto _tmp = _e40;
    return vs_mainOutput { _tmp.position, _tmp.bary, _tmp.color, _tmp.clipMin, _tmp.clipMax, _tmp.fragPos };
}
