// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct type_4 {
    metal::float4 inner[24];
};
struct Uniforms {
    metal::float4 color;
    metal::float4 color2_;
    uint blendMode;
    uint shapeType;
    uint gradientType;
    uint _pad;
    metal::float2 screenSize;
    float clipEnabled;
    float _pad2_;
    type_4 clipPlanes;
};
struct FsIn {
    metal::float2 local;
    metal::float2 fragPos;
    metal::float2 clipRange;
};
uint naga_f2u32(float value) {
    return static_cast<uint>(metal::clamp(value, 0.0, 4294967000.0));
}


struct fs_mainInput {
    metal::float2 local [[user(loc0), center_perspective]];
    metal::float2 fragPos [[user(loc1), center_perspective]];
    metal::float2 clipRange [[user(loc2), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const FsIn in = { varyings.local, varyings.fragPos, varyings.clipRange };
    uint i = 0u;
    metal::float4 src = {};
    float t = 0.5;
    float edgeDist = {};
    float _e3 = u.clipEnabled;
    if (_e3 > 0.5) {
        uint base = naga_f2u32(in.clipRange.x + 0.5);
        uint count = naga_f2u32(in.clipRange.y + 0.5);
        uint2 loop_bound = uint2(4294967295u);
        bool loop_init = true;
        while(true) {
            if (metal::all(loop_bound == uint2(0u))) { break; }
            loop_bound -= uint2(loop_bound.y == 0u, 1u);
            if (!loop_init) {
                uint _e36 = i;
                i = _e36 + 1u;
            }
            loop_init = false;
            uint _e18 = i;
            if (_e18 < 24u) {
            } else {
                break;
            }
            {
                uint _e21 = i;
                if (_e21 >= count) {
                    break;
                }
                uint _e25 = i;
                metal::float4 pl = u.clipPlanes.inner[metal::min(unsigned(base + _e25), 23u)];
                if ((metal::dot(pl.xy, in.fragPos) + pl.z) < 0.0) {
                    metal::discard_fragment();
                }
            }
        }
    }
    metal::float4 _e41 = u.color;
    src = _e41;
    uint _e45 = u.gradientType;
    if (_e45 > 0u) {
        uint _e52 = u.gradientType;
        if (_e52 == 1u) {
            t = metal::clamp(in.local.x + 0.5, 0.0, 1.0);
        } else {
            uint _e64 = u.gradientType;
            if (_e64 == 2u) {
                t = metal::clamp(in.local.y + 0.5, 0.0, 1.0);
            } else {
                uint _e76 = u.gradientType;
                if (_e76 == 3u) {
                    t = metal::clamp(metal::length(in.local) * 1.414, 0.0, 1.0);
                }
            }
        }
        metal::float4 _e88 = u.color;
        metal::float4 _e91 = u.color2_;
        float _e92 = t;
        src = metal::mix(_e88, _e91, _e92);
    }
    edgeDist = 0.5 - metal::max(metal::abs(in.local.x), metal::abs(in.local.y));
    uint _e106 = u.shapeType;
    if (_e106 == 1u) {
        edgeDist = 0.5 - metal::length(in.local);
    }
    float _e113 = edgeDist;
    float _e114 = metal::fwidth(_e113);
    float d = _e114 * 1.5;
    float _e118 = edgeDist;
    float coverage = metal::smoothstep(-(d), d, _e118);
    metal::float4 _e120 = src;
    float _e123 = src.w;
    return fs_mainOutput { metal::float4(_e120.xyz, _e123 * coverage) };
}
