# Ninja Froggy - Developer Documentation

A 2D platformer built in **Godot 4.5** using **GDScript**. This document covers everything you need to understand, modify, and extend the project.

---

## Table of Contents

1. [Getting Started](#getting-started)
2. [Project Structure](#project-structure)
3. [Scene Reference](#scene-reference)
4. [Script Reference](#script-reference)
5. [How to Add a New Level](#how-to-add-a-new-level)
6. [How to Add New Collectables](#how-to-add-new-collectables)
7. [How to Modify the Player](#how-to-modify-the-player)
8. [Audio System](#audio-system)
9. [Input Mapping](#input-mapping)
10. [Signal Connections](#signal-connections)
11. [Troubleshooting](#troubleshooting)

---

## Getting Started

### Prerequisites

- Download and install [Godot Engine 4.5](https://godotengine.org/download/) (Standard or Mono build)
- No additional plugins or addons are required

### Running the Project

1. Open Godot 4.5
2. Click **Import** and navigate to the project folder
3. Select `project.godot` and click **Import & Edit**
4. Press **F5** or click the Play button to run the game
5. The game launches at the Main Menu

### Project Settings

| Setting | Value | Location |
|---------|-------|----------|
| Renderer | Mobile | `project.godot` |
| Main Scene | `Main_menu.tscn` | `project.godot` → run/main_scene |
| Window Size | Default (1152x648) | `project.godot` → display |
| Render Color | `#3a8a4c` (green) | `project.godot` → rendering |

---

## Project Structure

```
Frog_Platformer/
│
├── project.godot                  # Godot project configuration
├── default_bus_layout.tres        # Audio bus hierarchy (Master → Music, SFX)
│
├── Scenes/                        # All game scenes (.tscn files)
│   ├── Main_menu.tscn             # Main menu (entry point)
│   ├── main.tscn                  # Level 1
│   ├── level2.tscn                # Level 2
│   ├── player.tscn                # Player character (instanced in levels)
│   ├── collectables.tscn          # Cherry collectable (instanced in levels)
│   └── win_screen.tscn            # Victory screen after Level 2
│
├── scripts/                       # All GDScript files (.gd)
│   ├── main_menu.gd               # Menu UI logic
│   ├── player.gd                  # Player movement, animation, death
│   ├── game_manager.gd            # Scoring, level clear, transitions
│   ├── collectables.gd            # Pickup detection
│   └── win_screen.gd              # Win screen button
│
├── Audio/
│   ├── main.mp3                   # Level 1 + Menu background music
│   ├── level_2.mp3                # Level 2 background music
│   └── SFX/
│       ├── jumpsound.mp3          # Jump sound effect
│       ├── fall_sound.mp3         # Falling sound effect
│       ├── running_sound.mp3      # Running/walking sound effect
│       └── level_complete.mp3     # Level cleared celebration
│
├── Player/                        # Player sprite sheets (32x32 per frame)
│   ├── Idle (32x32).png           # 11 frames
│   ├── Run (32x32).png            # 12 frames
│   ├── Jump (32x32).png           # 1 frame
│   ├── Fall (32x32).png           # 1 frame
│   ├── Double Jump (32x32).png    # Unused - available for future use
│   ├── Hit (32x32).png            # Unused - available for future use
│   └── Wall Jump (32x32).png      # Unused - available for future use
│
├── Terrain/
│   └── Terrain (16x16).png        # Tileset spritesheet for level geometry
│
├── Background/
│   ├── Green.png                  # In-game level background
│   └── menu_background.png        # Main menu background
│
├── Collectors/
│   └── Cherries.png               # Cherry sprite sheet (17 frames, animated)
│
└── Fonts/
    └── RubikSprayPaint-Regular.ttf # Title/menu font
```

---

## Scene Reference

### Main_menu.tscn (Entry Point)

```
MainMenu (Control) [main_menu.gd]
├── Background (Panel)              # Menu background image
├── Title (Label)                   # "NINJA FROGGY" text
├── Menu (Panel)
│   ├── StartMenu (VBoxContainer)
│   │   ├── start (Button)          # → _on_start_pressed()
│   │   ├── options (Button)        # → _on_options_pressed()
│   │   └── exit (Button)           # → _on_exit_pressed()
│   └── OptionPanel (Panel, hidden)
│       └── VBoxContainer
│           ├── OptionTitle (Label)
│           ├── FullScreen (CheckButton) → _on_full_screen_toggled()
│           ├── Music (Label)
│           ├── MusicSlider (HSlider)    → _on_music_slider_value_changed()
│           ├── SFX (Label)
│           ├── SFX_Slider (HSlider)     → _on_sfx_slider_value_changed()
│           └── Back (Button)            → _on_back_pressed()
└── AudioStreamPlayer2D             # Menu music (main.mp3, bus: Music)
```

**How it works:**
- StartMenu and OptionPanel are toggled visible/hidden to switch between panels
- Start button loads `Scenes/main.tscn` via `change_scene_to_file()`
- Options modify AudioServer bus volumes and DisplayServer window mode
- Exit button calls `get_tree().quit()`

---

### player.tscn (Reusable Player)

```
CharacterBody2D [player.gd]
├── AnimatedSprite2D               # Sprite display with SpriteFrames
│   SpriteFrames animations:
│   - idle: 11 frames, 12 FPS, looping
│   - running: 12 frames, 10 FPS, looping
│   - jump: 1 frame
│   - fall: 1 frame
│   Autoplay: "idle"
│
├── CollisionShape2D               # CapsuleShape2D (height: 26)
│   position: (0, 3)
│
├── Camera2D
│   zoom: (1.5, 1.5)
│   position_smoothing: enabled
│   limits: left=0, top=0, right=1504, bottom=654
│
├── AnimationPlayer                 # Drives AnimatedSprite2D via keyframes
│   animations:
│   - RESET, idle, run, jump, fall
│   Autoplay: "idle"
│
├── Jump_sound (AudioStreamPlayer)  # bus: SFX, volume: -1 dB
├── Fall_sound (AudioStreamPlayer)  # bus: SFX, volume: -10 dB
└── Running_sound (AudioStreamPlayer) # bus: SFX, volume: -10 dB
```

**How AnimationPlayer works:**
The AnimationPlayer does NOT play sprite animations directly. Instead, each animation sets two properties on AnimatedSprite2D:
1. `animation` - which SpriteFrames animation to use (e.g., "idle", "running")
2. `frame` - which frame index to display

This means the actual sprite animation frames are defined in the AnimatedSprite2D's SpriteFrames resource, and the AnimationPlayer just switches between them.

---

### main.tscn (Level 1)

```
main (TextureRect)                  # Background (Green.png, stretched)
├── Tileset (TileMap)               # Level geometry with collision
│   TileSet: Terrain (16x16).png
│   Physics layer 0, collision layer 1
│
├── CharacterBody2D [instanced from player.tscn]
│   position: (60, 531)             # Player spawn point
│
├── GameManager (Node) [game_manager.gd]
│   unique_name_in_owner: true      # Accessed as %GameManager
│   next_level_scene: level2.tscn   # Set in inspector
│
├── colletabels (Node)              # Container for collectables
│   ├── Area2D  → position (233, 565)
│   ├── Area2D2 → position (286, 565)
│   ├── Area2D3 → position (339, 565)
│   ├── Area2D4 → position (61, 333)
│   ├── Area2D5 → position (786, 169)
│   ├── Area2D6 → position (834, 169)
│   ├── Area2D7 → position (1382, 477)
│   └── Area2D8 → position (1382, 534)
│
├── Points (CanvasLayer)
│   ├── Label (unique_name: %Label) # "Points : 0"
│   ├── LevelClearedLabel           # Hidden until level clear
│   └── Pause (Button)              # → _on_pause_pressed()
│
├── Background_music (AudioStreamPlayer) # main.mp3, autoplay, looping
├── Cheers (AudioStreamPlayer)           # level_complete.mp3
│
└── KillZone (Area2D)               # Death zone below map
    position: (752, 750)
    └── CollisionShape2D            # RectangleShape2D (2000x100)
```

**Signal Connections:**
- `Points/Pause.pressed` → `CharacterBody2D._on_pause_pressed()`
- `KillZone.body_entered` → `CharacterBody2D.die()`

---

### level2.tscn (Level 2)

Same structure as Level 1 with these differences:
- Player spawn: `(32, 512)`
- KillZone position: `(575, 750)`
- Background music: `level_2.mp3`
- **No `next_level_scene` set** → clearing Level 2 goes to win_screen.tscn

---

### collectables.tscn (Reusable Cherry)

```
Area2D [collectables.gd]
├── AnimatedSprite2D               # 17-frame cherry animation, 24 FPS
│   SpriteFrames animation: "default"
│   Autoplay: "default"
│
└── CollisionShape2D               # CircleShape2D
```

**Signal Connection:**
- `Area2D.body_entered` → itself (`_on_body_entered`)
- Checks if body is `CharacterBody2D` → calls `queue_free()` + `game_manager.add_point()`

---

### win_screen.tscn (Victory Screen)

```
WinScreen (Control) [win_screen.gd]
├── Background (TextureRect)        # Green.png
├── WinLabel (Label)                # "You Win!" (RubikSprayPaint, size 80)
├── Subtitle (Label)                # "Ninja Froggy has completed all levels!"
├── MenuButton (Button)             # "Main Menu" → _on_menu_pressed()
└── Cheers (AudioStreamPlayer)      # level_complete.mp3, autoplay
```

---

## Script Reference

### player.gd

```gdscript
extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const DECELERATION = 1000.0

var spawn_position: Vector2        # Set in _ready() from global_position
```

**Functions:**

| Function | Description |
|----------|-------------|
| `_ready()` | Stores the initial position as `spawn_position` |
| `_physics_process(delta)` | Main game loop: gravity, input, animation, movement |
| `_on_pause_pressed()` | Transitions to Main_menu.tscn |
| `die()` | Resets position to `spawn_position`, stops velocity, plays "idle" |

**Movement Logic Flow (per frame):**
1. Apply gravity if not on floor
2. Check jump input → if on floor or wall, apply jump velocity
3. Get horizontal direction from input
4. If moving: set velocity.x, play "run" anim, play running sound, flip sprite
5. If not moving: decelerate, play "idle" anim, stop running sound
6. If falling (not on floor + velocity.y > 0): play "fall" anim, play fall sound
7. Call `move_and_slide()`
8. If hit ceiling: zero out vertical velocity, play jump sound

**Important:** The `is_on_floor()` and `is_on_wall()` checks only work AFTER `move_and_slide()` is called. Animation state decisions happen before movement, so they use the previous frame's collision state.

---

### game_manager.gd

```gdscript
extends Node

@export var next_level_scene: PackedScene    # Set per-level in inspector

@onready var collectables_container          # "../colletabels" node
@onready var label: Label                    # %Label or ../Points/Label
@onready var level_cleared_label: Label      # ../Points/LevelClearedLabel
@onready var cheers: AudioStreamPlayer       # ../Cheers

var total_collection = 0    # Total cherries in the level
var points = 0              # Current collected count
```

**Functions:**

| Function | Description |
|----------|-------------|
| `_ready()` | Counts children of `colletabels` to set `total_collection` |
| `add_point()` | Increments points, updates label, checks if level complete |
| `trigger_level_clear()` | Shows "Level Cleared!" label, plays cheers, waits 1.5s, transitions |

**Level Transition Logic:**
```
if next_level_scene is set → change_scene_to_packed(next_level_scene)
if next_level_scene is null → change_scene_to_file("res://Scenes/win_screen.tscn")
```

**To change what happens after a level:** Edit the `next_level_scene` export in the inspector, or modify the `trigger_level_clear()` function.

---

### collectables.gd

```gdscript
extends Area2D

@onready var game_manager: Node = %GameManager    # Unique name reference

func _on_body_entered(body: Node2D) -> void:
    if body is CharacterBody2D:
        queue_free()                  # Remove the collectable
        game_manager.add_point()      # Notify the game manager
```

**Important:** The `%GameManager` unique name reference requires the GameManager node to have `unique_name_in_owner = true` in its scene. Both `main.tscn` and `level2.tscn` set this.

---

### main_menu.gd

```gdscript
extends Control

@onready var OptionsMenu = get_node_or_null("Menu/OptionPanel")
@onready var StartMenu = get_node_or_null("Menu/StartMenu")
```

**Functions:**

| Function | Description |
|----------|-------------|
| `_on_start_pressed()` | Loads `Scenes/main.tscn` |
| `_on_exit_pressed()` | Quits the game |
| `_on_options_pressed()` | Hides StartMenu, shows OptionPanel |
| `_on_back_pressed()` | Shows StartMenu, hides OptionPanel |
| `_on_music_slider_value_changed(value)` | Sets Music bus volume (linear_to_db) |
| `_on_sfx_slider_value_changed(value)` | Sets SFX bus volume (linear_to_db) |
| `_on_full_screen_toggled(toggled_on)` | Toggles DisplayServer window mode |

**Volume Control Math:**
```gdscript
AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
```
Slider range: 0.0 to 1.0 → converted to decibels via `linear_to_db()`.
A value of 0.0 = -60 dB (silence), 1.0 = 0 dB (full volume).

---

## How to Add a New Level

### Step 1: Create the Scene

1. **Scene → New Scene** → Add a `Node2D` as root, name it (e.g., "Level3")
2. Save as `Scenes/level3.tscn`

### Step 2: Add Required Nodes

Add these nodes in order (names must match for scripts to find them):

```
Level3 (Node2D)
├── GameManager (Node)              # Name: "GameManager"
│   unique_name_in_owner: true      # Check this in Node panel
│   script: res://scripts/game_manager.gd
│   next_level_scene: (set next level or leave empty for win screen)
│
├── TextureRect                     # Background
│   texture: res://Background/Green.png
│   stretch_mode: 1 (Tile)
│   anchors_preset: 15 (Full Rect)
│
├── TileMap                         # Level geometry
│   tile_set: (create new TileSet using Terrain (16x16).png)
│   Paint your level in the 2D editor
│
├── colletabels (Node or Node2D)    # IMPORTANT: must be named "colletabels"
│   └── [instances of collectables.tscn at your desired positions]
│
├── CharacterBody2D                 # Player (instance of player.tscn)
│   position: (your spawn point)
│
├── Points (CanvasLayer)
│   ├── Label (unique_name: true)   # Score display
│   ├── LevelClearedLabel           # Hidden label for "Level Cleared!"
│   └── Pause (Button)              # "Pause" button
│
├── Background_music (AudioStreamPlayer)
│   autoplay: true
│   looping: true
│   bus: (default)
│
├── Cheers (AudioStreamPlayer)      # Required for game_manager
│   stream: res://Audio/SFX/level_complete.mp3
│
└── KillZone (Area2D)               # Death zone
    position: (center_x, 750)       # Below visible area
    └── CollisionShape2D
        shape: RectangleShape2D (size: 2000x100)
```

### Step 3: Connect Signals

In the Scene tree, right-click → **Connect Signal**:

| From | To | Method |
|------|----|--------|
| `Pause.pressed` | `CharacterBody2D` | `_on_pause_pressed` |
| `KillZone.body_entered` | `CharacterBody2D` | `die` |

### Step 4: Link from Previous Level

Open the previous level's scene, select the **GameManager** node, and set `next_level_scene` to your new level (drag `level3.tscn` from FileSystem into the inspector field).

### Step 5: Set TileMap Collision

1. Select the TileMap node
2. Open the TileSet in the Inspector
3. Go to **Physics Layer 0** → ensure `collision_layer = 1`
4. Paint tiles using the TileMap editor - tiles auto-include collision from the TileSet configuration

---

## How to Add New Collectables

### Modify an Existing Collectable

The collectable scene (`collectables.tscn`) uses a 17-frame animated cherry sprite. To change the sprite:

1. Open `Scenes/collectables.tscn`
2. Select `AnimatedSprite2D`
3. In the Inspector → Sprite Frames → click to open the editor
4. Replace frames with your new sprite sheet frames
5. Adjust animation speed as needed

### Create a New Collectable Type

1. Duplicate `collectables.tscn` → save as `collectables2.tscn`
2. Change the sprite frames to your new art
3. In your level scene, instance `collectables2.tscn` instead of `collectables.tscn`
4. The pickup logic remains the same - it calls `game_manager.add_point()`

**Note:** The game manager counts ALL children of the `colletabels` node. If you mix collectable types, all are counted toward `total_collection`.

---

## How to Modify the Player

### Movement Constants (player.gd)

| Constant | Default | Effect |
|----------|---------|--------|
| `SPEED` | 200.0 | Horizontal movement speed (pixels/sec) |
| `JUMP_VELOCITY` | -400.0 | Jump impulse (negative = upward) |
| `DECELERATION` | 1000.0 | How quickly the player stops when releasing movement |

### Adding Double Jump

The sprite sheet `Player/Double Jump (32x32).png` exists but is unused. To implement:

1. Open `Scenes/player.tscn` → `AnimatedSprite2D` → SpriteFrames
2. Add a new animation named `"double_jump"` with frames from the Double Jump sprite sheet
3. Add a matching animation in the AnimationPlayer
4. In `player.gd`, add a jump counter and logic:

```gdscript
var jumps_remaining = 2

func _physics_process(delta: float) -> void:
    # ... existing code ...

    if is_on_floor():
        jumps_remaining = 2

    if Input.is_action_just_pressed("jump") and jumps_remaining > 0:
        velocity.y = JUMP_VELOCITY
        jumps_remaining -= 1
        anim.play("jump")
```

### Adding Wall Jump Animation

The `Player/Wall Jump (32x32).png` sprite sheet exists but has no animation defined. To add it:

1. Open `player.tscn` → `AnimatedSprite2D` → SpriteFrames
2. Add animation `"wall_jump"` with frames from Wall Jump sprite sheet
3. In `player.gd`, when `is_on_wall()` and jumping, play `"wall_jump"` instead of `"jump"`

### Adjusting Camera Limits

Camera limits are set in `player.tscn` on the Camera2D node. To set per-level limits:

**Option A: Override in each level scene**
1. Instance player.tscn in your level
2. Select the Camera2D child
3. Override `limit_left`, `limit_top`, `limit_right`, `limit_bottom` in the inspector

**Option B: Set via script**
Add to `player.gd`:
```gdscript
@export var camera_limits: Vector4 = Vector4(0, 0, 1504, 654)

func _ready() -> void:
    spawn_position = global_position
    var cam = $Camera2D
    cam.limit_left = int(camera_limits.x)
    cam.limit_top = int(camera_limits.y)
    cam.limit_right = int(camera_limits.z)
    cam.limit_bottom = int(camera_limits.w)
```

---

## Audio System

### Bus Layout (`default_bus_layout.tres`)

```
Master
├── Music          # Background music
└── SFX            # Sound effects
```

### Audio Nodes in Use

| Node | File | Bus | Used In |
|------|------|-----|---------|
| Background_music | main.mp3 | (default/Master) | Level 1, Menu |
| AudioStreamPlayer | level_2.mp3 | (default/Master) | Level 2 |
| Jump_sound | jumpsound.mp3 | SFX | Player |
| Fall_sound | fall_sound.mp3 | SFX | Player |
| Running_sound | running_sound.mp3 | SFX | Player |
| Cheers | level_complete.mp3 | (default) | Levels, Win Screen |

### Adjusting Volume

**In code (main_menu.gd):**
```gdscript
AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
```

**Adding a new audio bus:**
1. Open **Audio** tab at the bottom of the editor
2. Click **Add Bus** (+ button)
3. Name it and set its parent (e.g., child of Master)
4. Assign nodes to the bus via their Inspector → Bus property

---

## Input Mapping

Defined in `project.godot` under `[input]`:

| Action Name | Keys |
|-------------|------|
| `left` | A key, Left arrow |
| `right` | D key, Right arrow |
| `jump` | Space bar, Up arrow |

### Adding New Input Actions

1. Open **Project → Project Settings → Input Map**
2. Click **Add Action**
3. Name it (e.g., `"attack"`)
4. Click **+** next to the action → add key/joypad/mouse bindings
5. Use in code: `Input.is_action_just_pressed("attack")`

---

## Signal Connections

### Complete Signal Map

**Main Menu (`Main_menu.tscn`):**
| Signal | From | To | Method |
|--------|------|----|--------|
| `pressed` | Menu/StartMenu/start | MainMenu | `_on_start_pressed` |
| `pressed` | Menu/StartMenu/options | MainMenu | `_on_options_pressed` |
| `pressed` | Menu/StartMenu/exit | MainMenu | `_on_exit_pressed` |
| `toggled` | Menu/OptionPanel/FullScreen | MainMenu | `_on_full_screen_toggled` |
| `value_changed` | Menu/OptionPanel/MusicSlider | MainMenu | `_on_music_slider_value_changed` |
| `value_changed` | Menu/OptionPanel/SFX_Slider | MainMenu | `_on_sfx_slider_value_changed` |
| `pressed` | Menu/OptionPanel/Back | MainMenu | `_on_back_pressed` |

**Level 1 (`main.tscn`):**
| Signal | From | To | Method |
|--------|------|----|--------|
| `pressed` | Points/Pause | CharacterBody2D | `_on_pause_pressed` |
| `body_entered` | KillZone | CharacterBody2D | `die` |

**Level 2 (`level2.tscn`):**
| Signal | From | To | Method |
|--------|------|----|--------|
| `pressed` | TextureRect/Pause | CharacterBody2D | `_on_pause_pressed` |
| `body_entered` | KillZone | CharacterBody2D | `die` |

**Collectables (`collectables.tscn`):**
| Signal | From | To | Method |
|--------|------|----|--------|
| `body_entered` | Area2D (self) | Area2D (self) | `_on_body_entered` |

**Win Screen (`win_screen.tscn`):**
| Signal | From | To | Method |
|--------|------|----|--------|
| `pressed` | MenuButton | WinScreen | `_on_menu_pressed` |

---

## Troubleshooting

### "GameManager not found" / Null reference errors

The `game_manager.gd` script uses `%GameManager` (unique name) and `"../colletabels"` (node path). Ensure:
- The GameManager node has **Unique Name** enabled in the Node panel
- The collectables container is named exactly `"colletabels"` (this is a known typo in the project, but it must match)
- The GameManager is a **direct child** of the scene root (not nested)

### "Label not found" / Points not updating

The game_manager looks for the label in two ways:
1. `%Label` (unique name) - requires a Label with unique_name_in_owner enabled
2. `get_node_or_null("../Points/Label")` - fallback path

Ensure your Points/Label node exists and is named "Label".

### No sound on level complete

The `Cheers` AudioStreamPlayer must be a direct child of the scene root. Game manager looks for `"../Cheers"` relative to the GameManager node.

### Player falls through the map

Ensure the TileMap has a Physics Layer with collision configured. The collision layer should be set to 1 (or match the player's collision mask).

### Pause button does nothing in Level 2

Ensure the signal connection exists: `Pause.pressed` → `CharacterBody2D._on_pause_pressed`. The Pause button in Level 2 is a child of TextureRect (unlike Level 1 where it's a child of Points).

### KillZone doesn't kill the player

The KillZone signal must connect `body_entered` → `CharacterBody2D.die`. The KillZone's collision layer/mask must be set so it can detect the player's CharacterBody2D. By default, Area2D detects bodies on collision layer 1.

### Camera doesn't follow player or shows wrong area

The Camera2D is a child of the player scene, so it follows automatically. If limits feel wrong, check:
- `limit_right` and `limit_bottom` in Camera2D properties
- These may need adjustment per-level if your level dimensions differ

### Animation looks wrong / sprite doesn't animate

The AnimationPlayer drives the AnimatedSprite2D by setting its `animation` and `frame` properties. If you add new animations:
1. Add the animation to SpriteFrames first (on AnimatedSprite2D)
2. Then add a matching animation in AnimationPlayer that sets the correct `animation` and `frame` values

### collectables node naming

The container is named `"colletabels"` (a typo that has become part of the project). If you rename it, you must update:
- `game_manager.gd` line 5: `get_node_or_null("../colletabels")`
- Both `main.tscn` and `level2.tscn` node names

---

## Unused Assets

These sprite sheets exist in `Player/` but are not currently used in any scene or script. They are available for future features:

| File | Suggested Use |
|------|---------------|
| `Double Jump (32x32).png` | Double jump mechanic |
| `Hit (32x32).png` | Damage/death animation |
| `Wall Jump (32x32).png` | Wall jump animation |

---

## License

Not specified.
