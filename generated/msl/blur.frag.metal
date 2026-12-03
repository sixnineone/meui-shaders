// language: metal2.1
#include <metal_stdlib>
#include <simd/simd.h>

using metal::uint;

struct Uniforms {
    metal::float2 dir;
    metal::float2 pixelSize;
};

struct fs_mainInput {
    metal::float2 uv [[user(loc0), center_perspective]];
};
struct fs_mainOutput {
    metal::float4 member [[color(0)]];
};
fragment fs_mainOutput fs_main(
  fs_mainInput varyings [[stage_in]]
, constant Uniforms& u [[buffer(0)]]
, metal::texture2d<float, metal::access::sample> tex [[texture(0)]]
, metal::sampler samp [[sampler(0)]]
) {
    const auto uv = varyings.uv;
    metal::float4 col = {};
    metal::float4 _e3 = tex.sample(samp, uv);
    col = _e3 * 0.271;
    metal::float2 _e9 = u.dir;
    metal::float2 _e12 = u.pixelSize;
    metal::float2 o1_ = _e9 * _e12;
    metal::float2 o2_ = o1_ * 2.0;
    metal::float2 o3_ = o1_ * 3.0;
    metal::float4 _e18 = col;
    metal::float4 _e22 = tex.sample(samp, uv + o1_);
    col = _e18 + (_e22 * 0.217);
    metal::float4 _e26 = col;
    metal::float4 _e30 = tex.sample(samp, uv - o1_);
    col = _e26 + (_e30 * 0.217);
    metal::float4 _e34 = col;
    metal::float4 _e38 = tex.sample(samp, uv + o2_);
    col = _e34 + (_e38 * 0.111);
    metal::float4 _e42 = col;
    metal::float4 _e46 = tex.sample(samp, uv - o2_);
    col = _e42 + (_e46 * 0.111);
    metal::float4 _e50 = col;
    metal::float4 _e54 = tex.sample(samp, uv + o3_);
    col = _e50 + (_e54 * 0.037);
    metal::float4 _e58 = col;
    metal::float4 _e62 = tex.sample(samp, uv - o3_);
    col = _e58 + (_e62 * 0.037);
    metal::float4 _e66 = col;
    return fs_mainOutput { _e66 };
}
