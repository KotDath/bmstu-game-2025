# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Godot 4.4 first-person shooter game called "bmstu-game-2025". It features a cyclical level progression system with alternating dialogs and combat courses set in a university environment.

## Core Architecture

### Scene Management System
The game uses a sophisticated scene transition system managed by `SceneManager` (autoloaded):
- Cyclical progression: MainScene → Dialog1 → Course1 → Dialog2 → Course2 → Dialog3 → Course3 → Dialog4 → MainScene
- Handles smooth transitions with fade effects
- Manages UI visibility based on scene type
- Access via static methods: `SceneManager.go_to_next_scene()`, `SceneManager.complete_dialog()`, `SceneManager.complete_course()`

### Component-Based Enemy System
- Health system via `HealthComponent` with signals for damage/death
- AI components: `FollowComponent`, `AttackComponent` variants (melee, ranged, shield support)
- Enemy variants with different behaviors and weapon drops

### Weapon System Architecture
- Resource-driven weapon parameters via `WeaponParameters` class
- Multiple weapon types: projectile-based, laser (continuous), melee
- Weapon pickup system with automatic player equipping
- Weapon sway, recoil, and spread mechanics built into player controller

### Player Controller Features
- First-person movement with dash mechanics and temporary invincibility
- Camera-relative weapon lag and strafe tilt effects
- Integrated health system with UI notifications
- Debug commands for testing (K=kill enemy, H=heal, J=damage, O=toggle spawn, P=spawn stats, I=debug zones)

## Key Autoloads
- `SceneManager`: Scene transitions and progression management
- `InteractionUi`: Global UI container for health bars, interaction prompts, level UI
- `AudioManager`: Global audio system for effects and music
- `GDAIMCPRuntime`: MCP plugin integration for AI assistance

## Development Commands

### Testing the Game
- Run main scene: `res://stages/main_scene.tscn`
- Individual scene testing available via scene files in `stages/`
- Use debug commands in courses (K, H, J, O, P, I keys)

### Scene Structure
- `stages/` - Main scenes (menu, courses, dialogs)
- `entities/` - Game objects (player, enemies, weapons, pickups, projectiles)
- `common/` - Shared systems (managers, UI, components, resources)
- `assets/` - Art assets, audio, models organized by type

## Code Conventions (from .cursorrules)
- GDScript with snake_case for variables/functions, PascalCase for classes
- Use `@export` for inspector properties, `@onready` for node references
- Signal-based communication between components
- Component-based architecture preferred over inheritance
- Node3D for 3D scenes, Control for UI

## Level Design System

### Course Levels
Managed by `GameManager` with configurable:
- `required_kills`: Target enemy eliminations
- `level_time`: Time limit in seconds  
- `level_mode`: TIMER (time-based) / KILLS (kill-based) / JACKETS (collect items)
- Enemy spawning via `Spawner` nodes with distance-based spawn zones

### Dialog System
- JSON-based dialog files in `entities/dialogs/`
- Auto-progression to next scene when dialog completes
- Integration with SceneManager for seamless transitions

## Weapon Integration
When adding new weapons:
1. Create weapon scene with appropriate components
2. Define `WeaponParameters` resource with projectile scene, damage, cooldown, etc.
3. Create pickup scene using `WeaponPickupComponent`
4. Add to enemy drop tables if desired

## Audio System
- Global `AudioManager` handles positional audio effects
- Level-specific music via GameManager
- Weapon sounds configurable via WeaponParameters resource

## Input Map
Standard FPS controls: WASD (move), Space (jump), Shift (dash), Mouse (look/fire), R (reload), F (interact), number keys (weapon select), mouse wheel (weapon cycle)

## File Organization
The project uses feature-based organization - related scenes and scripts are grouped together rather than separated by type. When creating new features, follow this pattern by keeping associated files in the same directory.