struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
};

struct FsIn {
    float2 local : LOC0;
    float4 color : LOC1;
    float shapeType : LOC2;
    float2 clipMin : LOC3;
    float2 clipMax : LOC4;
    float2 fragPos : LOC5;
};

cbuffer u : register(b0, space3) { Uniforms u; }

struct FragmentInput_fs_main {
    float2 local_4 : LOC0;
    float4 color : LOC1;
    float shapeType : LOC2;
    float2 clipMin : LOC3;
    float2 clipMax : LOC4;
    float2 fragPos : LOC5;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.local_4, fragmentinput_fs_main.color, fragmentinput_fs_main.shapeType, fragmentinput_fs_main.clipMin, fragmentinput_fs_main.clipMax, fragmentinput_fs_main.fragPos };
    bool local = (bool)0;
    bool local_1 = (bool)0;
    bool local_2 = (bool)0;
    bool local_3 = (bool)0;
    float edgeDist = (float)0;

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
    edgeDist = (0.5 - max(abs(in_.local.x), abs(in_.local.y)));
    if ((in_.shapeType > 0.5)) {
        edgeDist = (0.5 - length(in_.local));
    }
    float _e62 = edgeDist;
    float _e63 = fwidth(_e62);
    float d = (_e63 * 1.5);
    float _e67 = edgeDist;
    float coverage = smoothstep(-(d), d, _e67);
    return float4(in_.color.xyz, (in_.color.w * coverage));
}
