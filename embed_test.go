package shaders

import "testing"

func TestEverySourceHasEveryTarget(t *testing.T) {
	sources := []string{
		"tri.vert", "tri.frag",
		"text.vert", "text.frag",
		"blur.vert", "blur.frag",
		"rect.vert", "rect.frag",
		"sdf.vert", "sdf.frag",
		"shape.vert", "shape.frag",
	}
	for _, src := range sources {
		for _, target := range Targets {
			name := src
			switch target {
			case "spirv":
				name += ".spv"
			case "msl":
				name += ".metal"
			case "hlsl":
				name += ".hlsl"
			case "dxil":
				name += ".dxil"
			default:
				name += ".glsl"
			}
			if b, err := Read(target, name); err != nil || len(b) == 0 {
				t.Errorf("%s/%s: %v (bytes=%d)", target, name, err, len(b))
			}
		}
	}
}
