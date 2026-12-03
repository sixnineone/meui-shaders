struct Uniforms {
    float2 screenSize;
    float clipEnabled;
    float _pad;
    float4 clipPlanes[24];
};

struct VsIn {
    float2 pos : LOC0;
    float2 local : LOC1;
    float2 half_ : LOC2;
    float radius : LOC3;
    float style : LOC4;
    float strokeW : LOC5;
    float4 color : LOC6;
    float2 clipMin : LOC7;
    float2 clipMax : LOC8;
    float2 uv : LOC9;
    float mode : LOC10;
    float texUnit : LOC11;
    float aa : LOC12;
    float2 clipRange : LOC13;
    float4 gradA : LOC14;
    float4 gradB : LOC15;
};

struct VsOut {
    float4 position : SV_Position;
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color : LOC2;
    float4 clipRect : LOC3;
    float4 uvUnitAa : LOC4;
    float4 clipRangeGradA : LOC5;
    float4 grad : LOC6;
    float4 fragGradBz : LOC7;
};

cbuffer u : register(b0, space1) { Uniforms u; }

struct VertexOutput_vs_main {
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color : LOC2;
    float4 clipRect : LOC3;
    float4 uvUnitAa : LOC4;
    float4 clipRangeGradA : LOC5;
    float4 grad : LOC6;
    float4 fragGradBz : LOC7;
    float4 position : SV_Position;
};

VertexOutput_vs_main vs_main(VsIn in_)
{
    VsOut out_ = (VsOut)0;

    out_.localHalf = float4(in_.local, in_.half_);
    out_.params = float4(in_.radius, in_.style, in_.strokeW, in_.mode);
    out_.color = in_.color;
    out_.clipRect = float4(in_.clipMin, in_.clipMax);
    out_.uvUnitAa = float4(in_.uv, in_.texUnit, in_.aa);
    out_.clipRangeGradA = float4(in_.clipRange, in_.gradA.xy);
    out_.grad = float4(in_.gradA.zw, in_.gradB.xy);
    float _e40 = u.screenSize.y;
    out_.fragGradBz = float4(in_.pos.x, (_e40 - in_.pos.y), in_.gradB.z, 0.0);
    float2 _e51 = u.screenSize;
    float2 ndc = (in_.pos / _e51);
    out_.position = float4(((ndc.x * 2.0) - 1.0), (1.0 - (ndc.y * 2.0)), 0.0, 1.0);
    VsOut _e67 = out_;
    const VsOut vsout = _e67;
    const VertexOutput_vs_main vsout_1 = { vsout.localHalf, vsout.params, vsout.color, vsout.clipRect, vsout.uvUnitAa, vsout.clipRangeGradA, vsout.grad, vsout.fragGradBz, vsout.position };
    return vsout_1;
}
