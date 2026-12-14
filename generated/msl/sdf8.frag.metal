// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct type_3 {
    metal::float4 inner[24];
};
struct type_4 {
    metal::float4 inner[5];
};
struct Uniforms {
    metal::float2 screenSize;
    float clipEnabled;
    float hasMatrix;
    type_3 clipPlanes;
    type_4 colorMatrix;
};
struct FsIn {
    metal::float4 localHalf;
    metal::float4 params;
    metal::float4 color;
    metal::float4 clipRect;
    metal::float4 uvUnitAa;
    metal::float4 clipRangeGradA;
    metal::float4 grad;
    metal::float4 fragGradBz;
};

uint naga_f2u32(float value) {
    return static_cast<uint>(metal::clamp(value, 0.0, 4294967000.0));
}

metal::float4 sampleUnit(
    float unit,
    metal::float2 uv,
    metal::texture2d<float, metal::access::sample> tex0_,
    metal::texture2d<float, metal::access::sample> tex1_,
    metal::texture2d<float, metal::access::sample> tex2_,
    metal::texture2d<float, metal::access::sample> tex3_,
    metal::texture2d<float, metal::access::sample> tex4_,
    metal::texture2d<float, metal::access::sample> tex5_,
    metal::texture2d<float, metal::access::sample> tex6_,
    metal::texture2d<float, metal::access::sample> tex7_,
    metal::sampler samp
) {
    uint u_1 = naga_f2u32(unit + 0.5);
    if (u_1 == 0u) {
        metal::float4 _e10 = tex0_.sample(samp, uv, metal::level(0.0));
        return _e10;
    }
    if (u_1 == 1u) {
        metal::float4 _e16 = tex1_.sample(samp, uv, metal::level(0.0));
        return _e16;
    }
    if (u_1 == 2u) {
        metal::float4 _e22 = tex2_.sample(samp, uv, metal::level(0.0));
        return _e22;
    }
    if (u_1 == 3u) {
        metal::float4 _e28 = tex3_.sample(samp, uv, metal::level(0.0));
        return _e28;
    }
    if (u_1 == 4u) {
        metal::float4 _e34 = tex4_.sample(samp, uv, metal::level(0.0));
        return _e34;
    }
    if (u_1 == 5u) {
        metal::float4 _e40 = tex5_.sample(samp, uv, metal::level(0.0));
        return _e40;
    }
    if (u_1 == 6u) {
        metal::float4 _e46 = tex6_.sample(samp, uv, metal::level(0.0));
        return _e46;
    }
    metal::float4 _e50 = tex7_.sample(samp, uv, metal::level(0.0));
    return _e50;
}

float gradientT(
    metal::float2 fragPos,
    metal::float4 gradA,
    metal::float4 gradB
) {
    float kind = gradA.x;
    if (kind < 1.5) {
        metal::float2 d = gradB.xy - gradA.yz;
        float dd = metal::dot(d, d);
        if (dd < 0.000001) {
            return 0.0;
        }
        return metal::dot(fragPos - gradA.yz, d) / dd;
    }
    if (kind < 2.5) {
        return metal::length(fragPos - gradA.yz) / metal::max(gradA.w, 0.000001);
    }
    metal::float2 d_1 = fragPos - gradA.yz;
    float a_1 = metal::atan2(d_1.y, d_1.x) - ((gradA.w) * 0.017453292519943295474);
    float t = a_1 / 6.2831855;
    return t - metal::floor(t);
}

metal::float4 baseColor(
    metal::float2 fragPos_1,
    metal::float4 gradA_1,
    metal::float4 gradB_1,
    float texUnit,
    float mode,
    metal::float4 color,
    metal::texture2d<float, metal::access::sample> tex0_,
    metal::texture2d<float, metal::access::sample> tex1_,
    metal::texture2d<float, metal::access::sample> tex2_,
    metal::texture2d<float, metal::access::sample> tex3_,
    metal::texture2d<float, metal::access::sample> tex4_,
    metal::texture2d<float, metal::access::sample> tex5_,
    metal::texture2d<float, metal::access::sample> tex6_,
    metal::texture2d<float, metal::access::sample> tex7_,
    metal::sampler samp
) {
    metal::float3 rgb = {};
    float a = {};
    bool local_3 = {};
    bool local_4 = {};
    bool local_5 = {};
    rgb = color.xyz;
    a = color.w;
    if (gradA_1.x > 0.5) {
        if (!((mode < 0.5))) {
            if (mode > 2.5) {
                local_5 = mode < 3.5;
            } else {
                local_5 = false;
            }
            bool _e27 = local_5;
            local_4 = _e27;
        } else {
            local_4 = true;
        }
        bool _e29 = local_4;
        local_3 = _e29;
    } else {
        local_3 = false;
    }
    bool _e31 = local_3;
    if (_e31) {
        float _e32 = gradientT(fragPos_1, gradA_1, gradB_1);
        metal::float4 _e38 = sampleUnit(texUnit, metal::float2(metal::clamp(_e32, 0.0, 1.0), gradB_1.z), tex0_, tex1_, tex2_, tex3_, tex4_, tex5_, tex6_, tex7_, samp);
        rgb = _e38.xyz;
        a = _e38.w * color.w;
    }
    metal::float3 _e43 = rgb;
    float _e44 = a;
    return metal::float4(_e43, _e44);
}

struct fs_mainInput {
    metal::float4 localHalf [[user(loc0), center_perspective]];
    metal::float4 params [[user(loc1), center_perspective]];
    metal::float4 color [[user(loc2), center_perspective]];
    metal::float4 clipRect [[user(loc3), center_perspective]];
    metal::float4 uvUnitAa [[user(loc4), center_perspective]];
    metal::float4 clipRangeGradA [[user(loc5), center_perspective]];
    metal::float4 grad [[user(loc6), center_perspective]];
    metal::float4 fragGradBz [[user(loc7), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
, metal::texture2d<float, metal::access::sample> tex0_ [[texture(0)]]
, metal::texture2d<float, metal::access::sample> tex1_ [[texture(1)]]
, metal::texture2d<float, metal::access::sample> tex2_ [[texture(2)]]
, metal::texture2d<float, metal::access::sample> tex3_ [[texture(3)]]
, metal::texture2d<float, metal::access::sample> tex4_ [[texture(4)]]
, metal::texture2d<float, metal::access::sample> tex5_ [[texture(5)]]
, metal::texture2d<float, metal::access::sample> tex6_ [[texture(6)]]
, metal::texture2d<float, metal::access::sample> tex7_ [[texture(7)]]
, metal::sampler samp [[sampler(0)]]
) {
    const FsIn in = { varyings.localHalf, varyings.params, varyings.color, varyings.clipRect, varyings.uvUnitAa, varyings.clipRangeGradA, varyings.grad, varyings.fragGradBz };
    bool local = {};
    bool local_1 = {};
    bool local_2 = {};
    uint i = 0u;
    metal::float4 img = {};
    metal::float3 ac = {};
    float alpha = {};
    metal::float2 fragPos_2 = in.fragGradBz.xy;
    metal::float4 gradA_2 = metal::float4(in.clipRangeGradA.zw, in.grad.xy);
    metal::float4 gradB_2 = metal::float4(in.grad.zw, in.fragGradBz.z, 0.0);
    float mode_1 = in.params.w;
    metal::float2 clipMin = in.clipRect.xy;
    metal::float2 clipMax = in.clipRect.zw;
    float _e22 = u.clipEnabled;
    if (_e22 > 0.5) {
        if (!((fragPos_2.x < clipMin.x))) {
            local = fragPos_2.x >= clipMax.x;
        } else {
            local = true;
        }
        bool _e35 = local;
        if (!(_e35)) {
            local_1 = fragPos_2.y < clipMin.y;
        } else {
            local_1 = true;
        }
        bool _e43 = local_1;
        if (!(_e43)) {
            local_2 = fragPos_2.y >= clipMax.y;
        } else {
            local_2 = true;
        }
        bool _e51 = local_2;
        if (_e51) {
            metal::discard_fragment();
        }
        uint base = naga_f2u32(in.clipRangeGradA.x + 0.5);
        uint count = naga_f2u32(in.clipRangeGradA.y + 0.5);
        uint2 loop_bound = uint2(4294967295u);
        bool loop_init = true;
        while(true) {
            if (metal::all(loop_bound == uint2(0u))) { break; }
            loop_bound -= uint2(loop_bound.y == 0u, 1u);
            if (!loop_init) {
                uint _e81 = i;
                i = _e81 + 1u;
            }
            loop_init = false;
            uint _e64 = i;
            if (_e64 < 24u) {
            } else {
                break;
            }
            {
                uint _e67 = i;
                if (_e67 >= count) {
                    break;
                }
                uint _e71 = i;
                metal::float4 pl = u.clipPlanes.inner[metal::min(unsigned(base + _e71), 23u)];
                if ((metal::dot(pl.xy, fragPos_2) + pl.z) < 0.0) {
                    metal::discard_fragment();
                }
            }
        }
    }
    if (mode_1 > 0.5) {
        if (mode_1 < 1.5) {
            metal::float4 _e92 = sampleUnit(in.uvUnitAa.z, in.uvUnitAa.xy, tex0_, tex1_, tex2_, tex3_, tex4_, tex5_, tex6_, tex7_, samp);
            metal::float3 m = _e92.xyz;
            float a_2 = (((m.x + m.y) + m.z) / 3.0) * in.color.w;
            return fs_mainOutput { metal::float4((in.color.xyz * m) * in.color.w, a_2) };
        }
        if (mode_1 < 2.5) {
            metal::float4 _e117 = sampleUnit(in.uvUnitAa.z, in.uvUnitAa.xy, tex0_, tex1_, tex2_, tex3_, tex4_, tex5_, tex6_, tex7_, samp);
            img = _e117 * in.color;
            float _e123 = u.hasMatrix;
            if (_e123 > 0.5) {
                float _e127 = img.w;
                float invA = 1.0 / metal::max(_e127, 0.0001);
                metal::float4 _e134 = img;
                float _e138 = img.w;
                float _e143 = img.w;
                metal::float4 straight = metal::float4((_e138 > 0.0001) ? (_e134.xyz * invA) : metal::float3(0.0), _e143);
                metal::float4 _e148 = u.colorMatrix.inner[0];
                float _e154 = u.colorMatrix.inner[4].x;
                metal::float4 _e162 = u.colorMatrix.inner[1];
                float _e168 = u.colorMatrix.inner[4].y;
                metal::float4 _e176 = u.colorMatrix.inner[2];
                float _e182 = u.colorMatrix.inner[4].z;
                metal::float4 _e190 = u.colorMatrix.inner[3];
                float _e196 = u.colorMatrix.inner[4].w;
                metal::float4 f = metal::float4(metal::clamp(metal::dot(_e148, straight) + _e154, 0.0, 1.0), metal::clamp(metal::dot(_e162, straight) + _e168, 0.0, 1.0), metal::clamp(metal::dot(_e176, straight) + _e182, 0.0, 1.0), metal::clamp(metal::dot(_e190, straight) + _e196, 0.0, 1.0));
                img = metal::float4(f.xyz * f.w, f.w);
            }
            metal::float4 _e207 = img;
            return fs_mainOutput { _e207 };
        }
        metal::float3 bary = metal::float3(in.localHalf.xy, in.localHalf.z);
        metal::float3 fw = metal::fwidth(bary);
        metal::float3 px = bary / metal::max(fw, metal::float3(0.000001));
        ac = metal::step(metal::float3(0.0), bary);
        if (in.uvUnitAa.w > 0.5) {
            ac = metal::clamp(px + metal::float3(0.5), metal::float3(0.0), metal::float3(1.0));
        }
        metal::float4 _e237 = baseColor(fragPos_2, gradA_2, gradB_2, in.uvUnitAa.z, mode_1, in.color, tex0_, tex1_, tex2_, tex3_, tex4_, tex5_, tex6_, tex7_, samp);
        float _e239 = ac.x;
        float _e241 = ac.y;
        float _e244 = ac.z;
        float ta = metal::min(metal::min(_e239, _e241), _e244) * _e237.w;
        return fs_mainOutput { metal::float4(_e237.xyz * ta, ta) };
    }
    metal::float2 local_6 = in.localHalf.xy;
    metal::float2 half_ = in.localHalf.zw;
    float radius = in.params.x;
    float style = in.params.y;
    float strokeW = in.params.z;
    metal::float2 q = metal::abs(local_6) - (half_ - metal::float2(radius));
    float d_2 = (metal::length(metal::max(q, metal::float2(0.0))) + metal::min(metal::max(q.x, q.y), 0.0)) - radius;
    float _e276 = metal::fwidth(d_2);
    float aa = (in.uvUnitAa.w > 0.5) ? metal::max(_e276, 0.00001) : 0.00001;
    if (style < 0.5) {
        alpha = metal::clamp(0.5 - (d_2 / aa), 0.0, 1.0);
    } else {
        if (style < 1.5) {
            float sw = metal::max(strokeW, 1.0);
            float outer = metal::clamp(0.5 - (d_2 / aa), 0.0, 1.0);
            float inner = metal::clamp(0.5 - ((d_2 + sw) / aa), 0.0, 1.0);
            alpha = outer - inner;
        } else {
            if (style < 2.5) {
                float sw_1 = metal::max(strokeW, 1.0);
                float outer_1 = metal::clamp(0.5 - (d_2 / aa), 0.0, 1.0);
                float inner_1 = metal::clamp(0.5 - ((d_2 + sw_1) / aa), 0.0, 1.0);
                alpha = metal::max(outer_1 - inner_1, inner_1);
            } else {
                alpha = metal::clamp(0.5 + (d_2 / aa), 0.0, 1.0);
            }
        }
    }
    metal::float4 _e340 = baseColor(fragPos_2, gradA_2, gradB_2, in.uvUnitAa.z, mode_1, in.color, tex0_, tex1_, tex2_, tex3_, tex4_, tex5_, tex6_, tex7_, samp);
    float _e342 = alpha;
    float a_3 = _e340.w * _e342;
    return fs_mainOutput { metal::float4(_e340.xyz * a_3, a_3) };
}
