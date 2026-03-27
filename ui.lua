local InputService  = game:GetService("UserInputService")
local HttpService   = game:GetService("HttpService")
local GuiService    = game:GetService("GuiService")
local RunService    = game:GetService("RunService")
local CoreGui       = game:GetService("CoreGui")
local TweenService  = game:GetService("TweenService")
local Workspace     = game:GetService("Workspace")
local Players       = game:GetService("Players")

local lp            = Players.LocalPlayer
local mouse         = lp:GetMouse()

-- Short aliases
local vec2          = Vector2.new
local dim2          = UDim2.new
local dim           = UDim.new
local rgb           = Color3.fromRGB
local hex           = Color3.fromHex

-- Library init
getgenv().Legacy = getgenv().Legacy or {}
local Legacy = getgenv().Legacy

Legacy.Flags        = {}
Legacy.ConfigFlags  = {}
Legacy.Connections  = {}
Legacy.__index      = Legacy

local Flags          = Legacy.Flags
local ConfigFlags    = Legacy.ConfigFlags

-- [Notifications System]
Legacy.Notifications = { List = {} }
function Legacy.Notifications:Create(properties)
    if not self.Container then
        self.Container = Legacy:Create("ScreenGui", { Name = "LegacyNotifs", Parent = CoreGui, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
        self.Frame = Legacy:Create("Frame", { Parent = self.Container, Position = dim2(1, -25, 1, -25), AnchorPoint = vec2(1, 1), Size = dim2(0, 260, 1, 0), BackgroundTransparency = 1 })
        Legacy:Create("UIListLayout", { Parent = self.Frame, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = dim(0, 12), SortOrder = Enum.SortOrder.LayoutOrder })
    end

    local Notif = Legacy:Create("Frame", {
        Parent = self.Frame, Size = dim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = themes.preset.section,
        BorderSizePixel = 0, LayoutOrder = -#self.List, ClipsDescendants = false
    })
    Legacy:Themify(Notif, "section", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Notif, CornerRadius = dim(0, 8) })
    
    local Accent = Legacy:Create("Frame", { Parent = Notif, Size = dim2(0, 4, 1, 0), BackgroundColor3 = themes.preset.accent, BorderSizePixel = 0 })
    Legacy:Themify(Accent, "accent", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Accent, CornerRadius = dim(0, 8) })

    local Label = Legacy:Create("TextLabel", {
        Parent = Notif, Position = dim2(0, 15, 0, 10), Size = dim2(1, -25, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, Text = properties.Name or "Notification", TextColor3 = themes.preset.text,
        TextSize = 13, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left, RichText = true, TextWrapped = true
    })
    Legacy:Themify(Label, "text", "TextColor3")
    
    Legacy:Create("UIPadding", { Parent = Notif, PaddingTop = dim(0, 10), PaddingBottom = dim(0, 10) })

    -- Animation
    Notif.Position = dim2(1.5, 0, 0, 0)
    Legacy:Tween(Notif, { Position = dim2(0, 0, 0, 0) })

    task.delay(properties.LifeTime or 5, function()
        Legacy:Tween(Notif, { Position = dim2(1.5, 0, 0, 0) }).Completed:Connect(function()
            Notif:Destroy()
        end)
    end)
end

local themes = {
    preset = {
        accent       = rgb(0, 255, 140),
        background   = rgb(10, 10, 12),
        section      = rgb(16, 16, 18),
        element      = rgb(22, 22, 25),     
        
        outline      = rgb(35, 35, 40),
        text         = rgb(240, 240, 240), 
        subtext      = rgb(140, 140, 150),
        
        tab_active   = rgb(0, 255, 140),     
        tab_inactive = rgb(140, 140, 150),
    },
    utility = {}
}

for property, _ in themes.preset do
    themes.utility[property] = {
        BackgroundColor3 = {}, TextColor3 = {}, ImageColor3 = {}, Color = {}, ScrollBarImageColor3 = {}
    }
end

-- misc helpers
function Legacy:Tween(Object, Properties, Info)
    if not Object then return end
    local tween = TweenService:Create(Object, Info or TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Properties)
    tween:Play()
    return tween
end

function Legacy:Create(instance, options)
    local ins = Instance.new(instance)
    for prop, value in options do ins[prop] = value end
    if ins:IsA("TextButton") or ins:IsA("ImageButton") then ins.AutoButtonColor = false end
    return ins
end

function Legacy:Themify(instance, theme, property)
    if not themes.utility[theme] then return end
    table.insert(themes.utility[theme][property], instance)
    instance[property] = themes.preset[theme]
end

function Legacy:RefreshTheme(theme, color3)
    themes.preset[theme] = color3
    for property, instances in themes.utility[theme] do
        for _, object in instances do
            object[property] = color3
        end
    end
end

function Legacy:GetConfig()
    local g = {}
    for Idx, Value in pairs(Flags) do
        if typeof(Value) == "Color3" then
            g[Idx] = "__COL3:" .. tostring(Value)
        elseif typeof(Value) == "EnumItem" then
            g[Idx] = "__ENUM:" .. tostring(Value)
        else
            g[Idx] = Value
        end
    end
    return HttpService:JSONEncode(g)
end

function Legacy:LoadConfig(JSON)
    local g = HttpService:JSONDecode(JSON)
    for Idx, Value in pairs(g) do
        if Idx == "config_Name_list" or Idx == "config_Name_text" then continue end
        local Function = ConfigFlags[Idx]
        if Function then
            local decoded = Value
            if type(Value) == "string" then
                if Value:find("__COL3:") then
                    local r, g, b = Value:gsub("__COL3:", ""):match("([^,]+),%s*([^,]+),%s*([^,]+)")
                    if r and g and b then decoded = Color3.new(tonumber(r), tonumber(g), tonumber(b)) end
                elseif Value:find("__ENUM:") then
                    local enumStr = Value:gsub("__ENUM:", "")
                    local enumParent, enumName = enumStr:match("Enum%.([^%.]+)%.(.+)")
                    if enumParent and enumName then
                        pcall(function() decoded = Enum[enumParent][enumName] end)
                    end
                end
            end
            Function(decoded)
        end
    end
end

local ConfigHolder;
function Legacy:UpdateConfigList()
    if not ConfigHolder then return end
    local List = {}
    pcall(function()
        if not isfolder("Legacy") then makefolder("Legacy") end
        if not isfolder("Legacy/configs") then makefolder("Legacy/configs") end
        for _, file in pairs(listfiles("Legacy/configs")) do
            local Name = file:gsub("Legacy/configs\\", ""):gsub(".cfg", ""):gsub("Legacy\\configs\\", "")
            table.insert(List, Name)
        end
    end)
    ConfigHolder.RefreshOptions(List)
end

function Legacy:Configs(window)
    local Tab = window:Tab({ Name = "Settings" })
    local Section = Tab:Section({ Name = "Configuration", Side = "Left" })

    ConfigHolder = Section:Dropdown({
        Name = "Configs",
        Options = {},
        Callback = function(option)
            Flags["config_Name_text"] = option
            -- Update any textbox if necessary, but here we just store the flag
        end,
        Flag = "config_Name_list"
    })

    Legacy:UpdateConfigList()

    Section:Textbox({
        Name = "Config Name:",
        Flag = "config_Name_text",
        Default = ""
    })

    Section:Button({
        Name = "Save Config",
        Callback = function()
            local name = Flags["config_Name_text"]
            if not name or name == "" then return end
            pcall(function()
                writefile("Legacy/configs/" .. name .. ".cfg", Legacy:GetConfig())
                Legacy:UpdateConfigList()
            end)
        end
    })

    Section:Button({
        Name = "Load Config",
        Callback = function()
            local name = Flags["config_Name_text"]
            if not name or name == "" then return end
            pcall(function()
                Legacy:LoadConfig(readfile("Legacy/configs/" .. name .. ".cfg"))
            end)
        end
    })

    Section:Button({
        Name = "Delete Config",
        Callback = function()
            local name = Flags["config_Name_text"]
            if not name or name == "" then return end
            pcall(function()
                delfile("Legacy/configs/" .. name .. ".cfg")
                Legacy:UpdateConfigList()
            end)
        end
    })

    local ThemeSection = Tab:Section({ Name = "Theme Settings", Side = "Right" })
    
    ThemeSection:Button({
        Name = "Refresh Config List",
        Callback = function()
            Legacy:UpdateConfigList()
        end
    })

    ThemeSection:Label({ Name = "Accent Color" }):Colorpicker({
        Default = themes.preset.accent,
        Callback = function(color)
            Legacy:RefreshTheme("accent", color)
        end
    })
    
    ThemeSection:Label({ Name = "Background Color" }):Colorpicker({
        Default = themes.preset.background,
        Callback = function(color)
            Legacy:RefreshTheme("background", color)
        end
    })

    local ServerSection = Tab:Section({ Name = "Server Tools", Side = "Right" })
    ServerSection:Button({
        Name = "Rejoin Server",
        Callback = function()
            game:GetService("TeleportService"):Teleport(game.PlaceId, lp)
        end
    })
    
    ServerSection:Button({
        Name = "Server Hop",
        Callback = function()
            local Http = game:GetService("HttpService")
            local TPS = game:GetService("TeleportService")
            local Api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
            local servers = {}
            local function GetServers(cursor)
                local url = Api .. (cursor and "&cursor=" .. cursor or "")
                local data = Http:JSONDecode(game:HttpGet(url))
                if data and data.data then
                    for _, s in pairs(data.data) do
                        if s.playing < s.maxPlayers and s.id ~= game.JobId then
                            table.insert(servers, s.id)
                        end
                    end
                    if data.nextPageCursor and #servers < 10 then GetServers(data.nextPageCursor) end
                end
            end
            GetServers()
            if #servers > 0 then TPS:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], lp) end
        end
    })
end

function Legacy:Window(properties)
    local Cfg = {
        Title = properties.Title or "LEGACY", 
        Subtitle = properties.Subtitle or ".XYZ",
        Size = properties.Size or dim2(0, 680, 0, 460), 
        TabInfo = nil, Items = {}, Tweening = false, IsSwitchingTab = false;
    }

    if Legacy.Gui then Legacy.Gui:Destroy() end

    Legacy.Gui = Legacy:Create("ScreenGui", { Parent = CoreGui, Name = "LegacyUI", Enabled = true, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    
    local Items = Cfg.Items
    local uiVisible = true

    Items.Wrapper = Legacy:Create("Frame", {
        Parent = Legacy.Gui, Position = dim2(0.5, -Cfg.Size.X.Offset / 2, 0.5, -Cfg.Size.Y.Offset / 2),
        Size = Cfg.Size, BackgroundTransparency = 1, BorderSizePixel = 0
    })
    
    -- Main Window
    Items.Window = Legacy:Create("Frame", {
        Parent = Items.Wrapper, Position = dim2(0, 0, 0, 0), Size = dim2(1, 0, 1, 0),
        BackgroundColor3 = themes.preset.background, BorderSizePixel = 0, ZIndex = 1
    })
    Legacy:Themify(Items.Window, "background", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Window, CornerRadius = dim(0, 16) })
    
    local MainStroke = Legacy:Create("UIStroke", { Parent = Items.Window, Color = themes.preset.outline, Thickness = 1.5 })
    Legacy:Themify(MainStroke, "outline", "Color")

    -- [NEW]: Header at the top containing Title and Tabs
    Items.Header = Legacy:Create("Frame", { 
        Parent = Items.Window, Position = dim2(0, 0, 0, 0), Size = dim2(1, 0, 0, 65), 
        BackgroundColor3 = themes.preset.section, ZIndex = 2 
    })
    Legacy:Themify(Items.Header, "section", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Header, CornerRadius = dim(0, 16) })
    
    -- Decorative Separator
    local Separator = Legacy:Create("Frame", {
        Parent = Items.Header, Position = dim2(0, 0, 1, -1), Size = dim2(1, 0, 0, 1),
        BackgroundColor3 = themes.preset.outline, BorderSizePixel = 0, ZIndex = 3
    })
    Legacy:Themify(Separator, "outline", "BackgroundColor3")

    -- Title Section
    Items.TitleFrame = Legacy:Create("Frame", {
        Parent = Items.Header, Position = dim2(0, 18, 0, 10), Size = dim2(0, 150, 0, 45),
        BackgroundTransparency = 1, ZIndex = 4
    })
    
    Items.Title = Legacy:Create("TextLabel", {
        Parent = Items.TitleFrame, Text = Cfg.Title, TextColor3 = themes.preset.text,
        Size = dim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.ExtraBold), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4
    })
    Legacy:Themify(Items.Title, "text", "TextColor3")

    Items.Suffix = Legacy:Create("TextLabel", {
        Parent = Items.TitleFrame, Text = Cfg.Subtitle, TextColor3 = themes.preset.accent,
        Position = dim2(0, 0, 0, 0), Size = dim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4
    })
    Legacy:Themify(Items.Suffix, "accent", "TextColor3")
    
    Legacy:Create("UIListLayout", { Parent = Items.TitleFrame, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = dim(0, 4) })

    -- Horizontal Tab Holder
    Items.TabContainer = Legacy:Create("Frame", {
        Parent = Items.Header, Position = dim2(0, 180, 0, 0), Size = dim2(1, -220, 1, 0),
        BackgroundTransparency = 1, ZIndex = 5
    })
    
    Items.TabHolder = Legacy:Create("ScrollingFrame", {
        Parent = Items.TabContainer, Size = dim2(1, 0, 1, 0), CanvasSize = dim2(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, 
        BackgroundTransparency = 1, ScrollBarThickness = 0, ZIndex = 6
    })
    Legacy:Create("UIListLayout", { 
        Parent = Items.TabHolder, FillDirection = Enum.FillDirection.Horizontal, 
        HorizontalAlignment = Enum.HorizontalAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = dim(0, 25) 
    })
    Legacy:Create("UIPadding", { Parent = Items.TabHolder, PaddingLeft = dim(0, 10), PaddingRight = dim(0, 10) })

    -- Container for pages
    Items.PageHolder = Legacy:Create("Frame", { 
        Parent = Items.Window, Position = dim2(0, 0, 0, 65), Size = dim2(1, 0, 1, -65), 
        BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 1
    })

    -- Dragging Logic
    local Dragging, DragInput, DragStart, StartPos
    Items.Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Dragging = true; DragStart = input.Position; StartPos = Items.Wrapper.Position
        end
    end)
    Items.Header.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then Dragging = false end
    end)
    InputService.InputChanged:Connect(function(input)
        if Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - DragStart
            Items.Wrapper.Position = dim2(StartPos.X.Scale, StartPos.X.Offset + delta.X, StartPos.Y.Scale, StartPos.Y.Offset + delta.Y)
        end
    end)

    function Cfg.ToggleMenu(bool)
        if bool == nil then uiVisible = not uiVisible else uiVisible = bool end
        Items.Wrapper.Visible = uiVisible
    end

    return setmetatable(Cfg, Legacy)
end

function Legacy:Tab(properties)
    local Cfg = { 
        Name = properties.Name or "Tab", 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Button = Legacy:Create("TextButton", { 
        Parent = self.Items.TabHolder, Size = dim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1, Text = Cfg.Name:upper(), TextColor3 = themes.preset.tab_inactive, 
        TextSize = 13, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), ZIndex = 7
    })
    Legacy:Themify(Items.Button, "tab_inactive", "TextColor3")

    Items.Indicator = Legacy:Create("Frame", {
        Parent = Items.Button, AnchorPoint = vec2(0.5, 1), Position = dim2(0.5, 0, 1, -12),
        Size = dim2(0, 0, 0, 2), BackgroundColor3 = themes.preset.accent, BorderSizePixel = 0, ZIndex = 8
    })
    Legacy:Themify(Items.Indicator, "accent", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Indicator, CornerRadius = dim(1, 0) })

    Items.Pages = Legacy:Create("Frame", { Parent = self.Items.PageHolder, Size = dim2(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false })
    
    local ScrollLeft = Legacy:Create("ScrollingFrame", { 
        Parent = Items.Pages, Position = dim2(0, 18, 0, 18), Size = dim2(0.5, -25, 1, -36), BackgroundTransparency = 1, 
        ScrollBarThickness = 0, CanvasSize = dim2(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    Legacy:Create("UIListLayout", { Parent = ScrollLeft, Padding = dim(0, 15) })
    
    local ScrollRight = Legacy:Create("ScrollingFrame", { 
        Parent = Items.Pages, Position = dim2(0.5, 7, 0, 18), Size = dim2(0.5, -25, 1, -36), BackgroundTransparency = 1, 
        ScrollBarThickness = 0, CanvasSize = dim2(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    Legacy:Create("UIListLayout", { Parent = ScrollRight, Padding = dim(0, 15) })

    Items.Left = ScrollLeft
    Items.Right = ScrollRight

    function Cfg.OpenTab()
        if self.IsSwitchingTab or self.TabInfo == Cfg.Items then return end
        local oldTab = self.TabInfo
        self.IsSwitchingTab = true
        self.TabInfo = Cfg.Items

        -- Deactivate old tab
        if oldTab then
            Legacy:Tween(oldTab.Button, {TextColor3 = themes.preset.tab_inactive})
            Legacy:Tween(oldTab.Indicator, {Size = dim2(0, 0, 0, 2)})
            oldTab.Pages.Visible = false
        end

        -- Activate new tab
        Legacy:Tween(Items.Button, {TextColor3 = themes.preset.accent})
        Legacy:Tween(Items.Indicator, {Size = dim2(1, 0, 0, 2)})
        Items.Pages.Visible = true
        
        self.IsSwitchingTab = false
    end

    Items.Button.MouseButton1Click:Connect(Cfg.OpenTab)
    if not self.TabInfo then Cfg.OpenTab() end
    
    return setmetatable(Cfg, Legacy)
end

-- [Section] - NEW STYLE (Accent strip and glow)
function Legacy:Section(properties)
    local Cfg = { 
        Name = properties.Name or "Section", 
        Side = properties.Side or "Left", 
        Items = {} 
    }
    Cfg.Side = (Cfg.Side:lower() == "right") and "Right" or "Left"
    local Items = Cfg.Items

    Items.Section = Legacy:Create("Frame", { 
        Parent = self.Items[Cfg.Side], Size = dim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, 
        BackgroundColor3 = themes.preset.section, BorderSizePixel = 0
    })
    Legacy:Themify(Items.Section, "section", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Section, CornerRadius = dim(0, 12) })
    
    local Stroke = Legacy:Create("UIStroke", { Parent = Items.Section, Color = themes.preset.outline, Thickness = 1 })
    Legacy:Themify(Stroke, "outline", "Color")

    -- Accent Strip
    local Strip = Legacy:Create("Frame", {
        Parent = Items.Section, Position = dim2(0, 0, 0, 14), Size = dim2(0, 3, 0, 14),
        BackgroundColor3 = themes.preset.accent, BorderSizePixel = 0
    })
    Legacy:Themify(Strip, "accent", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Strip, CornerRadius = dim(1, 0) })

    Items.Title = Legacy:Create("TextLabel", { 
        Parent = Items.Section, Position = dim2(0, 12, 0, 10), Size = dim2(1, -24, 0, 22), 
        BackgroundTransparency = 1, Text = Cfg.Name:upper(), TextColor3 = themes.preset.text, 
        FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.ExtraBold), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left 
    })
    Legacy:Themify(Items.Title, "text", "TextColor3")

    Items.Container = Legacy:Create("Frame", { 
        Parent = Items.Section, Position = dim2(0, 0, 0, 38), Size = dim2(1, 0, 0, 0), 
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 
    })
    Legacy:Create("UIListLayout", { Parent = Items.Container, Padding = dim(0, 6) })
    Legacy:Create("UIPadding", { Parent = Items.Container, PaddingBottom = dim(0, 14), PaddingLeft = dim(0, 12), PaddingRight = dim(0, 12) })

    return setmetatable(Cfg, Legacy)
end

-- [Label]
function Legacy:Label(properties)
    local Cfg = { 
        Name = properties.Name or "Label", 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Label = Legacy:Create("Frame", {
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 24), BackgroundTransparency = 1
    })
    
    Items.Title = Legacy:Create("TextLabel", {
        Parent = Items.Label, Size = dim2(1, 0, 1, 0), BackgroundTransparency = 1,
        Text = Cfg.Name, TextColor3 = themes.preset.text, TextSize = 12,
        FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium), TextXAlignment = Enum.TextXAlignment.Left
    })
    Legacy:Themify(Items.Title, "text", "TextColor3")

    Items.Container = Legacy:Create("Frame", {
        Parent = Items.Label, AnchorPoint = vec2(1, 0.5), Position = dim2(1, 0, 0.5, 0),
        Size = dim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1
    })
    Legacy:Create("UIListLayout", { Parent = Items.Container, FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = dim(0, 5) })

    Cfg.Items = { Container = Items.Container } -- For sub-elements like Colorpicker

    return setmetatable(Cfg, Legacy)
end

-- [Colorpicker] - Simple Emerald Style
function Legacy:Colorpicker(properties)
    local Cfg = {
        Name = properties.Name or "Colorpicker",
        Default = properties.Default or properties.Color or rgb(255, 255, 255),
        Flag = properties.Flag,
        Callback = properties.Callback or function() end,
        Items = {}
    }
    local Items = Cfg.Items

    Items.Button = Legacy:Create("TextButton", {
        Parent = self.Items.Container, Size = dim2(0, 40, 0, 20),
        BackgroundColor3 = Cfg.Default, BorderSizePixel = 0, Text = ""
    })
    Legacy:Create("UICorner", { Parent = Items.Button, CornerRadius = dim(0, 4) })
    
    local ColorStroke = Legacy:Create("UIStroke", { Parent = Items.Button, Color = themes.preset.outline, Thickness = 1 })
    Legacy:Themify(ColorStroke, "outline", "Color")

    local State = Cfg.Default
    function Cfg.set(color)
        State = color
        Items.Button.BackgroundColor3 = color
        if Cfg.Flag then Flags[Cfg.Flag] = color end
        Cfg.Callback(color)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = Cfg.set end

    Items.Button.MouseButton1Click:Connect(function()
        local colors = {themes.preset.accent, rgb(255, 50, 50), rgb(50, 150, 255), rgb(255, 255, 255)}
        local idx = 1
        for i, c in ipairs(colors) do if c == State then idx = i break end end
        Cfg.set(colors[idx % #colors + 1])
    end)

    Cfg.set(Cfg.Default)
    return setmetatable(Cfg, Legacy)
end

function Legacy:Keybind(properties)
    local Cfg = {
        Name = properties.Name or "Keybind",
        Flag = properties.Flag,
        Default = properties.Default or Enum.KeyCode.E,
        Mode = properties.Mode or "Toggle", -- Toggle, Hold, Always
        Callback = properties.Callback or function() end,
        Items = {}, Binding = false, Active = false
    }
    local Items = Cfg.Items

    local HumanizedNames = {
        [Enum.KeyCode.LeftShift] = "LSHIFT", [Enum.KeyCode.RightShift] = "RSHIFT", [Enum.KeyCode.LeftControl] = "LCTRL", [Enum.KeyCode.RightControl] = "RCTRL", [Enum.KeyCode.LeftAlt] = "LALT", [Enum.KeyCode.RightAlt] = "RALT", [Enum.KeyCode.CapsLock] = "CAPS", [Enum.KeyCode.MouseButton1] = "MB1", [Enum.KeyCode.MouseButton2] = "MB2"
    }

    Items.Button = Legacy:Create("TextButton", {
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 32),
        BackgroundColor3 = themes.preset.element, Text = "", AutoButtonColor = false
    })
    Legacy:Themify(Items.Button, "element", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Button, CornerRadius = dim(0, 8) })

    Items.Title = Legacy:Create("TextLabel", {
        Parent = Items.Button, Position = dim2(0, 12, 0, 0), Size = dim2(1, -60, 1, 0),
        BackgroundTransparency = 1, Text = Cfg.Name, TextColor3 = themes.preset.subtext,
        TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left
    })
    Legacy:Themify(Items.Title, "subtext", "TextColor3")

    Items.KeyLabel = Legacy:Create("TextLabel", {
        Parent = Items.Button, AnchorPoint = vec2(1, 0.5), Position = dim2(1, -10, 0.5, 0),
        Size = dim2(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
        Text = "[ " .. (HumanizedNames[Cfg.Default] or Cfg.Default.Name) .. " ]", TextColor3 = themes.preset.accent,
        TextSize = 11, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), TextXAlignment = Enum.TextXAlignment.Right
    })
    Legacy:Themify(Items.KeyLabel, "accent", "TextColor3")

    local function set(key)
        Cfg.Default = key
        local name = HumanizedNames[key] or (key.Name)
        Items.KeyLabel.Text = "[ " .. name .. " ]"
        if Cfg.Flag then Flags[Cfg.Flag] = key end
        Cfg.Callback(key)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = set end

    Items.Button.MouseButton1Click:Connect(function()
        if Cfg.Binding then return end
        Cfg.Binding = true
        Items.KeyLabel.Text = "[ ... ]"
        
        local connection;
        connection = InputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Escape then
                connection:Disconnect()
                set(input.KeyCode)
                task.wait()
                Cfg.Binding = false
            elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                connection:Disconnect()
                set(input.UserInputType)
                task.wait()
                Cfg.Binding = false
            end
        end)
    end)

    set(Cfg.Default)
    return setmetatable(Cfg, Legacy)
end

function Legacy:Toggle(properties)
    local Cfg = { 
        Name = properties.Name or "Toggle", 
        Flag = properties.Flag, 
        Default = properties.Default or false, 
        Callback = properties.Callback or function() end, 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Button = Legacy:Create("TextButton", { 
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 32), 
        BackgroundColor3 = themes.preset.element, Text = "", AutoButtonColor = false
    })
    Legacy:Themify(Items.Button, "element", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Button, CornerRadius = dim(0, 8) })

    Items.Title = Legacy:Create("TextLabel", { 
        Parent = Items.Button, Position = dim2(0, 12, 0, 0), Size = dim2(1, -60, 1, 0), 
        BackgroundTransparency = 1, Text = Cfg.Name, TextColor3 = themes.preset.subtext, 
        TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left 
    })
    Legacy:Themify(Items.Title, "subtext", "TextColor3")

    Items.IndicatorBound = Legacy:Create("Frame", {
        Parent = Items.Button, AnchorPoint = vec2(1, 0.5), Position = dim2(1, -10, 0.5, 0),
        Size = dim2(0, 16, 0, 16), BackgroundTransparency = 1
    })
    
    Items.Indicator = Legacy:Create("TextLabel", {
        Parent = Items.IndicatorBound, AnchorPoint = vec2(0.5, 0.5), Position = dim2(0.5, 0, 0.5, 0),
        Size = dim2(1, 0, 1, 0), BackgroundTransparency = 1, Text = "OFF", TextColor3 = themes.preset.outline,
        TextSize = 11, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), TextXAlignment = Enum.TextXAlignment.Right
    })
    Legacy:Themify(Items.Indicator, "outline", "TextColor3")

    local State = false
    function Cfg.set(bool)
        State = bool
        Legacy:Tween(Items.Indicator, {
            TextColor3 = State and themes.preset.accent or themes.preset.outline,
        })
        Items.Indicator.Text = State and "ON" or "OFF"
        Legacy:Tween(Items.Title, {TextColor3 = State and themes.preset.text or themes.preset.subtext})
        
        if Cfg.Flag then Flags[Cfg.Flag] = State end
        Cfg.Callback(State)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = Cfg.set end

    Items.Button.MouseButton1Click:Connect(function() Cfg.set(not State) end)
    Cfg.set(Cfg.Default)
    
    return setmetatable(Cfg, Legacy)
end

-- [Button] - NEW STYLE (Hover Glow)
function Legacy:Button(properties)
    local Cfg = { 
        Name = properties.Name or "Button", 
        Callback = properties.Callback or function() end, 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Button = Legacy:Create("TextButton", { 
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 32), BackgroundColor3 = themes.preset.element, 
        Text = Cfg.Name, TextColor3 = themes.preset.text, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), AutoButtonColor = false 
    })
    Legacy:Themify(Items.Button, "element", "BackgroundColor3")
    Legacy:Themify(Items.Button, "text", "TextColor3")
    Legacy:Create("UICorner", { Parent = Items.Button, CornerRadius = dim(0, 8) })
    
    local BStroke = Legacy:Create("UIStroke", { Parent = Items.Button, Color = themes.preset.outline, Thickness = 1 })
    Legacy:Themify(BStroke, "outline", "Color")

    Items.Button.MouseEnter:Connect(function()
        Legacy:Tween(BStroke, {Color = themes.preset.accent})
    end)
    Items.Button.MouseLeave:Connect(function()
        Legacy:Tween(BStroke, {Color = themes.preset.outline})
    end)

    Items.Button.MouseButton1Click:Connect(function()
        Legacy:Tween(Items.Button, {BackgroundColor3 = themes.preset.accent, TextColor3 = rgb(0,0,0)}, TweenInfo.new(0.1))
        task.wait(0.1)
        Legacy:Tween(Items.Button, {BackgroundColor3 = themes.preset.element, TextColor3 = themes.preset.text}, TweenInfo.new(0.2))
        Cfg.Callback()
    end)
    return setmetatable(Cfg, Legacy)
end

-- [Slider] - NEW STYLE (Thin track, circular knob)
function Legacy:Slider(properties)
    local Cfg = { 
        Name = properties.Name or "Slider", 
        Min = properties.Min or 0, 
        Max = properties.Max or 100, 
        Default = properties.Default or 0, 
        Increment = properties.Increment or 1, 
        Suffix = properties.Suffix or "", 
        Flag = properties.Flag,
        Callback = properties.Callback or function() end, 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Container = Legacy:Create("Frame", { Parent = self.Items.Container, Size = dim2(1, 0, 0, 48), BackgroundTransparency = 1 })
    
    Items.Title = Legacy:Create("TextLabel", { Parent = Items.Container, Size = dim2(1, 0, 0, 20), BackgroundTransparency = 1, Text = Cfg.Name, TextColor3 = themes.preset.subtext, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold), TextXAlignment = Enum.TextXAlignment.Left })
    Legacy:Themify(Items.Title, "subtext", "TextColor3")

    Items.Val = Legacy:Create("TextLabel", { Parent = Items.Container, Size = dim2(1, 0, 0, 20), BackgroundTransparency = 1, Text = tostring(Cfg.Default)..Cfg.Suffix, TextColor3 = themes.preset.accent, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), TextXAlignment = Enum.TextXAlignment.Right })
    Legacy:Themify(Items.Val, "accent", "TextColor3")

    Items.Track = Legacy:Create("TextButton", { Parent = Items.Container, Position = dim2(0, 0, 0, 30), Size = dim2(1, 0, 0, 4), BackgroundColor3 = themes.preset.element, Text = "", AutoButtonColor = false })
    Legacy:Themify(Items.Track, "element", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Track, CornerRadius = dim(1, 0) })
    
    Items.Fill = Legacy:Create("Frame", { Parent = Items.Track, Size = dim2(0, 0, 1, 0), BackgroundColor3 = themes.preset.accent })
    Legacy:Themify(Items.Fill, "accent", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Fill, CornerRadius = dim(1, 0) })
    
    Items.Knob = Legacy:Create("Frame", {Parent = Items.Fill, AnchorPoint = vec2(0.5, 0.5), Position = dim2(1, 0, 0.5, 0), Size = dim2(0, 12, 0, 12), BackgroundColor3 = themes.preset.text})
    Legacy:Themify(Items.Knob, "text", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Knob, CornerRadius = dim(1, 0) })
    
    local Value = Cfg.Default
    function Cfg.set(val)
        Value = math.clamp(math.round(val / Cfg.Increment) * Cfg.Increment, Cfg.Min, Cfg.Max)
        Items.Val.Text = tostring(Value) .. Cfg.Suffix
        Legacy:Tween(Items.Fill, {Size = dim2((Value - Cfg.Min) / (Cfg.Max - Cfg.Min), 0, 1, 0)})
        
        if Cfg.Flag then Flags[Cfg.Flag] = Value end
        Cfg.Callback(Value)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = Cfg.set end

    local Dragging = false
    Items.Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then Dragging = true; Cfg.set(Cfg.Min + (Cfg.Max - Cfg.Min) * math.clamp((input.Position.X - Items.Track.AbsolutePosition.X) / Items.Track.AbsoluteSize.X, 0, 1)) end
    end)
    InputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then Dragging = false end
    end)
    InputService.InputChanged:Connect(function(input)
        if Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            Cfg.set(Cfg.Min + (Cfg.Max - Cfg.Min) * math.clamp((input.Position.X - Items.Track.AbsolutePosition.X) / Items.Track.AbsoluteSize.X, 0, 1))
        end
    end)

    Cfg.set(Cfg.Default)
    return setmetatable(Cfg, Legacy)
end

-- [Dropdown] - NEW STYLE (Smooth expander)
function Legacy:Dropdown(properties)
    local Cfg = { 
        Name = properties.Name or "Dropdown", 
        Options = properties.Options or {}, 
        Default = properties.Default, 
        Flag = properties.Flag,
        Callback = properties.Callback or function() end, 
        Items = {} 
    }
    local Items = Cfg.Items
    
    Items.Button = Legacy:Create("TextButton", { 
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 32), BackgroundColor3 = themes.preset.element, 
        Text = "", AutoButtonColor = false 
    })
    Legacy:Themify(Items.Button, "element", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Button, CornerRadius = dim(0, 8) })

    Items.Title = Legacy:Create("TextLabel", { Parent = Items.Button, Position = dim2(0, 12, 0, 0), Size = dim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = Cfg.Name, TextColor3 = themes.preset.subtext, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium), TextXAlignment = Enum.TextXAlignment.Left })
    Legacy:Themify(Items.Title, "subtext", "TextColor3")

    Items.Selected = Legacy:Create("TextLabel", { Parent = Items.Button, Position = dim2(0, 12, 0, 0), Size = dim2(1, -40, 1, 0), BackgroundTransparency = 1, Text = Cfg.Default or "...", TextColor3 = themes.preset.text, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Bold), TextXAlignment = Enum.TextXAlignment.Right })
    Legacy:Themify(Items.Selected, "text", "TextColor3")
    
    Items.Icon = Legacy:Create("ImageLabel", { Parent = Items.Button, Position = dim2(1, -22, 0.5, 0), AnchorPoint = vec2(0, 0.5), Size = dim2(0, 14, 0, 14), BackgroundTransparency = 1, Image = "rbxassetid://10723415903", ImageColor3 = themes.preset.subtext, Rotation = 0 })

    Items.DropFrame = Legacy:Create("Frame", { 
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 0), BackgroundColor3 = themes.preset.section, 
        Visible = false, ClipsDescendants = true, ZIndex = 200
    })
    Legacy:Themify(Items.DropFrame, "section", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.DropFrame, CornerRadius = dim(0, 8) })
    Legacy:Create("UIListLayout", { Parent = Items.DropFrame, Padding = dim(0, 4) })
    Legacy:Create("UIPadding", { Parent = Items.DropFrame, PaddingTop = dim(0, 4), PaddingBottom = dim(0, 4) })

    local Open = false
    function Cfg.set(val)
        Items.Selected.Text = tostring(val)
        if Cfg.Flag then Flags[Cfg.Flag] = val end
        Cfg.Callback(val)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = Cfg.set end

    local function Toggle()
        Open = not Open
        Legacy:Tween(Items.Icon, {Rotation = Open and 180 or 0})
        Items.DropFrame.Visible = true
        local targetSize = Open and dim2(1, 0, 0, #Cfg.Options * 28 + 8) or dim2(1, 0, 0, 0)
        local tw = Legacy:Tween(Items.DropFrame, {Size = targetSize})
        tw.Completed:Connect(function() if not Open then Items.DropFrame.Visible = false end end)
    end

    Items.Button.MouseButton1Click:Connect(Toggle)

    function Cfg.RefreshOptions(options)
        for _, child in pairs(Items.DropFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        Cfg.Options = options
        for _, opt in options do
            local OptBtn = Legacy:Create("TextButton", {
                Parent = Items.DropFrame, Size = dim2(1, 0, 0, 28), BackgroundTransparency = 1,
                Text = opt, TextColor3 = themes.preset.subtext, TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium)
            })
            OptBtn.MouseButton1Click:Connect(function()
                Cfg.set(opt)
                Toggle()
            end)
        end
    end

    Cfg.RefreshOptions(Cfg.Options)
    Cfg.set(Cfg.Default or Cfg.Options[1] or "...")

    return setmetatable(Cfg, Legacy)
end

-- [Textbox] - NEW STYLE (Neon glow underline on focus)
function Legacy:Textbox(properties)
    local Cfg = { 
        Name = properties.Name or "Textbox", 
        Placeholder = properties.Placeholder or "Enter...", 
        Default = properties.Default or "", 
        Flag = properties.Flag,
        Callback = properties.Callback or function() end, 
        Items = {} 
    }
    local Items = Cfg.Items

    Items.Container = Legacy:Create("Frame", { 
        Parent = self.Items.Container, Size = dim2(1, 0, 0, 40), BackgroundColor3 = themes.preset.element 
    })
    Legacy:Themify(Items.Container, "element", "BackgroundColor3")
    Legacy:Create("UICorner", { Parent = Items.Container, CornerRadius = dim(0, 8) })

    Items.Input = Legacy:Create("TextBox", { 
        Parent = Items.Container, Position = dim2(0, 12, 0, 0), Size = dim2(1, -24, 1, 0), BackgroundTransparency = 1, 
        Text = Cfg.Default, PlaceholderText = Cfg.Placeholder, TextColor3 = themes.preset.text, PlaceholderColor3 = themes.preset.subtext, 
        TextSize = 12, FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.Medium), TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false 
    })
    
    local Underline = Legacy:Create("Frame", {
        Parent = Items.Container, AnchorPoint = vec2(0.5, 1), Position = dim2(0.5, 0, 1, 0),
        Size = dim2(0, 0, 0, 2), BackgroundColor3 = themes.preset.accent, BorderSizePixel = 0
    })
    Legacy:Themify(Underline, "accent", "BackgroundColor3")

    function Cfg.set(val)
        Items.Input.Text = val
        if Cfg.Flag then Flags[Cfg.Flag] = val end
        Cfg.Callback(val)
    end

    if Cfg.Flag then ConfigFlags[Cfg.Flag] = Cfg.set end

    Items.Input.Focused:Connect(function()
        Legacy:Tween(Underline, {Size = dim2(1, 0, 0, 2)})
    end)
    Items.Input.FocusLost:Connect(function()
        Legacy:Tween(Underline, {Size = dim2(0, 0, 0, 2)})
        Cfg.set(Items.Input.Text)
    end)

    Cfg.set(Cfg.Default)
    return setmetatable(Cfg, Legacy)
end

return Legacy
