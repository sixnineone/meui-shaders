struct Uniforms {
    float4 color;
    float4 color2_;
    uint blendMode;
    uint shapeType;
    uint gradientType;
    uint _pad;
};

cbuffer u : register(b0, space3) { Uniforms u; }

struct FragmentInput_fs_main {
    float2 local_1 : LOC0;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    float2 local = fragmentinput_fs_main.local_1;
    float4 src = (float4)0;
    float t = 0.5;
    float edgeDist = (float)0;

    float4 _e3 = u.color;
    src = _e3;
    uint _e7 = u.gradientType;
    if ((_e7 > 0u)) {
        uint _e14 = u.gradientType;
        if ((_e14 == 1u)) {
            t = clamp((local.x + 0.5), 0.0, 1.0);
        } else {
            uint _e25 = u.gradientType;
            if ((_e25 == 2u)) {
                t = clamp((local.y + 0.5), 0.0, 1.0);
            } else {
                uint _e36 = u.gradientType;
                if ((_e36 == 3u)) {
                    t = clamp((length(local) * 1.414), 0.0, 1.0);
                }
            }
        }
        float4 _e47 = u.color;
        float4 _e50 = u.color2_;
        float _e51 = t;
        src = lerp(_e47, _e50, _e51);
    }
    edgeDist = (0.5 - max(abs(local.x), abs(local.y)));
    uint _e63 = u.shapeType;
    if ((_e63 == 1u)) {
        edgeDist = (0.5 - length(local));
    }
    float _e69 = edgeDist;
    float _e70 = fwidth(_e69);
    float d = (_e70 * 1.5);
    float _e74 = edgeDist;
    float coverage = smoothstep(-(d), d, _e74);
    float4 _e76 = src;
    float _e79 = src.w;
    return float4(_e76.xyz, (_e79 * coverage));
}
