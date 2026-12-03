struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
};

struct FsIn {
    float2 uv : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
    float4 position : SV_Position;
};

cbuffer u : register(b0, space3) { Uniforms u; }
Texture2D<float4> tex : register(t0, space2);
SamplerState nagaSamplerHeap[2048]: register(s0, space0);
SamplerComparisonState nagaComparisonSamplerHeap[2048]: register(s0, space1);
StructuredBuffer<uint> nagaGroup2SamplerIndexArray : register(t2, space255);
static const SamplerState samp = nagaSamplerHeap[nagaGroup2SamplerIndexArray[1]];

struct FragmentInput_fs_main {
    float2 uv : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
    float4 position : SV_Position;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.uv, fragmentinput_fs_main.color, fragmentinput_fs_main.clipMin, fragmentinput_fs_main.clipMax, fragmentinput_fs_main.fragPos, float4(fragmentinput_fs_main.position.xyz, 1.0 / fragmentinput_fs_main.position.w) };
    bool local = (bool)0;
    bool local_1 = (bool)0;
    bool local_2 = (bool)0;
    bool local_3 = (bool)0;

    float _e3 = u.clipEnabled;
    if ((_e3 > 0.5)) {
        if (!((in_.fragPos.x < in_.clipMin.x))) {
            local_1 = (in_.fragPos.x >= in_.clipMax.x);
        } else {
            local_1 = true;
        }
        bool _e22 = local_1;
        if (!(_e22)) {
            local_2 = (in_.fragPos.y < in_.clipMin.y);
        } else {
            local_2 = true;
        }
        bool _e32 = local_2;
        if (!(_e32)) {
            local_3 = (in_.fragPos.y >= in_.clipMax.y);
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
        discard;
    }
    float4 t = tex.Sample(samp, in_.uv);
    float3 m = t.xyz;
    float a = ((((m.x + m.y) + m.z) / 3.0) * in_.color.w);
    return float4(((in_.color.xyz * m) * in_.color.w), a);
}
