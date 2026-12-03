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
    metal::float2 uv;
    char _pad1[8];
    metal::float4 color;
    metal::float2 clipMin;
    metal::float2 clipMax;
    metal::float2 fragPos;
    char _pad5[8];
    metal::float4 position;
};

struct fs_mainInput {
    metal::float2 uv [[user(loc0), center_perspective]];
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
, metal::float4 position [[position]]
, constant Uniforms& u [[buffer(0)]]
, metal::texture2d<float, metal::access::sample> tex [[texture(0)]]
, metal::sampler samp [[sampler(0)]]
) {
    const FsIn in = { varyings.uv, {}, varyings.color, varyings.clipMin, varyings.clipMax, varyings.fragPos, {}, position };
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
    metal::float4 t = tex.sample(samp, in.uv);
    metal::float3 m = t.xyz;
    float a = (((m.x + m.y) + m.z) / 3.0) * in.color.w;
    return fs_mainOutput { metal::float4((in.color.xyz * m) * in.color.w, a) };
}
