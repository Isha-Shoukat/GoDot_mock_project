## Getting Started

1. Install [Godot Engine](https://godotengine.org/) (version 4.x recommended)
2. Clone this repository:
```bash
   git clone https://github.com/Isha-Shoukat/GoDot_mock_project
```
3. Open the project in Godot
4. Open `house.tscn`
5. Press `F5` to run the simulation

## Tech Stack

- **Engine:** Godot Engine
- **Language:** GDScript

## Features

- **3D House Model** — Multi-room layout representing a realistic home environment
- **Interactive Characters** — Four controllable family members: Mother, Father, Girl, and Boy
- **Point-and-Click Navigation** — Select a character, select a destination room, and the character walks there automatically
- **Orbit Camera System** — Full keyboard-based camera control for viewing the house from any angle

## Controls

| Key | Action |
|-----|--------|
| `Left Arrow` | Rotate camera left |
| `Right Arrow` | Rotate camera right |
| `Up Arrow` | Tilt view upward |
| `Down Arrow` | Tilt view downward |
| `Page Up` | Zoom in |
| `Page Down` | Zoom out |

## How It Works

1. Click on a character button (e.g., "Boy") to select them — the selected character highlights.
2. Click on a room button (e.g., "Kitchen") to set the destination.
3. The selected character automatically walks to the chosen room.
4. Use the arrow keys and Page Up/Down to explore the house from different angles at any time.

## Future Improvements

- Add appliance interaction (turn lights on/off, etc.)
- Add day/night cycle
- Add voice or gesture-based control
