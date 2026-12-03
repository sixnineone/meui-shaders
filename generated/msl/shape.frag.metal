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
    metal::float2 local;
    char _pad1[8];
    metal::float4 color;
    float shapeType;
    char _pad3[4];
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
};

struct fs_mainInput {
    metal::float2 local [[user(loc0), center_perspective]];
    metal::float4 color [[user(loc1), center_perspective]];
    float shapeType [[user(loc2), center_perspective]];
    metal::float2 clipMin [[user(loc3), center_perspective]];
    metal::float2 clipMax [[user(loc4), center_perspective]];
    metal::float2 fragPos [[user(loc5), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const FsIn in = { varyings.local, {}, varyings.color, varyings.shapeType, {}, varyings.clipMin, varyings.clipMax, varyings.fragPos };
    bool local = {};
    bool local_1 = {};
    bool local_2 = {};
    bool local_3 = {};
    float edgeDist = {};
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
    edgeDist = 0.5 - metal::max(metal::abs(in.local.x), metal::abs(in.local.y));
    if (in.shapeType > 0.5) {
        edgeDist = 0.5 - metal::length(in.local);
    }
    float _e62 = edgeDist;
    float _e63 = metal::fwidth(_e62);
    float d = _e63 * 1.5;
    float _e67 = edgeDist;
    float coverage = metal::smoothstep(-(d), d, _e67);
    return fs_mainOutput { metal::float4(in.color.xyz, in.color.w * coverage) };
}
