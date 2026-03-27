# 🌿 Legacy.xyz | Premium UI Library

A high-performance, mobile-responsive UI framework built for Roblox scripts. Features a sleek **Emerald Green and Onyx** design system, professional animations, and a robust configuration handler.



Must have Lua Expierence to follow along with the readme 
you should have 0 problem making new tabs etc.
---

## 🛠️ Getting Started

To use the library in your script, copy the loadstring below:

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/coplamn/legacyui/refs/heads/main/ui.lua"))()
local Flags = getgenv().Flags -- Central storage for all component states
```

---

## 📐 Library Structure

1. **Window**: The main vessel for your interface.
2. **Tab**: Navigation categories along the top header.
3. **Section**: Divided into Left and Right columns within each Tab.
4. **Components**: Interactive elements like Toggles, Sliders, and Dropdowns.

---

## 🏗️ Basic Example

```lua
local Window = Library:Window({
    Title = "THE BRONX",
    Subtitle = ".XYZ",
    Size = UDim2.new(0, 680, 0, 460)
})

local MainTab = Window:Tab({ Name = "MAIN" })
local PlayersSection = MainTab:Section({ Name = "Local Player", Side = "Left" })

PlayersSection:Toggle({
    Name = "No Jump Cooldown",
    Flag = "NoJumpCooldown_Enabled",
    Default = false,
    Callback = function(state)
        print("Jump Cooldown:", state)
    end
})
```

---

## 🎨 Component API

### 🔘 Toggle
Mobile-friendly ON/OFF text status.
```lua
Section:Toggle({
    Name = "Toggle Title",
    Flag = "ToggleFlag",
    Default = false,
    Callback = function(v) end
})
```

### 🎚️ Slider
Smooth sliding with decimal support.
```lua
Section:Slider({
    Name = "WalkSpeed",
    Flag = "WalkSpeed_Value",
    Min = 16,
    Max = 500,
    Decimal = 1,
    Default = 16,
    Callback = function(v) end
})
```

### 📜 Dropdown
Multi-select and search support.
```lua
Section:Dropdown({
    Name = "Select Weapon",
    Flag = "SelectedWeapon",
    Options = {"M4A1", "Glock-17", "AK-47"},
    Default = "M4A1",
    Callback = function(v) end
})
```

### ⌨️ Keybind
Supports Toggle, Hold, and Always modes.
```lua
Section:Keybind({
    Name = "Combat Mode",
    Flag = "Combat_Bind",
    Default = Enum.KeyCode.E,
    Mode = "Toggle", -- "Toggle", "Hold", "Always"
    Callback = function(v) end
})
```

### 🎨 Colorpicker
Attaches to any component (usually a Label).
```lua
Section:Label({ Name = "UI Accent" }):Colorpicker({
    Default = Color3.fromRGB(0, 255, 140),
    Callback = function(color)
        Library:RefreshTheme("accent", color)
    end
})
```

---

## 💾 Configuration System

LegacyUI comes with a built-in Settings tab to save and load your configurations automatically.
To enable it, simply call:

```lua
Library:Configs(Window)
```
- **Local Storage**: Configs are saved in root/Legacy/configs/ as `.cfg` (JSON).
- **Auto-Loading**: The system handles Color3 and Enum types automatically.

---

*Made By Havez*
