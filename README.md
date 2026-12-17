<div align="center">

# 🔐 KD-Lockpick

**A clean lockpick minigame with one export for any script, plus vehicle lockpicking out of the box.**

Kneel at the driver's door, work the pick around the lock and set every pin before it snaps. Fail and the alarm might go off.

![FiveM](https://img.shields.io/badge/FiveM-cerulean-f40552?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.4-2C2D72?style=flat-square&logo=lua)
![Standalone](https://img.shields.io/badge/standalone-no%20dependencies-1e1e1e?style=flat-square)
![ox_inventory](https://img.shields.io/badge/ox__inventory-optional-1e1e1e?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

<img src="docs/images/preview.png" alt="The lock dial with the pick, the sweet spot, set pins and lives left" width="820">

</div>

---

## ✨ Features

- **A minigame that feels like picking a lock.** The pick sweeps around the dial. Press **SPACE** (or click) when it's inside the glowing zone to set a pin. Every pin moves the zone, flips the direction and speeds the pick up.
- **Three presets** (easy, medium, hard) or your own numbers: pins, zone size, speed and allowed mistakes.
- **One export** for your other scripts: doors, safes, handcuffs, anything.
- **Vehicle lockpicking included.** Use the `lockpick` item (or `/lockpick`) at the driver's door of a locked car. Your character kneels at the door while you work.
- **Consequences.** A failed attempt can snap the pick and set off the car alarm, and `Config.OnAlarm` lets you send a police alert through your dispatch.
- **Server-checked.** The server checks the item, distance, lock state and cooldown, and a pick that is "finished" faster than a human can do it is ignored.
- **Danish and English** included. **0.00 ms idle.**

---

## 🚀 Installation

1. Download the [latest release](../../releases/latest), extract it and rename the folder to `kd_lockpick`.
2. Add `ensure kd_lockpick` to your `server.cfg`.
3. **ox_inventory (optional):** add the item to `ox_inventory/data/items.lua`:
   ```lua
   ['lockpick'] = {
       label = 'Dirk',
       weight = 50,
       client = { export = 'kd_lockpick.useLockpick' },
   },
   ```
   Without ox_inventory, use `/lockpick` (no item check).

---

## 🔌 Using the minigame in your own script

```lua
-- client side, from a thread
local success = exports.kd_lockpick:Start('hard')

-- or your own settings
local success = exports.kd_lockpick:Start({ pins = 6, zone = 20, speed = 300, misses = 0 })

if success then
    -- open the door, safe, cuffs ...
end
```

`Start` waits until the player wins, fails or presses ESC, then returns `true` or `false`.

---

## ⚙️ Configuration

```lua
Config.Difficulty = {
    easy   = { pins = 3, zone = 46, speed = 150, misses = 2 },
    medium = { pins = 4, zone = 34, speed = 200, misses = 1 },
    hard   = { pins = 5, zone = 24, speed = 260, misses = 0 },
}

Config.Vehicle = {
    Enabled = true, Item = 'lockpick', Command = 'lockpick', Difficulty = 'medium',
    BreakChance = 0.35, AlarmChance = 0.6, Cooldown = 6,
    Blacklist = { [18] = true, [15] = true, [16] = true }, -- emergency, helicopters, planes
}

Config.OnAlarm = function(src, coords, plate)
    -- send a dispatch alert here
end
```

---

## 🎮 Keys

| Key | Action |
|---|---|
| **SPACE** / **E** / click | Set the pin |
| **ESC** | Give up |

---

## 📝 License

[MIT](LICENSE). Use it, change it, ship it. Credit is appreciated but not required.

<div align="center">

If you like it, a ⭐ on GitHub is much appreciated!

<sub>Made by <a href="https://komadev.dk">Koma Development</a> · <a href="https://discord.gg/komadev">discord.gg/komadev</a></sub>

</div>

## What's new in 1.0.1

- Built-in update check: the server console and admins are told when a new version is out
