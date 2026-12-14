struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float hasMatrix;
    float4 clipPlanes[24];
    float4 colorMatrix[5];
};

struct FsIn {
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color : LOC2;
    float4 clipRect : LOC3;
    float4 uvUnitAa : LOC4;
    float4 clipRangeGradA : LOC5;
    float4 grad : LOC6;
    float4 fragGradBz : LOC7;
};

cbuffer u : register(b0, space3) { Uniforms u; }
Texture2D<float4> tex0_ : register(t0, space2);
Texture2D<float4> tex1_ : register(t1, space2);
Texture2D<float4> tex2_ : register(t2, space2);
Texture2D<float4> tex3_ : register(t3, space2);
Texture2D<float4> tex4_ : register(t4, space2);
Texture2D<float4> tex5_ : register(t5, space2);
Texture2D<float4> tex6_ : register(t6, space2);
Texture2D<float4> tex7_ : register(t7, space2);
SamplerState nagaSamplerHeap[2048]: register(s0, space0);
SamplerComparisonState nagaComparisonSamplerHeap[2048]: register(s0, space1);
StructuredBuffer<uint> nagaGroup2SamplerIndexArray : register(t2, space255);
static const SamplerState samp = nagaSamplerHeap[nagaGroup2SamplerIndexArray[8]];

struct FragmentInput_fs_main {
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color_1 : LOC2;
    float4 clipRect : LOC3;
    float4 uvUnitAa : LOC4;
    float4 clipRangeGradA : LOC5;
    float4 grad : LOC6;
    float4 fragGradBz : LOC7;
};

uint naga_f2u32(float value) {
    return uint(clamp(value, 0.0, 4294967000.0));
}

float4 sampleUnit(float unit, float2 uv)
{
    uint u_1 = naga_f2u32((unit + 0.5));
    if ((u_1 == 0u)) {
        float4 _e10 = tex0_.SampleLevel(samp, uv, 0.0);
        return _e10;
    }
    if ((u_1 == 1u)) {
        float4 _e16 = tex1_.SampleLevel(samp, uv, 0.0);
        return _e16;
    }
    if ((u_1 == 2u)) {
        float4 _e22 = tex2_.SampleLevel(samp, uv, 0.0);
        return _e22;
    }
    if ((u_1 == 3u)) {
        float4 _e28 = tex3_.SampleLevel(samp, uv, 0.0);
        return _e28;
    }
    if ((u_1 == 4u)) {
        float4 _e34 = tex4_.SampleLevel(samp, uv, 0.0);
        return _e34;
    }
    if ((u_1 == 5u)) {
        float4 _e40 = tex5_.SampleLevel(samp, uv, 0.0);
        return _e40;
    }
    if ((u_1 == 6u)) {
        float4 _e46 = tex6_.SampleLevel(samp, uv, 0.0);
        return _e46;
    }
    float4 _e50 = tex7_.SampleLevel(samp, uv, 0.0);
    return _e50;
}

float gradientT(float2 fragPos, float4 gradA, float4 gradB)
{
    float kind = gradA.x;
    if ((kind < 1.5)) {
        float2 d = (gradB.xy - gradA.yz);
        float dd = dot(d, d);
        if ((dd < 1e-06)) {
            return 0.0;
        }
        return (dot((fragPos - gradA.yz), d) / dd);
    }
    if ((kind < 2.5)) {
        return (length((fragPos - gradA.yz)) / max(gradA.w, 1e-06));
    }
    float2 d_1 = (fragPos - gradA.yz);
    float a_1 = (atan2(d_1.y, d_1.x) - radians(gradA.w));
    float t = (a_1 / 6.2831855);
    return (t - floor(t));
}

float4 baseColor(float2 fragPos_1, float4 gradA_1, float4 gradB_1, float texUnit, float mode, float4 color)
{
    float3 rgb = (float3)0;
    float a = (float)0;
    bool local_3 = (bool)0;
    bool local_4 = (bool)0;
    bool local_5 = (bool)0;

    rgb = color.xyz;
    a = color.w;
    if ((gradA_1.x > 0.5)) {
        if (!((mode < 0.5))) {
            if ((mode > 2.5)) {
                local_5 = (mode < 3.5);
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
        const float _e32 = gradientT(fragPos_1, gradA_1, gradB_1);
        const float4 _e38 = sampleUnit(texUnit, float2(clamp(_e32, 0.0, 1.0), gradB_1.z));
        rgb = _e38.xyz;
        a = (_e38.w * color.w);
    }
    float3 _e43 = rgb;
    float _e44 = a;
    return float4(_e43, _e44);
}

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.localHalf, fragmentinput_fs_main.params, fragmentinput_fs_main.color_1, fragmentinput_fs_main.clipRect, fragmentinput_fs_main.uvUnitAa, fragmentinput_fs_main.clipRangeGradA, fragmentinput_fs_main.grad, fragmentinput_fs_main.fragGradBz };
    bool local = (bool)0;
    bool local_1 = (bool)0;
    bool local_2 = (bool)0;
    uint i = 0u;
    float4 img = (float4)0;
    float3 ac = (float3)0;
    float alpha = (float)0;

    float2 fragPos_2 = in_.fragGradBz.xy;
    float4 gradA_2 = float4(in_.clipRangeGradA.zw, in_.grad.xy);
    float4 gradB_2 = float4(in_.grad.zw, in_.fragGradBz.z, 0.0);
    float mode_1 = in_.params.w;
    float2 clipMin = in_.clipRect.xy;
    float2 clipMax = in_.clipRect.zw;
    float _e22 = u.clipEnabled;
    if ((_e22 > 0.5)) {
        if (!((fragPos_2.x < clipMin.x))) {
            local = (fragPos_2.x >= clipMax.x);
        } else {
            local = true;
        }
        bool _e35 = local;
        if (!(_e35)) {
            local_1 = (fragPos_2.y < clipMin.y);
        } else {
            local_1 = true;
        }
        bool _e43 = local_1;
        if (!(_e43)) {
            local_2 = (fragPos_2.y >= clipMax.y);
        } else {
            local_2 = true;
        }
        bool _e51 = local_2;
        if (_e51) {
            discard;
        }
        uint base = naga_f2u32((in_.clipRangeGradA.x + 0.5));
        uint count = naga_f2u32((in_.clipRangeGradA.y + 0.5));
        uint2 loop_bound = uint2(4294967295u, 4294967295u);
        bool loop_init = true;
        while(true) {
            if (all(loop_bound == uint2(0u, 0u))) { break; }
            loop_bound -= uint2(loop_bound.y == 0u, 1u);
            if (!loop_init) {
                uint _e81 = i;
                i = (_e81 + 1u);
            }
            loop_init = false;
            uint _e64 = i;
            if ((_e64 < 24u)) {
            } else {
                break;
            }
            {
                uint _e67 = i;
                if ((_e67 >= count)) {
                    break;
                }
                uint _e71 = i;
                float4 pl = u.clipPlanes[(base + _e71)];
                if (((dot(pl.xy, fragPos_2) + pl.z) < 0.0)) {
                    discard;
                }
            }
        }
    }
    if ((mode_1 > 0.5)) {
        if ((mode_1 < 1.5)) {
            const float4 _e92 = sampleUnit(in_.uvUnitAa.z, in_.uvUnitAa.xy);
            float3 m = _e92.xyz;
            float a_2 = ((((m.x + m.y) + m.z) / 3.0) * in_.color.w);
            return float4(((in_.color.xyz * m) * in_.color.w), a_2);
        }
        if ((mode_1 < 2.5)) {
            const float4 _e117 = sampleUnit(in_.uvUnitAa.z, in_.uvUnitAa.xy);
            img = (_e117 * in_.color);
            float _e123 = u.hasMatrix;
            if ((_e123 > 0.5)) {
                float _e127 = img.w;
                float invA = (1.0 / max(_e127, 0.0001));
                float4 _e134 = img;
                float _e138 = img.w;
                float _e143 = img.w;
                float4 straight = float4(((_e138 > 0.0001) ? (_e134.xyz * invA) : (0.0).xxx), _e143);
                float4 _e148 = u.colorMatrix[0];
                float _e154 = u.colorMatrix[4].x;
                float4 _e162 = u.colorMatrix[1];
                float _e168 = u.colorMatrix[4].y;
                float4 _e176 = u.colorMatrix[2];
                float _e182 = u.colorMatrix[4].z;
                float4 _e190 = u.colorMatrix[3];
                float _e196 = u.colorMatrix[4].w;
                float4 f = float4(clamp((dot(_e148, straight) + _e154), 0.0, 1.0), clamp((dot(_e162, straight) + _e168), 0.0, 1.0), clamp((dot(_e176, straight) + _e182), 0.0, 1.0), clamp((dot(_e190, straight) + _e196), 0.0, 1.0));
                img = float4((f.xyz * f.w), f.w);
            }
            float4 _e207 = img;
            return _e207;
        }
        float3 bary = float3(in_.localHalf.xy, in_.localHalf.z);
        float3 fw = fwidth(bary);
        float3 px = (bary / max(fw, (1e-06).xxx));
        ac = step((0.0).xxx, bary);
        if ((in_.uvUnitAa.w > 0.5)) {
            ac = clamp((px + (0.5).xxx), (0.0).xxx, (1.0).xxx);
        }
        const float4 _e237 = baseColor(fragPos_2, gradA_2, gradB_2, in_.uvUnitAa.z, mode_1, in_.color);
        float _e239 = ac.x;
        float _e241 = ac.y;
        float _e244 = ac.z;
        float ta = (min(min(_e239, _e241), _e244) * _e237.w);
        return float4((_e237.xyz * ta), ta);
    }
    float2 local_6 = in_.localHalf.xy;
    float2 half_ = in_.localHalf.zw;
    float radius = in_.params.x;
    float style = in_.params.y;
    float strokeW = in_.params.z;
    float2 q = (abs(local_6) - (half_ - (radius).xx));
    float d_2 = ((length(max(q, (0.0).xx)) + min(max(q.x, q.y), 0.0)) - radius);
    float _e276 = fwidth(d_2);
    float aa = ((in_.uvUnitAa.w > 0.5) ? max(_e276, 1e-05) : 1e-05);
    if ((style < 0.5)) {
        alpha = clamp((0.5 - (d_2 / aa)), 0.0, 1.0);
    } else {
        if ((style < 1.5)) {
            float sw = max(strokeW, 1.0);
            float outer = clamp((0.5 - (d_2 / aa)), 0.0, 1.0);
            float inner = clamp((0.5 - ((d_2 + sw) / aa)), 0.0, 1.0);
            alpha = (outer - inner);
        } else {
            if ((style < 2.5)) {
                float sw_1 = max(strokeW, 1.0);
                float outer_1 = clamp((0.5 - (d_2 / aa)), 0.0, 1.0);
                float inner_1 = clamp((0.5 - ((d_2 + sw_1) / aa)), 0.0, 1.0);
                alpha = max((outer_1 - inner_1), inner_1);
            } else {
                alpha = clamp((0.5 + (d_2 / aa)), 0.0, 1.0);
            }
        }
    }
    const float4 _e340 = baseColor(fragPos_2, gradA_2, gradB_2, in_.uvUnitAa.z, mode_1, in_.color);
    float _e342 = alpha;
    float a_3 = (_e340.w * _e342);
    return float4((_e340.xyz * a_3), a_3);
}
