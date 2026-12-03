struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
};

struct VsIn {
    float2 pos : LOC0;
    float2 uv : LOC1;
    float4 color : LOC2;
    float2 clipMin : LOC3;
    float2 clipMax : LOC4;
};

struct VsOut {
    float4 position : SV_Position;
    float2 uv : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
};

cbuffer u : register(b0, space1) { Uniforms u; }

struct VertexOutput_vs_main {
    float2 uv : LOC0;
    float4 color : LOC1;
    float2 clipMin : LOC2;
    float2 clipMax : LOC3;
    float2 fragPos : LOC4;
    float4 position : SV_Position;
};

VertexOutput_vs_main vs_main(VsIn in_)
{
    VsOut out_ = (VsOut)0;

    out_.uv = in_.uv;
    out_.color = in_.color;
    out_.clipMin = in_.clipMin;
    out_.clipMax = in_.clipMax;
    float _e16 = u.screenSize.y;
    out_.fragPos = float2(in_.pos.x, (_e16 - in_.pos.y));
    float2 _e24 = u.screenSize;
    float2 ndc = (in_.pos / _e24);
    out_.position = float4(((ndc.x * 2.0) - 1.0), (1.0 - (ndc.y * 2.0)), 0.0, 1.0);
    VsOut _e40 = out_;
    const VsOut vsout = _e40;
    const VertexOutput_vs_main vsout_1 = { vsout.uv, vsout.color, vsout.clipMin, vsout.clipMax, vsout.fragPos, vsout.position };
    return vsout_1;
}
