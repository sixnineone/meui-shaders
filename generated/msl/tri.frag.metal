// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Uniforms {
    metal::float2 screenSize;
    float clipEnabled;
    float _pad;
};
struct FsIn {
    metal::float3 bary;
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
    char _pad5[8];
};

struct fs_mainInput {
    metal::float3 bary [[user(loc0), center_perspective]];
    metal::float4 color [[user(loc1), center_perspective]];
    metal::float2 clipMin [[user(loc2), center_perspective]];
    metal::float2 clipMax [[user(loc3), center_perspective]];
    metal::float2 fragPos [[user(loc4), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const FsIn in = { varyings.bary, varyings.color, varyings.clipMin, varyings.clipMax, varyings.fragPos };
    bool local = {};
    bool local_1 = {};
    bool local_2 = {};
    bool local_3 = {};
    float _e3 = u.clipEnabled;
    if (_e3 > 0.5) {
        if (!((in.fragPos.x < in.clipMin.x))) {
            local_1 = in.fragPos.x >= in.clipMax.x;
        } else {
            local_1 = true;
        }
        bool _e22 = local_1;
        if (!(_e22)) {
            local_2 = in.fragPos.y < in.clipMin.y;
        } else {
            local_2 = true;
        }
        bool _e32 = local_2;
        if (!(_e32)) {
            local_3 = in.fragPos.y >= in.clipMax.y;
        } else {
            local_3 = true;
        }
        bool _e42 = local_3;
        local = _e42;
    } else {
        local = false;
    }
    bool _e44 = local;
    if (_e44) {
        metal::discard_fragment();
    }
    metal::float3 fw = metal::fwidth(in.bary);
    metal::float3 px = in.bary / metal::max(fw, metal::float3(0.000001));
    metal::float3 a = metal::clamp(px + metal::float3(0.5), metal::float3(0.0), metal::float3(1.0));
    float alpha = metal::min(metal::min(a.x, a.y), a.z);
    return fs_mainOutput { metal::float4(in.color.xyz, in.color.w * alpha) };
}
