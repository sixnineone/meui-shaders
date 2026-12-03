struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
};

struct FsIn {
    float3 bary : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
};

cbuffer u : register(b0, space3) { Uniforms u; }

struct FragmentInput_fs_main {
    float3 bary : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.bary, fragmentinput_fs_main.color, fragmentinput_fs_main.clipMin, fragmentinput_fs_main.clipMax, fragmentinput_fs_main.fragPos };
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
    float3 fw = fwidth(in_.bary);
    float3 px = (in_.bary / max(fw, (1e-06).xxx));
    float3 a = clamp((px + (0.5).xxx), (0.0).xxx, (1.0).xxx);
    float alpha = min(min(a.x, a.y), a.z);
    return float4(in_.color.xyz, (in_.color.w * alpha));
}
