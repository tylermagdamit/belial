# Belial — Godot 4.x 3D Action Demo

## Engine
- Godot 4.x
- **Strongly typed GDScript everywhere** — every script uses `class_name`, explicit types, and `@export`/`` ` `` typing. No untyped vars or `Variant` returns where a concrete type is possible.

## Core Pillars
1. **Fluidity over fidelity** — 60+ FPS target. Input buffering: 0.15s–0.2s. Coyote time: 0.12s. Attack cancel windows on every combo hit.
2. **Lightweight architecture** — shallow node trees, composition over inheritance, minimal singleton usage. Reusable `StateMachine` + small `HitData`/`Hitbox`/`Hurtbox` primitives.
3. **Narrative-driven (decoupled from code)** — story lives in `res://narrative/`. Combat and movement scripts never reference dialogue files.

## Demo Scope
- Single fantasy dreamcore zone: soft fog, glow/bloom, dreamy lighting, low-poly stylized assets.
- Protagonist wears a **black tracksuit** for high silhouette contrast against the dreamy environment.

## Controls
- Camera-relative WASD movement with snappy acceleration and smooth momentum.
- Shift / Space: dash with i-frames and dash-canceling.
- LMB: light combo chain.
- RMB: heavy / parry.
- Smooth mouse-orbit third-person camera.

## Naming Conventions
- `snake_case` — files, folders, functions, variables.
- `PascalCase` — classes, nodes.
- `UPPER_SNAKE_CASE` — constants.

## Narrative Rule
- Never invent, modify, or overwrite files in `res://narrative/` unless explicitly asked.
- Keep dialogue decoupled from combat scripts.