# Serpent

A snake game with puzzle elements, made in Godot 4.3 with GDScript. Catch the moving golden key before the timer runs out. The key behaves differently in every level.

**1st place, Game Development & Design, ASEF Albania 2026**

- Play the game: https://ayhanonder.itch.io/serpent
- Trailer: https://www.youtube.com/watch?v=uOVIkAZd9xw

![Screenshot](screenshots/mainmenu.png)
![Screenshot](screenshots/level1.png)
![Screenshot](screenshots/level3.png)

## How to play

- **Move:** arrow keys or WASD (on-screen arrows on a phone)
- **Pause:** Space
- **Score:** each fruit gives 10 points and makes the snake longer
- **Lives:** three. Walls, your own tail and poison apples each cost one

| Level | Time | How the key moves |
|---|---|---|
| 1 | 40 s | One grid square at a time, with random turns |
| 2 | 30 s | Freely, changing direction at random |
| 3 | 20 s | Teleports every 2 to 4 seconds |

## Where to look in the code

| File | What it does |
|---|---|
| `Scripts/snake_head.gd` | Grid movement, the tail following the head, wall and tail collisions |
| `Scripts/Key.gd`, `Scripts/KeyLevel2.gd`, `Scripts/KeyLevel3.gd` | The three key behaviours |
| `Scripts/Level1.gd` | Timer, lives, and placing fruit and poison only on free squares |
| `Scripts/Events.gd` | Shared signals, score and lives |

## About this repository

This repository shows the game's code and scenes, some information such as API keys were not shared. The project therefore does not run from these files alone. To play it, use the itch.io link above.

The private leaderboard key was removed so players won't be able to cheat.

## Credits

- Game by Ayhan Onder
- Some tutorial channels used during the development: https://www.youtube.com/@CodingWithRuss
https://www.youtube.com/@gamedevwithfabs2818

- Leaderboard plugin: [SilentWolf](https://silentwolf.com)
- Images and audio: from the internet and AI tools (not included here)
