struct Uniforms {
    float2 pos;
    float2 size;
    float2 screenSize;
    float angle;
    float _pad;
};

struct VsIn {
    float2 pos : LOC0;
    float2 clipRange : LOC1;
};

struct VsOut {
    float4 position : SV_Position;
    float2 local : LOC0;
    float2 fragPos : LOC1;
    float2 clipRange : LOC2;
};

cbuffer u : register(b0, space1) { Uniforms u; }

struct VertexOutput_vs_main {
    float2 local : LOC0;
    float2 fragPos : LOC1;
    float2 clipRange : LOC2;
    float4 position : SV_Position;
};

VertexOutput_vs_main vs_main(VsIn in_)
{
    VsOut out_ = (VsOut)0;

    float2 _e5 = u.size;
    float2 p = (in_.pos * _e5);
    float _e9 = u.angle;
    float c = cos(_e9);
    float _e13 = u.angle;
    float s = sin(_e13);
    float2 rotated = float2(((p.x * c) - (p.y * s)), ((p.x * s) + (p.y * c)));
    out_.local = in_.pos;
    float2 _e30 = u.pos;
    float2 finalPos = (_e30 + rotated);
    float _e37 = u.screenSize.y;
    out_.fragPos = float2(finalPos.x, (_e37 - finalPos.y));
    out_.clipRange = in_.clipRange;
    float2 _e45 = u.screenSize;
    float2 ndc = (finalPos / _e45);
    out_.position = float4(((ndc.x * 2.0) - 1.0), (1.0 - (ndc.y * 2.0)), 0.0, 1.0);
    VsOut _e61 = out_;
    const VsOut vsout = _e61;
    const VertexOutput_vs_main vsout_1 = { vsout.local, vsout.fragPos, vsout.clipRange, vsout.position };
    return vsout_1;
}
