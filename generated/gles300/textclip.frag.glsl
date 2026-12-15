#version 300 es

precision highp float;
precision highp int;

struct Uniforms {
    vec2 screenSize;
    float clipEnabled;
    float hasMatrix;
    vec4 colorMatrix[5];
    vec4 clipPlanes[24];
};
struct FsIn {
    vec2 uv;
    vec4 color;
    vec2 clipMin;
    vec2 clipMax;
    vec2 fragPos;
    vec2 clipRange;
};
layout(std140) uniform Uniforms_block_0Fragment { Uniforms _group_3_binding_0_fs; };

uniform highp sampler2D _group_2_binding_0_fs;

smooth in vec2 _vs2fs_location0;
smooth in vec4 _vs2fs_location1;
smooth in vec2 _vs2fs_location2;
smooth in vec2 _vs2fs_location3;
smooth in vec2 _vs2fs_location4;
smooth in vec2 _vs2fs_location5;
layout(location = 0) out vec4 _fs2p_location0;

vec4 applyColorMatrix(vec4 c) {
    vec4 _e4 = _group_3_binding_0_fs.colorMatrix[0];
    float _e10 = _group_3_binding_0_fs.colorMatrix[4].x;
    float r = (dot(_e4, c) + _e10);
    vec4 _e15 = _group_3_binding_0_fs.colorMatrix[1];
    float _e21 = _group_3_binding_0_fs.colorMatrix[4].y;
    float g = (dot(_e15, c) + _e21);
    vec4 _e26 = _group_3_binding_0_fs.colorMatrix[2];
    float _e32 = _group_3_binding_0_fs.colorMatrix[4].z;
    float b = (dot(_e26, c) + _e32);
    vec4 _e37 = _group_3_binding_0_fs.colorMatrix[3];
    float _e43 = _group_3_binding_0_fs.colorMatrix[4].w;
    float a = (dot(_e37, c) + _e43);
    return vec4(clamp(r, 0.0, 1.0), clamp(g, 0.0, 1.0), clamp(b, 0.0, 1.0), clamp(a, 0.0, 1.0));
}

void main() {
    FsIn in_ = FsIn(_vs2fs_location0, _vs2fs_location1, _vs2fs_location2, _vs2fs_location3, _vs2fs_location4, _vs2fs_location5);
    bool local = false;
    bool local_1 = false;
    bool local_2 = false;
    uint i = 0u;
    float _e3 = _group_3_binding_0_fs.clipEnabled;
    if ((_e3 > 0.5)) {
        if (!((in_.fragPos.x < in_.clipMin.x))) {
            local = (in_.fragPos.x >= in_.clipMax.x);
        } else {
            local = true;
        }
        bool _e20 = local;
        if (!(_e20)) {
            local_1 = (in_.fragPos.y < in_.clipMin.y);
        } else {
            local_1 = true;
        }
        bool _e30 = local_1;
        if (!(_e30)) {
            local_2 = (in_.fragPos.y >= in_.clipMax.y);
        } else {
            local_2 = true;
        }
        bool _e40 = local_2;
        if (_e40) {
            discard;
        }
        uint base = uint((in_.clipRange.x + 0.5));
        uint count = uint((in_.clipRange.y + 0.5));
        bool loop_init = true;
        while(true) {
            if (!loop_init) {
                uint _e71 = i;
                i = (_e71 + 1u);
            }
            loop_init = false;
            uint _e53 = i;
            if ((_e53 < 24u)) {
            } else {
                break;
            }
            {
                uint _e56 = i;
                if ((_e56 >= count)) {
                    break;
                }
                uint _e60 = i;
                vec4 pl = _group_3_binding_0_fs.clipPlanes[min(uint((base + _e60)), 23u)];
                if (((dot(pl.xy, in_.fragPos) + pl.z) < 0.0)) {
                    discard;
                }
            }
        }
    }
    vec4 t = texture(_group_2_binding_0_fs, vec2(in_.uv));
    float _e80 = _group_3_binding_0_fs.hasMatrix;
    if ((_e80 > 0.5)) {
        float invA = (1.0 / max(t.w, 0.0001));
        vec3 straightRGB = ((t.w > 0.0001) ? (t.xyz * invA) : vec3(0.0));
        vec4 straight = vec4(straightRGB, t.w);
        vec4 _e98 = applyColorMatrix(straight);
        vec4 filtered = (_e98 * vec4(t.w, t.w, t.w, 1.0));
        _fs2p_location0 = (filtered * in_.color);
        return;
    }
    vec3 m = t.xyz;
    float a_1 = ((((m.x + m.y) + m.z) / 3.0) * in_.color.w);
    _fs2p_location0 = vec4(((in_.color.xyz * m) * in_.color.w), a_1);
    return;
}

