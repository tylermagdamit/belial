# Belial — Godot Asset Store Asset Guide

Download these assets from the [Godot Asset Store](https://godotengine.org/asset-library/asset) and place them under `res://assets/` as indicated. The `narrative/` folder stays empty per the project rules.

## Recommended Assets (low-poly stylized / dreamcore)

### 1. Player Character — Black Tracksuit
Search: `"low poly character"` / `"stylized human"` / `"tracksuit"`

| Asset | Folder | Notes |
|-------|--------|-------|
| Low-poly humanoid base mesh | `assets/models/player/` | Replace/override material with black tracksuit texture |
| Player material (black fabric) | `assets/materials/` | High-contrast black against dreamy environment |

**Placement:** Import the character as a GLTF/GLB into `assets/models/player/`. Instance it under the `Player` node in `src/characters/player/player.tscn` as a `MeshInstance3D` child.

### 2. Environment — Dreamcore Zone
Search: `"low poly environment"` / `"dreamcore"` / `"fantasy zone"` / `"stylized props"`

| Asset | Folder | Notes |
|-------|--------|-------|
| Stylized trees / flora | `assets/models/environment/` | Pastel/hazy colors for dreamcore look |
| Rocks / terrain chunks | `assets/models/environment/` | Low-poly, soft edges |
| Ground plane / floor tiles | `assets/models/environment/` | Light-colored for contrast |

**Placement:** Instance into `world/dreamcore_demo/dreamcore_demo.tscn` as `StaticBody3D` + `CollisionShape3D` children of `Ground` or separate environment nodes.

### 3. Shaders — Glow / Bloom / Fog
Search: `"bloom"` / `"glow"` / `"soft fog"` / `"dreamy shader"`

| Asset | Folder | Notes |
|-------|--------|-------|
| Bloom/post-process shader | `assets/shaders/` | Godot 4.x `ViewportContainer` + `ColorRect` or built-in Bloom |
| Soft fog / volumetric shader | `assets/shaders/` | Apply to `Environment.fog` or custom `ShaderMaterial` |
| Emissive / glow material | `assets/materials/` | For magic/attack visual effects |

**Placement:** Enable Bloom in `Project Settings > Rendering > Quality > Bloom`. Assign custom shaders to environment meshes via `ShaderMaterial`.

### 4. Materials — Pastel / Stylized
Search: `"stylized material"` / `"pastel material"` / `"toon material"`

| Asset | Folder | Notes |
|-------|--------|-------|
| Pastel environment materials | `assets/materials/` | Soft pinks, purples, blues |
| Player tracksuit material | `assets/materials/` | Solid black, slight specular |

### 5. Audio — SFX & Ambience
Search: `"fantasy sfx"` / `"combat sfx"` / `"ambient wind"` / `"dreamy ambience"`

| Asset | Folder | Notes |
|-------|--------|-------|
| Sword swing / hit SFX | `assets/audio/sfx/` | Short, punchy, for LMB/RMB |
| Dash / whoosh SFX | `assets/audio/sfx/` | Fast transient |
| Ambient wind / nature | `assets/audio/ambience/` | Looping, soft, dreamcore |

**Placement:** Add `AudioStreamPlayer3D` nodes under environment objects or an `AudioStreamPlayer` (ambience) under the main scene root.

## Import Notes
- All 3D models: GLTF/GLB preferred (Godot 4.x native)
- Textures: PNG, compressed with VRAM in mind (target 60+ FPS)
- Audio: WAV or OGG Vorbis

## What NOT to do
- Do not place any story/dialogue files in `res://narrative/` — it stays empty per the project narrative rule.
- Do not modify combat scripts to reference dialogue/narrative assets.
