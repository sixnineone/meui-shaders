// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct type_3 {
    metal::float4 inner[5];
};
struct Uniforms {
    metal::float2 screenSize;
    float clipEnabled;
    float hasMatrix;
    type_3 colorMatrix;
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

metal::float4 applyColorMatrix(
    metal::float4 c,
    constant Uniforms& u
) {
    metal::float4 _e4 = u.colorMatrix.inner[0];
    float _e10 = u.colorMatrix.inner[4].x;
    float r = metal::dot(_e4, c) + _e10;
    metal::float4 _e15 = u.colorMatrix.inner[1];
    float _e21 = u.colorMatrix.inner[4].y;
    float g = metal::dot(_e15, c) + _e21;
    metal::float4 _e26 = u.colorMatrix.inner[2];
    float _e32 = u.colorMatrix.inner[4].z;
    float b = metal::dot(_e26, c) + _e32;
    metal::float4 _e37 = u.colorMatrix.inner[3];
    float _e43 = u.colorMatrix.inner[4].w;
    float a = metal::dot(_e37, c) + _e43;
    return metal::float4(metal::clamp(r, 0.0, 1.0), metal::clamp(g, 0.0, 1.0), metal::clamp(b, 0.0, 1.0), metal::clamp(a, 0.0, 1.0));
}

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
    float _e51 = u.hasMatrix;
    if (_e51 > 0.5) {
        float invA = 1.0 / metal::max(t.w, 0.0001);
        metal::float3 straightRGB = (t.w > 0.0001) ? (t.xyz * invA) : metal::float3(0.0);
        metal::float4 straight = metal::float4(straightRGB, t.w);
        metal::float4 _e69 = applyColorMatrix(straight, u);
        metal::float4 filtered = _e69 * metal::float4(t.w, t.w, t.w, 1.0);
        return fs_mainOutput { filtered * in.color };
    }
    metal::float3 m = t.xyz;
    float a_1 = (((m.x + m.y) + m.z) / 3.0) * in.color.w;
    return fs_mainOutput { metal::float4((in.color.xyz * m) * in.color.w, a_1) };
}
