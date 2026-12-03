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
    metal::float2 center;
    metal::float2 local;
    metal::float2 half_;
    float angle;
    char _pad4[4];
    metal::float4 color;
    float shapeType;
    char _pad6[4];
    metal::float2 clipMin;
    metal::float2 clipMax;
    char _pad8[8];
};
struct VsOut {
    metal::float4 position;
    metal::float2 local;
    char _pad2[8];
    metal::float4 color;
    float shapeType;
    char _pad4[4];
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
};

struct vs_mainInput {
    metal::float2 center [[attribute(0)]];
    metal::float2 local [[attribute(1)]];
    metal::float2 half_ [[attribute(2)]];
    float angle [[attribute(3)]];
    metal::float4 color [[attribute(4)]];
    float shapeType [[attribute(5)]];
    metal::float2 clipMin [[attribute(6)]];
    metal::float2 clipMax [[attribute(7)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float2 local [[user(loc0), center_perspective]];
    metal::float4 color [[user(loc1), center_perspective]];
    float shapeType [[user(loc2), center_perspective]];
    metal::float2 clipMin [[user(loc3), center_perspective]];
    metal::float2 clipMax [[user(loc4), center_perspective]];
    metal::float2 fragPos [[user(loc5), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.center, varyings.local, varyings.half_, varyings.angle, {}, varyings.color, varyings.shapeType, {}, varyings.clipMin, varyings.clipMax };
    VsOut out = {};
    out.local = in.local;
    out.color = in.color;
    out.shapeType = in.shapeType;
    out.clipMin = in.clipMin;
    out.clipMax = in.clipMax;
    float c = metal::cos(in.angle);
    float s = metal::sin(in.angle);
    metal::float2 off = (in.local * 2.0) * in.half_;
    metal::float2 world = in.center + metal::float2((c * off.x) - (s * off.y), (s * off.x) + (c * off.y));
    float _e39 = u.screenSize.y;
    out.fragPos = metal::float2(world.x, _e39 - world.y);
    metal::float2 _e45 = u.screenSize;
    metal::float2 ndc = world / _e45;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    VsOut _e61 = out;
    const auto _tmp = _e61;
    return vs_mainOutput { _tmp.position, _tmp.local, _tmp.color, _tmp.shapeType, _tmp.clipMin, _tmp.clipMax, _tmp.fragPos };
}
