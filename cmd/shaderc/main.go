// Command shaderc compiles the canonical WGSL shaders into every backend
// language MeUI needs. It is a build-time tool; applications embed the
// generated artifacts and never need naga at runtime.
package main

import (
	"crypto/sha256"
	"encoding/hex"
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"sort"
	"strings"

	"github.com/gogpu/naga"
	"github.com/gogpu/naga/backend"
	"github.com/gogpu/naga/dxil"
	"github.com/gogpu/naga/glsl"
	"github.com/gogpu/naga/hlsl"
	"github.com/gogpu/naga/ir"
	"github.com/gogpu/naga/msl"
	"github.com/gogpu/naga/spirv"
	"github.com/gogpu/naga/valid"
	"github.com/gogpu/naga/wgsl"
)

func main() {
	src := flag.String("src", "shaders", "directory containing .wgsl files")
	out := flag.String("out", "generated", "output directory")
	flag.Parse()
	if err := run(*src, *out); err != nil {
		fmt.Fprintln(os.Stderr, "shaderc:", err)
		os.Exit(1)
	}
}

type artifact struct {
	name    string
	stage   ir.ShaderStage
	targets []string
}

func run(src, out string) error {
	files, err := filepath.Glob(filepath.Join(src, "*.wgsl"))
	if err != nil {
		return err
	}
	if len(files) == 0 {
		return fmt.Errorf("no .wgsl files in %s", src)
	}
	sort.Strings(files)
	var manifest strings.Builder
	manifest.WriteString("module github.com/sixnineone/meui-shaders\n\n")
	for _, file := range files {
		data, err := os.ReadFile(file)
		if err != nil {
			return err
		}
		name := strings.TrimSuffix(filepath.Base(file), ".wgsl")
		stage, err := stageOf(name)
		if err != nil {
			return err
		}
		module, _, err := wgsl.Parse(string(data), wgsl.ParseOptions{})
		if err != nil {
			return fmt.Errorf("%s: %w", file, err)
		}
		if _, err := valid.Validate(module, valid.Options{}); err != nil {
			return fmt.Errorf("%s: %w", file, err)
		}
		entry, err := entryPoint(module, stage)
		if err != nil {
			return fmt.Errorf("%s: %w", file, err)
		}
		sel := &backend.EntryPointSelector{Stage: stage, Name: entry}
		sum := sha256.Sum256(data)
		fmt.Printf("%s (%s) sha256:%s\n", name, stage, hex.EncodeToString(sum[:8]))

		if err := writeSPIRV(out, module, name, stage); err != nil {
			return err
		}
		if err := writeGLSL(out, module, name, stage, entry, glsl.Version330, "glsl330"); err != nil {
			return err
		}
		if err := writeGLSL(out, module, name, stage, entry, glsl.VersionES300, "gles300"); err != nil {
			return err
		}
		if err := writeMSL(out, module, name, stage, entry); err != nil {
			return err
		}
		if err := writeHLSL(out, module, name, stage, entry); err != nil {
			return err
		}
		if err := writeDXIL(out, module, name, stage, entry); err != nil {
			return err
		}
		_ = sel
		manifest.WriteString(fmt.Sprintf("%s %s\n", name, stage))
	}
	if err := os.WriteFile(filepath.Join(out, "manifest.txt"), []byte(manifest.String()), 0o644); err != nil {
		return err
	}
	return nil
}

func stageOf(name string) (ir.ShaderStage, error) {
	switch {
	case strings.HasSuffix(name, ".vert"):
		return ir.StageVertex, nil
	case strings.HasSuffix(name, ".frag"):
		return ir.StageFragment, nil
	default:
		return 0, fmt.Errorf("%s: filename must end in .vert.wgsl or .frag.wgsl", name)
	}
}

func entryPoint(m *ir.Module, stage ir.ShaderStage) (string, error) {
	for _, ep := range m.EntryPoints {
		if ep.Stage == stage {
			return ep.Name, nil
		}
	}
	return "", fmt.Errorf("no %s entry point", stage)
}

func ensure(dir string) error { return os.MkdirAll(dir, 0o755) }

func writeSPIRV(out string, m *ir.Module, name string, stage ir.ShaderStage) error {
	dir := filepath.Join(out, "spirv")
	if err := ensure(dir); err != nil {
		return err
	}
	bin, _, err := spirv.Compile(m, spirv.Options{})
	if err != nil {
		return fmt.Errorf("%s spirv: %w", name, err)
	}
	return os.WriteFile(filepath.Join(dir, name+".spv"), bin, 0o644)
}

func writeGLSL(out string, m *ir.Module, name string, stage ir.ShaderStage, entry string, version glsl.Version, target string) error {
	dir := filepath.Join(out, target)
	if err := ensure(dir); err != nil {
		return err
	}
	code, _, err := glsl.Compile(m, glsl.Options{
		LangVersion: version,
		EntryPoint:  &backend.EntryPointSelector{Stage: stage, Name: entry},
		// WGSL already writes the top-left-origin NDC MeUI's GL viewport
		// expects; naga's default WebGPU-to-GL flip would invert it.
		SkipAdjustCoordinateSpace: true,
	})
	if err != nil {
		return fmt.Errorf("%s %s: %w", name, target, err)
	}
	ext := ".glsl"
	return os.WriteFile(filepath.Join(dir, name+ext), []byte(code), 0o644)
}

func writeMSL(out string, m *ir.Module, name string, stage ir.ShaderStage, entry string) error {
	dir := filepath.Join(out, "msl")
	if err := ensure(dir); err != nil {
		return err
	}
	code, _, err := msl.Compile(m, msl.DefaultOptions())
	if err != nil {
		return fmt.Errorf("%s msl: %w", name, err)
	}
	return os.WriteFile(filepath.Join(dir, name+".metal"), []byte(code), 0o644)
}

func writeHLSL(out string, m *ir.Module, name string, stage ir.ShaderStage, entry string) error {
	dir := filepath.Join(out, "hlsl")
	if err := ensure(dir); err != nil {
		return err
	}
	opt := hlsl.DefaultOptions()
	code, _, err := hlsl.Compile(m, opt)
	if err != nil {
		return fmt.Errorf("%s hlsl: %w", name, err)
	}
	return os.WriteFile(filepath.Join(dir, name+".hlsl"), []byte(code), 0o644)
}

func writeDXIL(out string, m *ir.Module, name string, stage ir.ShaderStage, entry string) error {
	dir := filepath.Join(out, "dxil")
	if err := ensure(dir); err != nil {
		return err
	}
	opt := dxil.Options{EntryPoint: &backend.EntryPointSelector{Stage: stage, Name: entry}}
	bin, _, err := dxil.Compile(m, opt)
	if err != nil {
		return fmt.Errorf("%s dxil: %w", name, err)
	}
	return os.WriteFile(filepath.Join(dir, name+".dxil"), bin, 0o644)
}

var _ = naga.Compile
