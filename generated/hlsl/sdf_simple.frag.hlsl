struct FsIn {
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color : LOC2;
};

struct FragmentInput_fs_main {
    float4 localHalf : LOC0;
    float4 params : LOC1;
    float4 color : LOC2;
};

float4 fs_main(FragmentInput_fs_main fragmentinput_fs_main) : SV_Target0
{
    FsIn in_ = { fragmentinput_fs_main.localHalf, fragmentinput_fs_main.params, fragmentinput_fs_main.color };
    float alpha = (float)0;

    float2 local = in_.localHalf.xy;
    float2 half_ = in_.localHalf.zw;
    float radius = in_.params.x;
    float style = in_.params.y;
    float strokeW = in_.params.z;
    float2 q = (abs(local) - (half_ - (radius).xx));
    float d = ((length(max(q, (0.0).xx)) + min(max(q.x, q.y), 0.0)) - radius);
    float _e26 = fwidth(d);
    float aa = max(_e26, 1e-05);
    if ((style < 0.5)) {
        alpha = clamp((0.5 - (d / aa)), 0.0, 1.0);
    } else {
        if ((style < 2.5)) {
            float sw = max(strokeW, 1.0);
            float outer = clamp((0.5 - (d / aa)), 0.0, 1.0);
            float inner = clamp((0.5 - ((d + sw) / aa)), 0.0, 1.0);
            alpha = (outer - inner);
        } else {
            alpha = clamp((0.5 + (d / aa)), 0.0, 1.0);
        }
    }
    float _e64 = alpha;
    float _e68 = alpha;
    return float4((in_.color.xyz * _e64), (in_.color.w * _e68));
}
