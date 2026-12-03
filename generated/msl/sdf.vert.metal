// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct type_3 {
    metal::float4 inner[24];
};
struct Uniforms {
    metal::float2 screenSize;
    float clipEnabled;
    float _pad;
    type_3 clipPlanes;
};
struct VsIn {
    metal::float2 pos;
    metal::float2 local;
    metal::float2 half_;
    float radius;
    float style;
    float strokeW;
    char _pad6[12];
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 uv;
    float mode;
    float texUnit;
    float aa;
    char _pad13[4];
    metal::float2 clipRange;
    metal::float4 gradA;
    metal::float4 gradB;
};
struct VsOut {
    metal::float4 position;
    metal::float4 localHalf;
    metal::float4 params;
    metal::float4 color;
    metal::float4 clipRect;
    metal::float4 uvUnitAa;
    metal::float4 clipRangeGradA;
    metal::float4 grad;
    metal::float4 fragGradBz;
};

struct vs_mainInput {
    metal::float2 pos [[attribute(0)]];
    metal::float2 local [[attribute(1)]];
    metal::float2 half_ [[attribute(2)]];
    float radius [[attribute(3)]];
    float style [[attribute(4)]];
    float strokeW [[attribute(5)]];
    metal::float4 color [[attribute(6)]];
    metal::float2 clipMin [[attribute(7)]];
    metal::float2 clipMax [[attribute(8)]];
    metal::float2 uv [[attribute(9)]];
    float mode [[attribute(10)]];
    float texUnit [[attribute(11)]];
    float aa [[attribute(12)]];
    metal::float2 clipRange [[attribute(13)]];
    metal::float4 gradA [[attribute(14)]];
    metal::float4 gradB [[attribute(15)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float4 localHalf [[user(loc0), center_perspective]];
    metal::float4 params [[user(loc1), center_perspective]];
    metal::float4 color [[user(loc2), center_perspective]];
    metal::float4 clipRect [[user(loc3), center_perspective]];
    metal::float4 uvUnitAa [[user(loc4), center_perspective]];
    metal::float4 clipRangeGradA [[user(loc5), center_perspective]];
    metal::float4 grad [[user(loc6), center_perspective]];
    metal::float4 fragGradBz [[user(loc7), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.pos, varyings.local, varyings.half_, varyings.radius, varyings.style, varyings.strokeW, {}, varyings.color, varyings.clipMin, varyings.clipMax, varyings.uv, varyings.mode, varyings.texUnit, varyings.aa, {}, varyings.clipRange, varyings.gradA, varyings.gradB };
    VsOut out = {};
    out.localHalf = metal::float4(in.local, in.half_);
    out.params = metal::float4(in.radius, in.style, in.strokeW, in.mode);
    out.color = in.color;
    out.clipRect = metal::float4(in.clipMin, in.clipMax);
    out.uvUnitAa = metal::float4(in.uv, in.texUnit, in.aa);
    out.clipRangeGradA = metal::float4(in.clipRange, in.gradA.xy);
    out.grad = metal::float4(in.gradA.zw, in.gradB.xy);
    float _e40 = u.screenSize.y;
    out.fragGradBz = metal::float4(in.pos.x, _e40 - in.pos.y, in.gradB.z, 0.0);
    metal::float2 _e51 = u.screenSize;
    metal::float2 ndc = in.pos / _e51;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    VsOut _e67 = out;
    const auto _tmp = _e67;
    return vs_mainOutput { _tmp.position, _tmp.localHalf, _tmp.params, _tmp.color, _tmp.clipRect, _tmp.uvUnitAa, _tmp.clipRangeGradA, _tmp.grad, _tmp.fragGradBz };
}
