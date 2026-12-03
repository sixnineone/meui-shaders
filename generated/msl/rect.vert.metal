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
};
struct VsOut {
    metal::float4 position;
    metal::float2 local;
    char _pad2[8];
};

struct vs_mainInput {
    metal::float2 pos [[attribute(0)]];
};
struct vs_mainOutput {
    metal::float4 position [[position]];
    metal::float2 local [[user(loc0), center_perspective]];
};
vertex vs_mainOutput vs_main(
  vs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const VsIn in = { varyings.pos };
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
    metal::float2 _e34 = u.screenSize;
    metal::float2 ndc = finalPos / _e34;
    out.position = metal::float4((ndc.x * 2.0) - 1.0, 1.0 - (ndc.y * 2.0), 0.0, 1.0);
    VsOut _e50 = out;
    const auto _tmp = _e50;
    return vs_mainOutput { _tmp.position, _tmp.local };
}
