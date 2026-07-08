# 🚖 Rush Hour Taxi Game (x86 Assembly)

A fast-paced, retro-styled **Rush Hour Taxi Simulation** game written entirely in **x86 Assembly Language** using the **Irvine32** library and Win32 multimedia APIs (`Winmm.lib`). Navigate a busy, dynamically generated urban grid, dodge reckless traffic, pick up passengers, and drop them off before time runs out!

---

### 🕹️ Game Features

*   **🎮 Dynamic Map Generation:** Every run randomly scatters buildings, trees, bonus tokens, NPC traffic, and passengers across a 60x30 urban grid.
*   **⏱️ Multiple Game Modes:** Choose between a high-stakes **Time Mode** (with difficulty-scaled timers) and a casual **Endless Mode** to cruise at your own pace.
*   **🎨 Custom Player Experience:** Personalize your playthrough by choosing custom taxi colors (Red vs. Yellow) and logging your driver profile name.
*   **🔊 Immersive Audio FX:** Leverages native Windows MCI strings to execute concurrent background music, engine sounds, collision crashes, door clicks, and cash payout sounds.
*   **🏆 Persistent Leaderboard:** Integrates low-level File I/O (`CreateFile`, `WriteToFile`) to securely track and rank the top 10 driver high scores inside a local plaintext database (`leaderboard.txt`).
*   **⏸️ In-Game Pause System:** Seamless state preservation allows you to freeze the action mid-game and return to the main menu without losing progress.

---

### 🎮 How To Play

1.  **🚀 Start Instantly:** Launch the pre-compiled executable by double-clicking **`RushHour.exe`**.
2.  **Setup Driver Profile:** Pick your driver identity, choose a vehicle paint job, and lock in your difficulty setting.
3.  **Locate Passengers:** Search the white-paved city grid for passengers marked with a light-cyan **`P`**.
4.  **The Pickup:** Position your taxi next to the passenger and press **`Spacebar`** to load them into the cab.
5.  **Drop-off Goal:** A bright green destination zone will blink onto the grid. Race over to the zone to cash in on a 10-point bonus payout!
6.  **Stay Alert:** Hitting obstacles, buildings, or other reckless NPC cars will dynamically penalize your score based on your car type. Grab blue **`B`** tokens for free bonus points!

---

### ⌨️ Game Controls

| Key | Action |
| :--- | :--- |
| **`W` `A` `S` `D`** | Steer the Taxi (Up, Left, Down, Right) |
| **`Spacebar`** | Pick up passengers at adjacent tiles |
| **`P`** | Pause the action / Toggle Resume menu |
| **`M`** | Safely exit current screen to the Main Menu |

---

### 📦 Assets & Requirements

The game is ready-to-play right out of the box! However, please ensure that the following audio assets remain in the **same directory** as `RushHour.exe` so the native Windows multimedia player can play them during gameplay:
*   `bgmusic.mp3`
*   `carsound.mp3`
*   `crashsound.mp3`
*   `doorsound.mp3`
*   `pointssound.mp3`
*   `cashsound.mp3`