struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
};

struct VsIn {
    float2 center : LOC0;
    float2 local : LOC1;
    float2 half_ : LOC2;
    float angle : LOC3;
    float4 color : LOC4;
    float shapeType : LOC5;
    float2 clipMin : LOC6;
    float2 clipMax : LOC7;
};

struct VsOut {
    float4 position : SV_Position;
    float2 local : LOC0;
    float4 color : LOC1;
    float shapeType : LOC2;
    float2 clipMin : LOC3;
    float2 clipMax : LOC4;
    float2 fragPos : LOC5;
};

cbuffer u : register(b0, space1) { Uniforms u; }

struct VertexOutput_vs_main {
    float2 local : LOC0;
    float4 color : LOC1;
    float shapeType : LOC2;
    float2 clipMin : LOC3;
    float2 clipMax : LOC4;
    float2 fragPos : LOC5;
    float4 position : SV_Position;
};

VertexOutput_vs_main vs_main(VsIn in_)
{
    VsOut out_ = (VsOut)0;

    out_.local = in_.local;
    out_.color = in_.color;
    out_.shapeType = in_.shapeType;
    out_.clipMin = in_.clipMin;
    out_.clipMax = in_.clipMax;
    float c = cos(in_.angle);
    float s = sin(in_.angle);
    float2 off = ((in_.local * 2.0) * in_.half_);
    float2 world = (in_.center + float2(((c * off.x) - (s * off.y)), ((s * off.x) + (c * off.y))));
    float _e39 = u.screenSize.y;
    out_.fragPos = float2(world.x, (_e39 - world.y));
    float2 _e45 = u.screenSize;
    float2 ndc = (world / _e45);
    out_.position = float4(((ndc.x * 2.0) - 1.0), (1.0 - (ndc.y * 2.0)), 0.0, 1.0);
    VsOut _e61 = out_;
    const VsOut vsout = _e61;
    const VertexOutput_vs_main vsout_1 = { vsout.local, vsout.color, vsout.shapeType, vsout.clipMin, vsout.clipMax, vsout.fragPos, vsout.position };
    return vsout_1;
}
