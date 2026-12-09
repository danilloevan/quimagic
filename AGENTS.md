# AGENTS.md

## Mandatory Operating Rules

- **Clarify First:** If you have any questions ask me first. Do not assume or infer any ambiguity or unclear instructions.
- **Spec Template:** When the user asks to create a spec, read `docs/specs/spec-template.md` before drafting and use it as the template.
- **Reference Files in the Project Root:** Use videos, images, and text files provided in the project root solely as reference and inspiration. Store any asset or text used by the game in the appropriate project directory and reference it from there.

## Project Overview

- **Project:** Quimagic Prototype — 2D educational chemistry adventure (top-down exploration + first-person alchemy bench).
- **Engine & Tech:** Godot 4.7 (`GL Compatibility`), GDScript, Jolt Physics, UTF-8.
- **Entry Scene:** `res://scenes/ui/main_menu.tscn`
- **Global Autoload:** `GameState` (`res://scripts/core/game_state.gd`)

## Directory Map

- `scenes/` — `.tscn` scenes (`bench/`, `intro/`, `player/`, `props/`, `ui/`, `world/`)
- `scripts/` — GDScript logic (`core/`, bench synthesis, world generation, UI)
- `assets/` — Sprites, tilesets, fonts, and visual assets
- `docs/` — Game Design Document (GDD) and references

## Coding Conventions

- Use **static typing** in GDScript (`var items: Array[String] = []`, `func foo(id: String) -> void:`) and **tabs** for indentation.
- Keep code identifiers in `snake_case` (English) and preserve existing Portuguese UI text and `##` doc comments where established.
- Avoid editing `project.godot` or `.tscn` UIDs/serialized resources carelessly; verify scene-script bindings and signal connections when renaming or moving files.
