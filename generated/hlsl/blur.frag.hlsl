struct Uniforms {
    float2 dir;
    float2 pixelSize;
};

cbuffer u : register(b0, space3) { Uniforms u; }
Texture2D<float4> tex : register(t0, space2);
SamplerState nagaSamplerHeap[2048]: register(s0, space0);
SamplerComparisonState nagaComparisonSamplerHeap[2048]: register(s0, space1);
StructuredBuffer<uint> nagaGroup2SamplerIndexArray : register(t2, space255);
static const SamplerState samp = nagaSamplerHeap[nagaGroup2SamplerIndexArray[1]];

struct FragmentInput_fs_main {
    float2 uv_1 : LOC0;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    float2 uv = fragmentinput_fs_main.uv_1;
    float4 col = (float4)0;

    float4 _e3 = tex.Sample(samp, uv);
    col = (_e3 * 0.271);
    float2 _e9 = u.dir;
    float2 _e12 = u.pixelSize;
    float2 o1_ = (_e9 * _e12);
    float2 o2_ = (o1_ * 2.0);
    float2 o3_ = (o1_ * 3.0);
    float4 _e18 = col;
    float4 _e22 = tex.Sample(samp, (uv + o1_));
    col = (_e18 + (_e22 * 0.217));
    float4 _e26 = col;
    float4 _e30 = tex.Sample(samp, (uv - o1_));
    col = (_e26 + (_e30 * 0.217));
    float4 _e34 = col;
    float4 _e38 = tex.Sample(samp, (uv + o2_));
    col = (_e34 + (_e38 * 0.111));
    float4 _e42 = col;
    float4 _e46 = tex.Sample(samp, (uv - o2_));
    col = (_e42 + (_e46 * 0.111));
    float4 _e50 = col;
    float4 _e54 = tex.Sample(samp, (uv + o3_));
    col = (_e50 + (_e54 * 0.037));
    float4 _e58 = col;
    float4 _e62 = tex.Sample(samp, (uv - o3_));
    col = (_e58 + (_e62 * 0.037));
    float4 _e66 = col;
    return _e66;
}
