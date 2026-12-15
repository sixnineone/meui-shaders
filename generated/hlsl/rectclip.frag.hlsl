struct Uniforms {
    float4 color;
    float4 color2_;
    uint blendMode;
    uint shapeType;
    uint gradientType;
    uint _pad;
    float2 screenSize;
    float clipEnabled;
    float _pad2_;
    float4 clipPlanes[24];
};

struct FsIn {
    float2 local : LOC0;
    float2 fragPos : LOC1;
    float2 clipRange : LOC2;
};

cbuffer u : register(b0, space3) { Uniforms u; }

struct FragmentInput_fs_main {
    float2 local : LOC0;
    float2 fragPos : LOC1;
    float2 clipRange : LOC2;
};

uint naga_f2u32(float value) {
    return uint(clamp(value, 0.0, 4294967000.0));
}

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.local, fragmentinput_fs_main.fragPos, fragmentinput_fs_main.clipRange };
    uint i = 0u;
    float4 src = (float4)0;
    float t = 0.5;
    float edgeDist = (float)0;

    float _e3 = u.clipEnabled;
    if ((_e3 > 0.5)) {
        uint base = naga_f2u32((in_.clipRange.x + 0.5));
        uint count = naga_f2u32((in_.clipRange.y + 0.5));
        uint2 loop_bound = uint2(4294967295u, 4294967295u);
        bool loop_init = true;
        while(true) {
            if (all(loop_bound == uint2(0u, 0u))) { break; }
            loop_bound -= uint2(loop_bound.y == 0u, 1u);
            if (!loop_init) {
                uint _e36 = i;
                i = (_e36 + 1u);
            }
            loop_init = false;
            uint _e18 = i;
            if ((_e18 < 24u)) {
            } else {
                break;
            }
            {
                uint _e21 = i;
                if ((_e21 >= count)) {
                    break;
                }
                uint _e25 = i;
                float4 pl = u.clipPlanes[(base + _e25)];
                if (((dot(pl.xy, in_.fragPos) + pl.z) < 0.0)) {
                    discard;
                }
            }
        }
    }
    float4 _e41 = u.color;
    src = _e41;
    uint _e45 = u.gradientType;
    if ((_e45 > 0u)) {
        uint _e52 = u.gradientType;
        if ((_e52 == 1u)) {
            t = clamp((in_.local.x + 0.5), 0.0, 1.0);
        } else {
            uint _e64 = u.gradientType;
            if ((_e64 == 2u)) {
                t = clamp((in_.local.y + 0.5), 0.0, 1.0);
            } else {
                uint _e76 = u.gradientType;
                if ((_e76 == 3u)) {
                    t = clamp((length(in_.local) * 1.414), 0.0, 1.0);
                }
            }
        }
        float4 _e88 = u.color;
        float4 _e91 = u.color2_;
        float _e92 = t;
        src = lerp(_e88, _e91, _e92);
    }
    edgeDist = (0.5 - max(abs(in_.local.x), abs(in_.local.y)));
    uint _e106 = u.shapeType;
    if ((_e106 == 1u)) {
        edgeDist = (0.5 - length(in_.local));
    }
    float _e113 = edgeDist;
    float _e114 = fwidth(_e113);
    float d = (_e114 * 1.5);
    float _e118 = edgeDist;
    float coverage = smoothstep(-(d), d, _e118);
    float4 _e120 = src;
    float _e123 = src.w;
    return float4(_e120.xyz, (_e123 * coverage));
}
