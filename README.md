# meui-shaders

Canonical WGSL shaders for MeUI, compiled to every graphics backend by a
build-time Go tool.

```sh
go run ./cmd/shaderc -src shaders -out generated
```

Targets:

| Directory | Backend |
|---|---|
| `generated/glsl330` | OpenGL 3.3 core |
| `generated/gles300` | OpenGL ES 3.0 |
| `generated/spirv` | Vulkan |
| `generated/msl` | Metal (macOS/iOS) |
| `generated/hlsl` | Direct3D HLSL (DXBC/DXIL via DXC/SDL_shadercross) |
| `generated/dxil` | Direct3D 12 DXIL (naga; still treated as experimental) |

The compiler uses [`gogpu/naga`](https://github.com/gogpu/naga), a pure Go WGSL
compiler. It is a **build-time** dependency; applications embed the generated
artifacts.

## Pipelines

| Pipeline | Purpose |
|---|---|
| `tri` | barycentric antialiased triangle |
| `text` | glyph atlas and image quads |
| `blur` | separable 7-tap blur |
| `rect` | immediate rectangle/gradient |
| `sdf` | full SDF shape/image |
| `sdf8` | SDF with the renderer's eight 2D atlas samplers |
| `sdf_simple` | reduced SDF variant used by the SDL GPU backend |
| `shape` | simple rect/circle SDF batch |

The GL production path consumes `glsl330` for rect, triangle, text and `sdf8`.
The SDL3 GPU backend consumes SPIR-V/MSL/DXIL and the simplified SDF pipeline.
DXIL from naga remains experimental; production Windows D3D12 should prefer
DXC/SDL_shadercross-compiled HLSL, with Vulkan as a fallback.

## Generated artifacts

Generated files are committed so applications do not need a shader compiler at
build or run time. Runtime shader compilation is a development-only option.

See [rendering-platforms.md](https://github.com/sixnineone/meui/blob/main/docs/rendering-platforms.md)
for the backend/resource-layout rules.
