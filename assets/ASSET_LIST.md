# Belial — AAA-Ready Asset Pipeline

Drop real `.glb`/`.gltf` files into the folders below. All scenes and materials are pre-configured to consume them. Until you drop the real files, styled placeholders are used.

## 1. Player Character

**File:** `assets/models/player/heath.glb`
- **Type:** Rigged humanoid (Skeleton3D + MeshInstance3D children)
- **Rig:** Standard humanoid rig compatible with Mixamo / AAA mocap animations
- **Mesh:** Heath wearing a **black tracksuit** for high silhouette contrast
- **Scale:** 1.0 Godot unit ≈ 1 meter; Heath should stand ~1.8 m tall (Skeleton3D rest height)
- **Pivot:** Origin at feet, centered between ankles
- **Materials:** PBR material slots expected:
  - `tracksuit_black` — Albedo near #050505, slight specular, low roughness
  - `skin_face_hands` — PBR skin
  - `shoe_sole` — Rubber-like black
- **Bones expected:** `RightHand`, `LeftHand`, `Hips`, `Spine`, `Head`, `LeftFoot`, `RightFoot`, plus standard humanoid chain

## 2. Weapons

**File:** `assets/models/weapons/leonidas_spear.glb`
- **Type:** Rigged or static prop
- **Origin/Pivot:** At grip/handle (where RightHand bone attaches)
- **Scale:** Spear length ~2.2 m total, handle ~0.3 m grip section
- **Materials:** PBR — `spear_shaft_wood`, `spear_head_metal`, `ethereal_glow` (emissive)

**File:** `assets/models/weapons/leonidas_shield.glb`
- **Type:** Static prop
- **Origin/Pivot:** At grip boss/handle center (where LeftHand bone attaches)
- **Scale:** Diameter ~0.9 m, thickness ~0.05 m
- **Materials:** PBR — `shield_boss_metal`, `shield_wood`, `shield_rim`

## 3. Enemy

**File:** `assets/models/enemies/vr_construct.glb`
- **Type:** Rigged humanoid/automaton enemy
- **Rig:** Humanoid skeleton (enemy retargeting compatible)
- **Scale:** ~2.0 m tall, imposing silhouette
- **Pivot:** Origin at feet
- **Materials:** PBR — `construct_plate_metal`, `construct_glow_core` (emissive), `construct_cable`
- **Bones expected:** `RightHand`, `LeftHand`, `Hips`, `Spine`, `Head`

## 4. Environment (Modular)

**Folder:** `assets/models/environment/`
- `arena_floor_tile.glb` — 4×4 m modular floor slab, origin at center-bottom
- `arena_floor_corner.glb` — 4×4 m corner piece with raised edge
- `dreamcore_pillar.glb` — Tall monolith/pillar, origin at base center
- `dreamcore_arch.glb` — Ruined Roman/fantasy archway, origin at base center
- `dreamcore_ruin_chunk.glb` — Debris/ruin scatter pieces

**PBR Texture Sets** (`assets/textures/`):
- `dreamcore_floor_albedo.png`, `_normal.png`, `_roughness.png`, `_metallic.png`, `_emission.png`
- `dreamcore_stone_albedo.png`, `_normal.png`, `_roughness.png`, `_metallic.png`

## 5. VFX

**Folder:** `assets/vfx/`
- `slash_trail.png` — Soft additive ribbon texture for weapon trails
- `hit_spark.png` — Small additive spark for hit impacts
- `conjure_burst.png` — Ethereal burst for weapon summon/dismiss

## Import Settings (Godot 4.x)

| Asset Type | Import Preset | Notes |
|------------|--------------|-------|
| `.glb` / `.gltf` | `trimesh_colliders` for environment; `convex_collision` or none for player/enemy (use separate `CollisionShape3D`) | Enable "External Materials" so you can assign `StandardMaterial3D` in-scene |
| PBR textures | `Compressed` / `VRAM` compressed, sRGB for Albedo/Emission, Linear for Normal/Roughness/Metallic | 1024 or 2048 max |
| VFX textures | `Uncompressed`, sRGB, Filter | Use `VertexColor` or `Unshaded` shaders |

## How to Wire Real Assets

1. Drop `heath.glb` into `assets/models/player/` and re-import.
2. In `src/characters/player/player.tscn`, replace the `Visuals/PlaceholderMesh` `MeshInstance3D` with the imported `heath.glb` scene (instance it as `MeshInstance3D` under `Visuals`).
3. Drop `leonidas_spear.glb` / `leonidas_shield.glb` into `assets/models/weapons/` and instance them under `Visuals/RightHandSocket` / `Visuals/LeftHandSocket` `BoneAttachment3D` nodes.
4. Drop `vr_construct.glb` into `assets/models/enemies/` and instance it under `training_enemy.tscn` → `Visuals`.
5. Drop environment `.glb` files into `assets/models/environment/` and instance them in `vr_training_ground.tscn` to replace the `StandardMaterial3D`-colored placeholder meshes.
6. Assign PBR texture sets to `StandardMaterial3D` albedo/normal/roughness/metallic/emission slots.
7. Assign `slash_trail.png`, `hit_spark.png`, `conjure_burst.png` to the corresponding shader `texture` uniforms.
