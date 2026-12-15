// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Uniforms {
    metal::float2 pos;
    metal::float2 size;
    metal::float2 screenSize;
    float angle;
    float _pad;
};
struct VsIn {
    metal::float2 pos;
    metal::float2 clipRange;
};
struct VsOut {
    metal::float4 position;
    metal::float2 local;
    metal::float2 fragPos;
    metal::float2 clipRange;
    char _pad4[8];
};

struct vs_mainInput {
    metal::float2 pos [[attribute(0)]];
    metal::float2 clipRange [[attribute(1)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float2 local [[user(loc0), center_perspective]];
    metal::float2 fragPos [[user(loc1), center_perspective]];
    metal::float2 clipRange [[user(loc2), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.pos, varyings.clipRange };
    VsOut out = {};
    metal::float2 _e5 = u.size;
    metal::float2 p = in.pos * _e5;
    float _e9 = u.angle;
    float c = metal::cos(_e9);
    float _e13 = u.angle;
    float s = metal::sin(_e13);
    metal::float2 rotated = metal::float2((p.x * c) - (p.y * s), (p.x * s) + (p.y * c));
    out.local = in.pos;
    metal::float2 _e30 = u.pos;
    metal::float2 finalPos = _e30 + rotated;
    float _e37 = u.screenSize.y;
    out.fragPos = metal::float2(finalPos.x, _e37 - finalPos.y);
    out.clipRange = in.clipRange;
    metal::float2 _e45 = u.screenSize;
    metal::float2 ndc = finalPos / _e45;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    VsOut _e61 = out;
    const auto _tmp = _e61;
    return vs_mainOutput { _tmp.position, _tmp.local, _tmp.fragPos, _tmp.clipRange };
}
