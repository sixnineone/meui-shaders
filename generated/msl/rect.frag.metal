// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Uniforms {
    metal::float4 color;
    metal::float4 color2_;
    uint blendMode;
    uint shapeType;
    uint gradientType;
    uint _pad;
};

struct fs_mainInput {
    metal::float2 local [[user(loc0), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
) {
    const auto local = varyings.local;
    metal::float4 src = {};
    float t = 0.5;
    float edgeDist = {};
    metal::float4 _e3 = u.color;
    src = _e3;
    uint _e7 = u.gradientType;
    if (_e7 > 0u) {
        uint _e14 = u.gradientType;
        if (_e14 == 1u) {
            t = metal::clamp(local.x + 0.5, 0.0, 1.0);
        } else {
            uint _e25 = u.gradientType;
            if (_e25 == 2u) {
                t = metal::clamp(local.y + 0.5, 0.0, 1.0);
            } else {
                uint _e36 = u.gradientType;
                if (_e36 == 3u) {
                    t = metal::clamp(metal::length(local) * 1.414, 0.0, 1.0);
                }
            }
        }
        metal::float4 _e47 = u.color;
        metal::float4 _e50 = u.color2_;
        float _e51 = t;
        src = metal::mix(_e47, _e50, _e51);
    }
    edgeDist = 0.5 - metal::max(metal::abs(local.x), metal::abs(local.y));
    uint _e63 = u.shapeType;
    if (_e63 == 1u) {
        edgeDist = 0.5 - metal::length(local);
    }
    float _e69 = edgeDist;
    float _e70 = metal::fwidth(_e69);
    float d = _e70 * 1.5;
    float _e74 = edgeDist;
    float coverage = metal::smoothstep(-(d), d, _e74);
    metal::float4 _e76 = src;
    float _e79 = src.w;
    return fs_mainOutput { metal::float4(_e76.xyz, _e79 * coverage) };
}
