// Package shaders exposes the generated shader artifacts to renderer modules.
// The canonical sources and compiler live in this module; applications embed
// the generated files and never depend on naga at runtime.
package shaders

import (
	"embed"
	"fmt"
	"io/fs"
	"path"
)

//go:embed generated
var generated embed.FS

// Targets are the generated backend directories.
var Targets = []string{"glsl330", "gles300", "spirv", "msl", "hlsl", "dxil"}

// Read returns one generated artifact, for example
// Read("spirv", "sdf.frag.spv").
func Read(target, name string) ([]byte, error) {
	if !validTarget(target) {
		return nil, fmt.Errorf("shaders: unknown target %q", target)
	}
	return generated.ReadFile(path.Join("generated", target, name))
}

// Open returns the generated tree for embedding or inspection.
func Open() fs.FS { return generated }

func validTarget(target string) bool {
	for _, t := range Targets {
		if t == target {
			return true
		}
	}
	return false
}
