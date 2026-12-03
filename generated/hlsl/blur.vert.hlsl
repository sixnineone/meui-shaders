struct VsOut {
    float4 position : SV_Position;
    float2 uv : LOC0;
};

struct VertexOutput_vs_main {
    float2 uv : LOC0;
    float4 position : SV_Position;
};

VertexOutput_vs_main vs_main(uint idx : SV_VertexID)
{
    VsOut out_ = (VsOut)0;

    float x = float(((idx << 1u) & 2u));
    float y = float((idx & 2u));
    out_.uv = float2(x, y);
    out_.position = float4(((x * 2.0) - 1.0), (1.0 - (y * 2.0)), 0.0, 1.0);
    VsOut _e24 = out_;
    const VsOut vsout = _e24;
    const VertexOutput_vs_main vsout_1 = { vsout.uv, vsout.position };
    return vsout_1;
}
