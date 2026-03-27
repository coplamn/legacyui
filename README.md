# 🌿 Legacy.xyz | Premium UI Library

A high-performance, mobile-responsive UI framework built for Roblox scripts. Features a sleek **Emerald Green and Onyx** design system, professional animations, and a robust configuration handler.

---

## 🛠️ Getting Started

To use the library in your script, copy the loadstring below:

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/coplamn/legacyui/refs/heads/main/ui.lua"))()
local Flags = getgenv().Flags -- Central storage for all component states
```

---

## 🏗️ Starter Boilerplate
Copy and paste this to start your project immediately:

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/coplamn/legacyui/refs/heads/main/ui.lua"))()

local Window = Library:Window({
    Title = "LEGACY",
    Subtitle = ".XYZ",
    Size = UDim2.new(0, 680, 0, 460)
})

local MainTab = Window:Tab({ Name = "Main" })
local PlayersSection = MainTab:Section({ Name = "Local Player", Side = "Left" })

PlayersSection:Toggle({
    Name = "Infinite Energy",
    Flag = "Energy_Enabled",
    Default = false,
    Callback = function(v) end
})

-- Load Settings Tab
Library:Configs(Window)

-- Send a notification
Library.Notifications:Create({
    Name = "Success: UI Loaded",
    LifeTime = 3
})
```

---

## 🎨 Component API Reference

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
    Increment = 1, -- Default is 1
    Default = 16,
    Suffix = " studs/s",
    Callback = function(v) end
})
```

### 📜 Dropdown
Multi-select and search support.
```lua
local D = Section:Dropdown({
    Name = "Select Weapon",
    Flag = "SelectedWeapon",
    Options = {"M4A1", "Glock-17", "AK-47"},
    Default = "M4A1",
    Callback = function(v) end
})

-- Update options later:
D.RefreshOptions({"Knife", "Pistol"})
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
    Flag = "AccentColor",
    Default = Color3.fromRGB(0, 255, 140),
    Callback = function(color)
        Library:RefreshTheme("accent", color)
    end
})
```

### 📝 Textbox
Input field with accent glow underline.
```lua
Section:Textbox({
    Name = "Username:",
    Flag = "Username_Input",
    Placeholder = "Enter name...",
    Default = "",
    Callback = function(v) end
})
```

---

## 💾 Configuration System

LegacyUI comes with a built-in Settings tab to save and load your configurations automatically.
To enable it, simply call:

```lua
Library:Configs(Window)
```
- **Local Storage**: Configs are saved in `root/Legacy/configs/` as `.cfg` (JSON).
- **Auto-Loading**: The system handles Color3 and Enum types automatically.

---

*Made By Havez*
