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
| `generated/dxil` | Direct3D 12 DXIL (naga, experimental) |

The compiler uses [`gogpu/naga`](https://github.com/gogpu/naga), a pure Go WGSL
compiler. It is a **build-time** dependency; applications embed the generated
artifacts.

Current pipelines:

- `tri` — barycentric antialiased triangle
- `text` — glyph atlas and image quads
- `blur` — separable 7-tap blur
- `rect` — immediate rectangle/gradient
- `shape` — simple rect/circle SDF batch

The SDF/shape pipeline is still in GLSL under `mobilegles`; it needs the
texture-binding redesign described in
[rendering-platforms.md](https://github.com/sixnineone/meui/blob/main/docs/rendering-platforms.md).
