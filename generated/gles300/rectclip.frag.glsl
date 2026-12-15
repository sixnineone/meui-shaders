#version 300 es

precision highp float;
precision highp int;

struct Uniforms {
    vec4 color;
    vec4 color2_;
    uint blendMode;
    uint shapeType;
    uint gradientType;
    uint _pad;
    vec2 screenSize;
    float clipEnabled;
    float _pad2_;
    vec4 clipPlanes[24];
};
struct FsIn {
    vec2 local;
    vec2 fragPos;
    vec2 clipRange;
};
layout(std140) uniform Uniforms_block_0Fragment { Uniforms _group_3_binding_0_fs; };

smooth in vec2 _vs2fs_location0;
smooth in vec2 _vs2fs_location1;
smooth in vec2 _vs2fs_location2;
layout(location = 0) out vec4 _fs2p_location0;

void main() {
    FsIn in_ = FsIn(_vs2fs_location0, _vs2fs_location1, _vs2fs_location2);
    uint i = 0u;
    vec4 src = vec4(0.0);
    float t = 0.5;
    float edgeDist = 0.0;
    float _e3 = _group_3_binding_0_fs.clipEnabled;
    if ((_e3 > 0.5)) {
        uint base = uint((in_.clipRange.x + 0.5));
        uint count = uint((in_.clipRange.y + 0.5));
        bool loop_init = true;
        while(true) {
            if (!loop_init) {
                uint _e36 = i;
                i = (_e36 + 1u);
            }
            loop_init = false;
            uint _e18 = i;
            if ((_e18 < 24u)) {
            } else {
                break;
            }
            {
                uint _e21 = i;
                if ((_e21 >= count)) {
                    break;
                }
                uint _e25 = i;
                vec4 pl = _group_3_binding_0_fs.clipPlanes[min(uint((base + _e25)), 23u)];
                if (((dot(pl.xy, in_.fragPos) + pl.z) < 0.0)) {
                    discard;
                }
            }
        }
    }
    vec4 _e41 = _group_3_binding_0_fs.color;
    src = _e41;
    uint _e45 = _group_3_binding_0_fs.gradientType;
    if ((_e45 > 0u)) {
        uint _e52 = _group_3_binding_0_fs.gradientType;
        if ((_e52 == 1u)) {
            t = clamp((in_.local.x + 0.5), 0.0, 1.0);
        } else {
            uint _e64 = _group_3_binding_0_fs.gradientType;
            if ((_e64 == 2u)) {
                t = clamp((in_.local.y + 0.5), 0.0, 1.0);
            } else {
                uint _e76 = _group_3_binding_0_fs.gradientType;
                if ((_e76 == 3u)) {
                    t = clamp((length(in_.local) * 1.414), 0.0, 1.0);
                }
            }
        }
        vec4 _e88 = _group_3_binding_0_fs.color;
        vec4 _e91 = _group_3_binding_0_fs.color2_;
        float _e92 = t;
        src = mix(_e88, _e91, _e92);
    }
    edgeDist = (0.5 - max(abs(in_.local.x), abs(in_.local.y)));
    uint _e106 = _group_3_binding_0_fs.shapeType;
    if ((_e106 == 1u)) {
        edgeDist = (0.5 - length(in_.local));
    }
    float _e113 = edgeDist;
    float _e114 = fwidth(_e113);
    float d = (_e114 * 1.5);
    float _e118 = edgeDist;
    float coverage = smoothstep(-(d), d, _e118);
    vec4 _e120 = src;
    float _e123 = src.w;
    _fs2p_location0 = vec4(_e120.xyz, (_e123 * coverage));
    return;
}

