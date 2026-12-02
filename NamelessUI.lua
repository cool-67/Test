--[[
    Nameless UI v1.4.1
    Lightweight Roblox Luau UI Library

    Features:
    - Responsive window sizing
    - Lucide icons
    - Tabs and sections
    - Labels and buttons
    - Image buttons and image labels
    - Toggles and sliders
    - Searchable dropdowns
    - Multi-dropdowns
    - Inputs and keybinds
    - Notifications and themes
    - Minimize / restore
    - Close confirmation
    - Profile panel (headshot + welcome text) with settings cog
    - Settings screen (show player name, theme color)
    - Saved data via writefile (NamelessUILib/Global/Data.json)
    - CoreGui in executors, PlayerGui in normal games / Studio
    - Viewport frames (spinning 3D model previews)
    - Smooth animations everywhere
    - UI sounds (mutable in settings)
    - Themes with matching background tints
    - window.Loaded / window.Destroyed signals
    - Floating drag bar (bottom / left / right / top)
    - Hub-titled minimize button
    - Brand badge, page headers, soft shadow, Inter font

    Executor loader:
    local Nameless = loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/cool-67/Test/refs/heads/main/TestThingy"
    ))()
]]

local Nameless = {}
Nameless.__index = Nameless
Nameless.Version = "1.4.1"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")

--// Environment detection
local IS_EXECUTOR = typeof(identifyexecutor) == "function"
    or typeof(getexecutorname) == "function"
    or typeof(getgenv) == "function"

local CAN_SAVE = typeof(writefile) == "function"
    and typeof(readfile) == "function"
    and typeof(isfile) == "function"
    and typeof(isfolder) == "function"
    and typeof(makefolder) == "function"

local DEFAULT_THEME = {
    Background = Color3.fromRGB(16, 17, 24),
    Surface = Color3.fromRGB(23, 25, 34),
    SurfaceHover = Color3.fromRGB(31, 34, 46),
    Sidebar = Color3.fromRGB(19, 20, 29),
    Accent = Color3.fromRGB(139, 92, 246),
    AccentSecondary = Color3.fromRGB(59, 130, 246),
    Text = Color3.fromRGB(242, 243, 248),
    Muted = Color3.fromRGB(151, 155, 170),
    Border = Color3.fromRGB(48, 51, 65),
    Success = Color3.fromRGB(74, 222, 128),
    Danger = Color3.fromRGB(248, 113, 113),
}

--// Accent color presets (Purple is the default)
local THEME_ORDER = { "Purple", "Red", "Blue", "Green", "Orange", "Pink", "Cyan" }

local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function makePreset(accent, background, surface, hover, sidebar, border)
    return {
        Accent = accent,
        Background = background,
        Surface = surface,
        SurfaceHover = hover,
        Sidebar = sidebar,
        Border = border,
    }
end

-- Each theme changes the accent AND the faint tint of the dark backgrounds
local THEME_PRESETS = {
    Purple = makePreset(rgb(139, 92, 246), rgb(16, 17, 24), rgb(23, 25, 34), rgb(31, 34, 46), rgb(19, 20, 29), rgb(48, 51, 65)),
    Red = makePreset(rgb(239, 68, 68), rgb(24, 17, 16), rgb(33, 24, 23), rgb(44, 32, 31), rgb(28, 20, 19), rgb(68, 48, 46)),
    Blue = makePreset(rgb(59, 130, 246), rgb(14, 17, 26), rgb(20, 25, 37), rgb(28, 35, 51), rgb(17, 21, 31), rgb(42, 52, 75)),
    Green = makePreset(rgb(34, 197, 94), rgb(15, 22, 18), rgb(21, 31, 25), rgb(29, 42, 34), rgb(18, 26, 21), rgb(45, 66, 52)),
    Orange = makePreset(rgb(249, 115, 22), rgb(25, 19, 14), rgb(34, 27, 20), rgb(45, 36, 27), rgb(29, 22, 16), rgb(70, 55, 40)),
    Pink = makePreset(rgb(236, 72, 153), rgb(24, 16, 21), rgb(33, 23, 29), rgb(44, 31, 39), rgb(28, 19, 25), rgb(68, 47, 60)),
    Cyan = makePreset(rgb(6, 182, 212), rgb(13, 21, 24), rgb(19, 30, 34), rgb(27, 41, 46), rgb(16, 25, 29), rgb(40, 63, 70)),
}

--// Sounds (all uploaded by Roblox). Full list: github.com/cool-67/Sounds
local SOUNDS_URL = "https://raw.githubusercontent.com/cool-67/Sounds/refs/heads/main/IDs"

local SOUND_DEFAULTS = {
    Click = "rbxassetid://17208396156",         -- Roblox GUI - Select
    ToggleOn = "rbxassetid://78829998807928",   -- PV_Unmute
    ToggleOff = "rbxassetid://132670558920386", -- PV_Mute
    Tab = "rbxassetid://17208408337",           -- Roblox GUI - Tab
    Tick = "rbxassetid://17208339919",          -- Roblox GUI - Hover 01
    DropdownOpen = "rbxassetid://10128766965",  -- RBLX UI Swipe (SFX)
    DropdownClose = "rbxassetid://17208186900", -- Roblox GUI - Back
    Select = "rbxassetid://15675055424",        -- Roblox_UI_Cute_Pop
    Notify = "rbxassetid://17208361335",        -- Roblox GUI - Notification High
    WindowOpen = "rbxassetid://17208335138",    -- Roblox GUI - Hello
    Minimize = "rbxassetid://15675028888",      -- Roblox_UI_Whoosh_02
    Restore = "rbxassetid://15675024286",       -- Roblox_UI_Whoosh_01
    ConfirmOpen = "rbxassetid://17208353912",   -- Roblox GUI - Negative
    Cancel = "rbxassetid://17208186900",        -- Roblox GUI - Back
    Goodbye = "rbxassetid://15675081158",       -- Roblox_UI_Cute_Goodbye
    Settings = "rbxassetid://15675046931",      -- Roblox_UI_Sweep
    SettingsBack = "rbxassetid://17208186900",  -- Roblox GUI - Back
    Theme = "rbxassetid://17208204604",         -- Roblox GUI - Bubble
    KeybindSet = "rbxassetid://15675085146",    -- Roblox_UI_Indicator
    DragBar = "rbxassetid://15675032796",       -- Roblox_UI_Small_Click
}

local SOUND_VOLUMES = {
    Tick = 0.5,
    DragBar = 0.6,
}

--// Saved data (NamelessUILib/Global/Data.json)
local DATA_FOLDER = "NamelessUILib"
local GLOBAL_FOLDER = "NamelessUILib/Global"
local DATA_FILE = "NamelessUILib/Global/Data.json"

local Data = {
    HasLoaded = false,
    ShowPlayerName = true,
    Theme = "Purple",
    MuteSounds = false,
    WindowScale = 100,
}

local wasReturning = false

local function ensureFolders()
    if not CAN_SAVE then return end

    if not isfolder(DATA_FOLDER) then
        makefolder(DATA_FOLDER)
    end

    if not isfolder(GLOBAL_FOLDER) then
        makefolder(GLOBAL_FOLDER)
    end
end

local function saveData()
    if not CAN_SAVE then return end

    local success, err = pcall(function()
        ensureFolders()
        writefile(DATA_FILE, HttpService:JSONEncode(Data))
    end)

    if not success then
        warn("[Nameless UI] Could not save data: " .. tostring(err))
    end
end

local function loadData()
    if CAN_SAVE then
        pcall(function()
            if isfile(DATA_FILE) then
                local decoded = HttpService:JSONDecode(readfile(DATA_FILE))

                if typeof(decoded) == "table" then
                    for key, value in pairs(decoded) do
                        if Data[key] ~= nil and typeof(value) == typeof(Data[key]) then
                            Data[key] = value
                        end
                    end
                end
            end
        end)
    end

    if not THEME_PRESETS[Data.Theme] then
        Data.Theme = "Purple"
    end

    Data.WindowScale = math.clamp(Data.WindowScale, 50, 150)

    -- Was the library loaded before this run?
    wasReturning = Data.HasLoaded == true

    Data.HasLoaded = true
    saveData()

    for key, value in pairs(THEME_PRESETS[Data.Theme]) do
        DEFAULT_THEME[key] = value
    end
end

loadData()

Nameless.Data = Data

--// Lucide
local LUCIDE_URL =
    "https://cdn.jsdelivr.net/gh/Orvez83/IconFinder@main/Icons/Lucide.lua"

local LucideIcons = {}

local function loadLucide()
    local success, result = pcall(function()
        local source = game:HttpGet(LUCIDE_URL)
        local loader = loadstring(source)
        assert(loader, "Lucide source could not compile")
        return loader()
    end)

    if success and typeof(result) == "table" then
        LucideIcons = result
        print("[Nameless UI] Lucide icons loaded")
    else
        warn("[Nameless UI] Lucide loading failed: " .. tostring(result))
    end
end

loadLucide()

function Nameless:GetIcon(name)
    return LucideIcons[name]
end

function Nameless:GetIcons()
    return LucideIcons
end

--// Loads the full Roblox sound list (name -> rbxassetid) from GitHub
function Nameless:LoadSoundLibrary()
    if Nameless.SoundLibrary then
        return Nameless.SoundLibrary
    end

    local success, result = pcall(function()
        local loader = loadstring(game:HttpGet(SOUNDS_URL))
        assert(loader, "Sound list could not compile")
        return loader()
    end)

    if success and typeof(result) == "table" then
        Nameless.SoundLibrary = result
    else
        warn("[Nameless UI] Sound list loading failed: " .. tostring(result))
    end

    return Nameless.SoundLibrary
end

--// Utilities
local function make(className, properties, parent)
    local object = Instance.new(className)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, duration, properties, style, direction, delay)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.16,
            style or Enum.EasingStyle.Quart,
            direction or Enum.EasingDirection.Out,
            0,
            false,
            delay or 0
        ),
        properties
    )

    animation:Play()
    return animation
end

-- Squishy press effect (button should be center anchored)
local function pressable(button, strength)
    local scale = Instance.new("UIScale")
    scale.Parent = button

    local pressed = 1 - (strength or 0.04)

    local function release()
        tween(scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    button.MouseButton1Down:Connect(function()
        tween(scale, 0.1, { Scale = pressed }, Enum.EasingStyle.Quad)
    end)

    button.MouseButton1Up:Connect(release)
    button.MouseLeave:Connect(release)

    return scale
end

-- Click ripple (button needs ClipsDescendants = true)
local function ripple(button, x, y)
    pcall(function()
        local origin = Vector2.new(x, y) - button.AbsolutePosition
        local size = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.2

        local circle = Instance.new("Frame")
        circle.BackgroundColor3 = Color3.new(1, 1, 1)
        circle.BackgroundTransparency = 0.82
        circle.BorderSizePixel = 0
        circle.AnchorPoint = Vector2.new(0.5, 0.5)
        circle.Position = UDim2.fromOffset(origin.X, origin.Y)
        circle.Size = UDim2.fromOffset(0, 0)
        circle.ZIndex = button.ZIndex + 5

        local circleCorner = Instance.new("UICorner")
        circleCorner.CornerRadius = UDim.new(1, 0)
        circleCorner.Parent = circle

        circle.Parent = button

        tween(circle, 0.6, {
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quint)

        task.delay(0.65, function()
            circle:Destroy()
        end)
    end)
end

local function textLabel(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        BorderSizePixel = 0,
    }, parent)
end

local function addPadding(parent, left, right, top, bottom)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

local function safeCallback(callback, ...)
    if typeof(callback) ~= "function" then
        return
    end

    local success, err = pcall(callback, ...)

    if not success then
        warn("[Nameless UI] Callback error: " .. tostring(err))
    end
end

local function normalizeImage(image)
    if typeof(image) == "number" then
        return "rbxassetid://" .. tostring(image)
    end

    return tostring(image or "")
end

--// Picks CoreGui for executors, PlayerGui for normal games / Studio
local function getGuiParent()
    if IS_EXECUTOR then
        local success, coreGui = pcall(function()
            return game:GetService("CoreGui")
        end)

        if success and coreGui then
            local canParent = pcall(function()
                local test = Instance.new("Folder")
                test.Parent = coreGui
                test:Destroy()
            end)

            if canParent then
                return coreGui
            end
        end
    end

    local player = Players.LocalPlayer
    assert(player, "Nameless UI must be created from a LocalScript")

    return player:WaitForChild("PlayerGui")
end

--// Theme
function Nameless:SetTheme(theme)
    for key, value in pairs(theme or {}) do
        if DEFAULT_THEME[key] ~= nil then
            DEFAULT_THEME[key] = value
        end
    end
end

function Nameless:GetTheme()
    local copy = {}

    for key, value in pairs(DEFAULT_THEME) do
        copy[key] = value
    end

    return copy
end

--// Window
function Nameless:CreateWindow(options)
    options = options or {}

    local theme = self:GetTheme()
    local player = Players.LocalPlayer

    assert(player, "Nameless UI must be created from a LocalScript")

    local guiParent = getGuiParent()
    local guiName = options.GuiName or "NamelessUI"

    local oldGui = guiParent:FindFirstChild(guiName)

    if oldGui then
        oldGui:Destroy()
    end

     local screenGui = make("ScreenGui", {
        Name = guiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100,
        ScreenInsets = Enum.ScreenInsets.None,
    }, guiParent)

    --// Font: swaps the Gotham fonts for Inter (set options.FontFamily = false to keep Gotham)
    local fontFamily = options.FontFamily

    if fontFamily == nil then
        fontFamily = "rbxasset://fonts/families/Inter.json"
    end

    local function applyFont(object)
        if not (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) then
            return
        end

        local legacy = object.Font
        local weight

        if legacy == Enum.Font.GothamBold then
            weight = Enum.FontWeight.Bold
        elseif legacy == Enum.Font.GothamMedium then
            weight = Enum.FontWeight.Medium
        elseif legacy == Enum.Font.Gotham then
            weight = Enum.FontWeight.Regular
        else
            return
        end

        pcall(function()
            object.FontFace = Font.new(fontFamily, weight, Enum.FontStyle.Normal)
        end)
    end

    if fontFamily then
        screenGui.DescendantAdded:Connect(applyFont)
    end

    --// Accent registry (lets the theme color change live)
    local accentRefreshers = {}

    local function onAccent(callback)
        table.insert(accentRefreshers, callback)
    end

    local function bindAccent(instance, property)
        onAccent(function()
            tween(instance, 0.45, { [property] = theme.Accent }, Enum.EasingStyle.Quad)
        end)
    end

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local isCustomSize = options.Size ~= nil

    local function getWindowSize()
        if isCustomSize then
            return options.Size
        end

        return UDim2.fromOffset(
            math.clamp(viewport.X - 24, 300, 680),
            math.clamp(viewport.Y - 40, 280, 440)
        )
    end

    local userScale = Data.WindowScale / 100

    -- Window size in unscaled pixels
    local function getBaseSize()
        local size = getWindowSize()

        return Vector2.new(
            viewport.X * size.X.Scale + size.X.Offset,
            viewport.Y * size.Y.Scale + size.Y.Offset
        )
    end

    local baseSize = getBaseSize()

    local function scaledSize(scale)
        return UDim2.fromOffset(baseSize.X * scale, baseSize.Y * scale)
    end

    local root = make("CanvasGroup", {
        Name = "Window",
        GroupTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = scaledSize(userScale),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, screenGui)

    corner(root, 12)
    stroke(root, theme.Border, 0.15)

    -- Everything inside the window lives in this inner frame, which carries the size
    -- slider's UIScale. The window itself is really resized (never UIScaled), because a
    -- UIScale on a CanvasGroup makes its whole contents blurry.
    local inner = make("Frame", {
        Name = "Inner",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(baseSize.X, baseSize.Y),
    }, root)

    local innerScale = make("UIScale", { Scale = userScale }, inner)

    local function refreshWindowSize()
        baseSize = getBaseSize()

        root.Size = scaledSize(userScale)
        inner.Size = UDim2.fromOffset(baseSize.X, baseSize.Y)
    end

    -- Intro animation: scale up with a little overshoot while fading in.
    -- (Ends at exactly 1, so the finished window is always pixel-sharp.)
    local rootScale = make("UIScale", { Scale = 0.86 }, root)

    tween(root, 0.5, { GroupTransparency = 0 }, Enum.EasingStyle.Quint)
    tween(rootScale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)

    -- Soft layered drop shadow that follows the window
    local shadow = make("Frame", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        ZIndex = 0,
    }, screenGui)

    local shadowLayers = {}

    for index = 1, 6 do
        local grow = index * 7

        local layer = make("Frame", {
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, grow, 1, grow),
            ZIndex = 0,
        }, shadow)

        corner(layer, 12 + grow / 2)
        shadowLayers[index] = layer
    end

    local shadowConnection = RunService.RenderStepped:Connect(function()
        local fade = 1 - root.GroupTransparency
        local visible = root.Visible and fade > 0.01

        shadow.Visible = visible

        if not visible then return end

        local position = root.AbsolutePosition - screenGui.AbsolutePosition
        local size = root.AbsoluteSize

        shadow.Position = UDim2.fromOffset(position.X + size.X / 2, position.Y + size.Y / 2 + 10)
        shadow.Size = UDim2.fromOffset(size.X, size.Y)

        for _, layer in ipairs(shadowLayers) do
            layer.BackgroundTransparency = 1 - 0.06 * fade
        end
    end)

    local function getSidebarWidth()
        return baseSize.X < 460 and 112 or 164
    end

-- Drag bar sizing (also used to keep the bar reachable)
local BAR_W = 150
local BAR_H = 22
local BAR_GAP = 6
local BAR_PAD = 6
local BAR_IDLE = 0.5
local BAR_ACTIVE = 0.1

local function clampBetween(value, low, high)
    if high < low then return low end
    return math.max(low, math.min(high, value))
end

-- The window may leave the screen, but never so far that its drag bar can't stay visible
local function clampedWindowPosition(startPosition, delta)
    local screen = screenGui.AbsoluteSize
    local size = root.AbsoluteSize

    local x = startPosition.X.Scale * screen.X + startPosition.X.Offset + delta.X
    local y = startPosition.Y.Scale * screen.Y + startPosition.Y.Offset + delta.Y

    local halfWidth = size.X / 2
    local halfHeight = size.Y / 2

    x = clampBetween(x, BAR_W + BAR_PAD - halfWidth, screen.X - BAR_W - BAR_PAD + halfWidth)
    y = clampBetween(y, -halfHeight, screen.Y + halfHeight)

    return UDim2.fromOffset(x, y)
end

    --// Topbar
    local topbar = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, inner)

    make("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(224, 224, 232)),
        Rotation = 90,
    }, topbar)

    make("Frame", {
        Name = "Divider",
        BackgroundColor3 = theme.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        ZIndex = 3,
    }, topbar)

    -- Brand badge: your icon (options.Icon = "sparkles" or an asset id) or the title's first letter
    local brand = make("Frame", {
        Name = "Brand",
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(14, 11),
        Size = UDim2.fromOffset(32, 32),
        ZIndex = 3,
    }, topbar)

    corner(brand, 9)
    bindAccent(brand, "BackgroundColor3")

    make("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(185, 185, 200)),
        Rotation = 135,
    }, brand)

    local brandAsset

    if typeof(options.Icon) == "string" then
        brandAsset = Nameless:GetIcon(options.Icon)
    elseif typeof(options.Icon) == "number" then
        brandAsset = normalizeImage(options.Icon)
    end

    if brandAsset then
        make("ImageLabel", {
            BackgroundTransparency = 1,
            Image = brandAsset,
            ImageColor3 = Color3.new(1, 1, 1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 4,
        }, brand)
    else
        local initial = textLabel(
            brand,
            tostring(options.Name or "N"):sub(1, 1):upper(),
            16,
            Color3.new(1, 1, 1),
            Enum.Font.GothamBold
        )

        initial.Size = UDim2.fromScale(1, 1)
        initial.TextXAlignment = Enum.TextXAlignment.Center
        initial.ZIndex = 4
    end

    local title = textLabel(
        topbar,
        options.Name or "Nameless",
        15,
        theme.Text,
        Enum.Font.GothamBold
    )

    title.Position = UDim2.fromOffset(56, 9)
    title.Size = UDim2.new(1, -150, 0, 20)
    title.TextTruncate = Enum.TextTruncate.AtEnd

    local subtitle = textLabel(
        topbar,
        options.Subtitle or "UI Library",
        11,
        theme.Muted
    )

    subtitle.Position = UDim2.fromOffset(56, 29)
    subtitle.Size = UDim2.new(1, -150, 0, 14)
    subtitle.TextTruncate = Enum.TextTruncate.AtEnd

    --// Minimize
    local minimize = make("TextButton", {
        Name = "Minimize",
        Text = "",
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(1, -82, 0, 11),
        AutoButtonColor = false,
        ZIndex = 3,
    }, topbar)

    corner(minimize, 8)

    local minimizeIcon = Nameless:GetIcon("minus")

    if minimizeIcon then
        make("ImageLabel", {
            BackgroundTransparency = 1,
            Image = minimizeIcon,
            ImageColor3 = theme.Muted,
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.fromScale(0.25, 0.25),
            ZIndex = 4,
        }, minimize)
    else
        minimize.Text = "−"
        minimize.TextSize = 22
        minimize.TextColor3 = theme.Muted
    end

    --// Close
    local close = make("TextButton", {
        Name = "Close",
        Text = "",
        TextSize = 23,
        Font = Enum.Font.Gotham,
        TextColor3 = theme.Muted,
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(1, -44, 0, 11),
        AutoButtonColor = false,
        ZIndex = 3,
    }, topbar)

    corner(close, 8)

    local closeIcon = Nameless:GetIcon("x")

    if closeIcon then
        make("ImageLabel", {
            BackgroundTransparency = 1,
            Image = closeIcon,
            ImageColor3 = theme.Muted,
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.fromScale(0.25, 0.25),
            ZIndex = 4,
        }, close)
    else
        close.Text = "×"
    end

    --// Floating restore button
    -- The minimized pill shows the hub / script title, not the library name
    local hubTitle = options.Name or "Nameless"
    local shortTitle = #hubTitle > 22 and (hubTitle:sub(1, 21) .. "…") or hubTitle

    local restoreButton = make("TextButton", {
        Name = "NamelessRestore",
        Text = "",
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        Size = UDim2.fromOffset(0, 44),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 100,
    }, screenGui)

    corner(restoreButton, 22)
    addPadding(restoreButton, 7, 18, 0, 0)

    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, restoreButton)

    make("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(205, 205, 215)),
        Rotation = 90,
    }, restoreButton)

    local restoreStroke = stroke(restoreButton, theme.Accent, 0.35)
    restoreStroke.Thickness = 1.5
    bindAccent(restoreStroke, "Color")

    local restoreIconHolder = make("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(34, 34),
        LayoutOrder = 1,
        ZIndex = 101,
    }, restoreButton)

    local restoreIcon = make("Frame", {
        Name = "Icon",
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(30, 30),
        ZIndex = 101,
    }, restoreIconHolder)

    corner(restoreIcon, 15)
    bindAccent(restoreIcon, "BackgroundColor3")

    local restoreIconAsset = Nameless:GetIcon("maximize-2")

    if restoreIconAsset then
        make("ImageLabel", {
            BackgroundTransparency = 1,
            Image = restoreIconAsset,
            ImageColor3 = Color3.new(1, 1, 1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            ZIndex = 102,
        }, restoreIcon)
    else
        local fallback = textLabel(restoreIcon, "⤢", 16, Color3.new(1, 1, 1), Enum.Font.GothamBold)
        fallback.Size = UDim2.fromScale(1, 1)
        fallback.TextXAlignment = Enum.TextXAlignment.Center
        fallback.ZIndex = 102
    end

    local restoreTextStack = make("Frame", {
        Name = "Text",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(0, 30),
        AutomaticSize = Enum.AutomaticSize.X,
        LayoutOrder = 2,
        ZIndex = 101,
    }, restoreButton)

    local restoreTitle = textLabel(restoreTextStack, shortTitle, 13, theme.Text, Enum.Font.GothamBold)
    restoreTitle.Position = UDim2.fromOffset(0, 1)
    restoreTitle.Size = UDim2.fromOffset(0, 16)
    restoreTitle.AutomaticSize = Enum.AutomaticSize.X
    restoreTitle.ZIndex = 102

    local restoreHint = textLabel(restoreTextStack, "Click to open", 10, theme.Muted)
    restoreHint.Position = UDim2.fromOffset(0, 17)
    restoreHint.Size = UDim2.fromOffset(0, 12)
    restoreHint.AutomaticSize = Enum.AutomaticSize.X
    restoreHint.ZIndex = 102

    -- Soft breathing glow while minimized
    local restorePulse = TweenService:Create(
        restoreStroke,
        TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Transparency = 0.85 }
    )

    restoreButton.MouseEnter:Connect(function()
        tween(restoreButton, 0.25, { BackgroundColor3 = theme.SurfaceHover })
        tween(restoreIcon, 0.4, { Size = UDim2.fromOffset(34, 34) }, Enum.EasingStyle.Back)
    end)

    restoreButton.MouseLeave:Connect(function()
        tween(restoreButton, 0.25, { BackgroundColor3 = theme.Surface })
        tween(restoreIcon, 0.4, { Size = UDim2.fromOffset(30, 30) }, Enum.EasingStyle.Back)
    end)

    local destroyed = false
    local minimized = false

    local destroyedEvent = Instance.new("BindableEvent")
    local loadedEvent = Instance.new("BindableEvent")

    local window = {
        -- window.Loaded:Connect(function() end)    fires once the UI has finished opening
        -- window.Destroyed:Connect(function() end) fires when the UI is closed / destroyed
        Loaded = loadedEvent.Event,
        Destroyed = destroyedEvent.Event,
        ScreenGui = screenGui,
        Frame = root,
        Theme = theme,
        Data = Data,
        Tabs = {},
        ActiveTab = nil,
        SettingsTab = nil,
    }

    --// Sounds
    local windowReady = false
    local updateDragBar

    local soundIds = {}

    for key, value in pairs(SOUND_DEFAULTS) do
        soundIds[key] = value
    end

    -- options.Sounds = { Click = 12345, Tab = "Roblox GUI - Tab", Tick = false }
    if typeof(options.Sounds) == "table" then
        for key, value in pairs(options.Sounds) do
            soundIds[key] = value
        end
    end

    local soundVolume = tonumber(options.SoundVolume) or 0.5
    local soundObjects = {}
    local soundLastPlayed = {}

    local function resolveSoundId(value)
        if typeof(value) == "number" then
            return "rbxassetid://" .. tostring(value)
        end

        if typeof(value) == "string" then
            if value:match("^%d+$") then
                return "rbxassetid://" .. value
            end

            if value:find("rbxassetid://", 1, true) then
                return value
            end

            -- A name from the Roblox sound list
            local library = Nameless:LoadSoundLibrary()
            return library and library[value]
        end

        return nil
    end

    local function getSound(name)
        local existing = soundObjects[name]

        if existing then
            return existing
        end

        local value = soundIds[name]

        if not value then
            return nil
        end

        local id = resolveSoundId(value)

        if not id then
            return nil
        end

        local sound = Instance.new("Sound")
        sound.Name = "Nameless_" .. name
        sound.SoundId = id
        sound.Volume = soundVolume
        sound.Parent = SoundService

        soundObjects[name] = sound
        return sound
    end

    local function playSound(name, volumeScale, speed)
        if destroyed or Data.MuteSounds then return end

        local now = os.clock()

        if soundLastPlayed[name] and now - soundLastPlayed[name] < 0.04 then
            return
        end

        soundLastPlayed[name] = now

        local sound = getSound(name)

        if not sound then return end

        sound.Volume = soundVolume * (volumeScale or SOUND_VOLUMES[name] or 1)
        sound.PlaybackSpeed = speed or 1
        sound.TimePosition = 0
        sound:Play()
    end

    task.spawn(function()
        local list = {}

        for name in pairs(soundIds) do
            local sound = getSound(name)

            if sound then
                table.insert(list, sound)
            end
        end

        pcall(function()
            ContentProvider:PreloadAsync(list)
        end)
    end)

    function window:PlaySound(name, volumeScale, speed)
        playSound(name, volumeScale, speed)
    end

    function window:SetMuted(value)
        if window.MuteToggle then
            window.MuteToggle:Set(value == true)
        else
            Data.MuteSounds = value == true
            saveData()
        end
    end

    function window:IsMuted()
        return Data.MuteSounds == true
    end

    playSound("WindowOpen")

    --// Minimize and restore (animated)
    local restoreScale = make("UIScale", { Scale = 0.6 }, restoreButton)
    local windowToken = 0

    local function restoreWindow()
        if destroyed then return end

        windowToken = windowToken + 1
        local token = windowToken

        minimized = false
        root.Visible = true

        restorePulse:Cancel()
        restoreStroke.Transparency = 0.35
        playSound("Restore")

        if updateDragBar then
            updateDragBar()
        end

        tween(root, 0.4, { GroupTransparency = 0 }, Enum.EasingStyle.Quint)
        tween(rootScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
        tween(restoreScale, 0.2, { Scale = 0.6 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        task.delay(0.2, function()
            if token == windowToken then
                restoreButton.Visible = false
            end
        end)
    end

    local function minimizeWindow()
        if destroyed or minimized then return end

        windowToken = windowToken + 1
        local token = windowToken

        minimized = true

        tween(root, 0.3, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(rootScale, 0.3, { Scale = 0.88 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

        restoreScale.Scale = 0.6
        restoreButton.Visible = true
        restorePulse:Play()
        playSound("Minimize")

        if updateDragBar then
            updateDragBar()
        end
        tween(restoreScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.12)

        task.delay(0.32, function()
            if token == windowToken then
                root.Visible = false
            end
        end)
    end

    minimize.MouseButton1Click:Connect(minimizeWindow)
    restoreButton.MouseButton1Click:Connect(restoreWindow)

    minimize.MouseEnter:Connect(function()
        tween(minimize, 0.2, { BackgroundColor3 = theme.Border })
    end)

    minimize.MouseLeave:Connect(function()
        tween(minimize, 0.2, { BackgroundColor3 = theme.SurfaceHover })
    end)

    --// Main window dragging
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = root.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    topbar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    local dragConnection = UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart

            tween(root, 0.1, {
                Position = clampedWindowPosition(startPosition, delta)
            }, Enum.EasingStyle.Quad)
        end
    end)

    --// Floating button dragging
    local restoreDragging = false
    local restoreDragInput
    local restoreDragStart
    local restoreStartPosition
    local restoreMoved = false

    restoreButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            restoreDragging = true
            restoreMoved = false
            restoreDragStart = input.Position
            restoreStartPosition = restoreButton.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    restoreDragging = false
                end
            end)
        end
    end)

    restoreButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            restoreDragInput = input
        end
    end)

    local restoreDragConnection = UserInputService.InputChanged:Connect(function(input)
        if restoreDragging and input == restoreDragInput then
            local delta = input.Position - restoreDragStart

            if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
                restoreMoved = true
            end

            local screen = screenGui.AbsoluteSize
            local buttonSize = restoreButton.AbsoluteSize

            local x = restoreStartPosition.X.Scale * screen.X + restoreStartPosition.X.Offset + delta.X
            local y = restoreStartPosition.Y.Scale * screen.Y + restoreStartPosition.Y.Offset + delta.Y

            restoreButton.Position = UDim2.fromOffset(
                math.clamp(x, buttonSize.X / 2, math.max(buttonSize.X / 2, screen.X - buttonSize.X / 2)),
                math.clamp(y, 0, math.max(0, screen.Y - buttonSize.Y))
            )
        end
    end)

    restoreButton.MouseButton1Click:Connect(function()
        if not restoreMoved then
            restoreWindow()
        end
    end)

    --// Close confirmation
    local backdrop = make("TextButton", {
        Name = "Backdrop",
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 199,
    }, screenGui)

    local confirmation = make("CanvasGroup", {
        Name = "CloseConfirmation",
        GroupTransparency = 1,
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(280, 142),
        Visible = false,
        ZIndex = 200,
    }, screenGui)

    corner(confirmation, 11)
    stroke(confirmation, theme.Border, 0.1)

    local confirmTitle = textLabel(
        confirmation,
        "Are you sure?",
        15,
        theme.Text,
        Enum.Font.GothamBold
    )

    confirmTitle.Position = UDim2.fromOffset(16, 13)
    confirmTitle.Size = UDim2.new(1, -32, 0, 24)
    confirmTitle.ZIndex = 201

    local confirmDescription = textLabel(
        confirmation,
        "Do you want to close " .. hubTitle .. "?",
        11,
        theme.Muted
    )

    confirmDescription.Position = UDim2.fromOffset(16, 42)
    confirmDescription.Size = UDim2.new(1, -32, 0, 22)
    confirmDescription.ZIndex = 201

    local cancelButton = make("TextButton", {
        Name = "Cancel",
        Text = "Cancel",
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextColor3 = theme.Text,
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(16, 91),
        Size = UDim2.new(0.5, -22, 0, 34),
        AutoButtonColor = false,
        ZIndex = 201,
    }, confirmation)

    corner(cancelButton, 7)

    local confirmButton = make("TextButton", {
        Name = "Confirm",
        Text = "Confirm",
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextColor3 = Color3.new(1, 1, 1),
        BackgroundColor3 = theme.Danger,
        BorderSizePixel = 0,
        Position = UDim2.new(0.5, 6, 0, 91),
        Size = UDim2.new(0.5, -22, 0, 34),
        AutoButtonColor = false,
        ZIndex = 201,
    }, confirmation)

    corner(confirmButton, 7)

    local confirmScale = make("UIScale", { Scale = 0.85 }, confirmation)
    local confirmToken = 0

    local function openConfirm()
        confirmToken = confirmToken + 1
        playSound("ConfirmOpen")

        backdrop.Visible = true
        confirmation.Visible = true
        confirmScale.Scale = 0.85

        tween(backdrop, 0.3, { BackgroundTransparency = 0.5 }, Enum.EasingStyle.Quad)
        tween(confirmation, 0.3, { GroupTransparency = 0 }, Enum.EasingStyle.Quint)
        tween(confirmScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    local function closeConfirm()
        confirmToken = confirmToken + 1
        local token = confirmToken

        tween(backdrop, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
        tween(confirmation, 0.2, { GroupTransparency = 1 }, Enum.EasingStyle.Quad)
        tween(confirmScale, 0.2, { Scale = 0.92 }, Enum.EasingStyle.Quad)

        task.delay(0.22, function()
            if token == confirmToken then
                backdrop.Visible = false
                confirmation.Visible = false
            end
        end)
    end

    close.MouseButton1Click:Connect(function()
        if not destroyed then
            openConfirm()
        end
    end)

    cancelButton.MouseButton1Click:Connect(function()
        playSound("Cancel")
        closeConfirm()
    end)

    backdrop.MouseButton1Click:Connect(function()
        playSound("Cancel")
        closeConfirm()
    end)

    cancelButton.MouseEnter:Connect(function()
        tween(cancelButton, 0.15, { BackgroundColor3 = theme.Border })
    end)

    cancelButton.MouseLeave:Connect(function()
        tween(cancelButton, 0.15, { BackgroundColor3 = theme.SurfaceHover })
    end)

    confirmButton.MouseEnter:Connect(function()
        tween(confirmButton, 0.15, { BackgroundColor3 = theme.Danger:Lerp(Color3.new(1, 1, 1), 0.15) })
    end)

    confirmButton.MouseLeave:Connect(function()
        tween(confirmButton, 0.15, { BackgroundColor3 = theme.Danger })
    end)

    close.MouseEnter:Connect(function()
        tween(close, 0.12, {
            BackgroundColor3 = theme.Danger
        })
    end)

    close.MouseLeave:Connect(function()
        tween(close, 0.12, {
            BackgroundColor3 = theme.SurfaceHover
        })
    end)

    --// Sidebar
    local PROFILE_HEIGHT = 76

    local sidebar = make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 54),
        Size = UDim2.new(0, getSidebarWidth(), 1, -54),
        BackgroundColor3 = theme.Sidebar,
        BorderSizePixel = 0,
    }, inner)

    local tabList = make("ScrollingFrame", {
        Name = "TabList",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 12),
        Size = UDim2.new(1, 0, 1, -(12 + PROFILE_HEIGHT + 16)),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
    }, sidebar)

    bindAccent(tabList, "ScrollBarImageColor3")

    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)

    addPadding(tabList, 10, 10, 4, 4)

    local menuLabel = textLabel(tabList, "MENU", 10, theme.Muted, Enum.Font.GothamBold)
    menuLabel.Size = UDim2.new(1, 0, 0, 18)
    menuLabel.LayoutOrder = -100
    menuLabel.TextTransparency = 0.2
    addPadding(menuLabel, 6, 0, 0, 0)

    make("Frame", {
        Name = "Divider",
        BackgroundColor3 = theme.Border,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        ZIndex = 2,
    }, sidebar)

    --// Profile panel (bottom left)
    local settingsTab
    local settingsOpen = false

    local profile = make("Frame", {
        Name = "Profile",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 8, 1, -8),
        Size = UDim2.new(1, -16, 0, PROFILE_HEIGHT),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, sidebar)

    corner(profile, 9)
    stroke(profile, theme.Border, 0.25)

    local avatar = make("ImageLabel", {
        Name = "Avatar",
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(34, 34),
        Image = "",
        ImageTransparency = 1,
    }, profile)

    corner(avatar, 17)

    local avatarStroke = stroke(avatar, theme.Accent, 0)
    avatarStroke.Thickness = 2
    bindAccent(avatarStroke, "Color")

    task.spawn(function()
        local success, thumbnail = pcall(function()
            return Players:GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)

        if success and thumbnail and avatar.Parent then
            avatar.Image = thumbnail
            tween(avatar, 0.7, { ImageTransparency = 0 }, Enum.EasingStyle.Quint)
        end
    end)

    local cog = make("TextButton", {
        Name = "SettingsButton",
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -9, 0, 11),
        Size = UDim2.fromOffset(30, 30),
    }, profile)

    corner(cog, 8)

    local cogAsset = Nameless:GetIcon("settings")
    local cogIcon

    if cogAsset then
        cogIcon = make("ImageLabel", {
            BackgroundTransparency = 1,
            Image = cogAsset,
            ImageColor3 = theme.Muted,
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.fromOffset(7, 7),
        }, cog)
    else
        cog.Text = "⚙"
        cog.TextSize = 16
        cog.Font = Enum.Font.Gotham
        cog.TextColor3 = theme.Muted
    end

    local welcomeLabel = textLabel(profile, "Welcome,", 10, theme.Muted)
    welcomeLabel.Position = UDim2.fromOffset(10, 47)
    welcomeLabel.Size = UDim2.new(1, -20, 0, 12)
    welcomeLabel.TextTruncate = Enum.TextTruncate.AtEnd

    local nameLabel = textLabel(profile, "User", 12, theme.Text, Enum.Font.GothamBold)
    nameLabel.Position = UDim2.fromOffset(10, 59)
    nameLabel.Size = UDim2.new(1, -20, 0, 14)
    nameLabel.TextTruncate = Enum.TextTruncate.AtEnd

    local function refreshProfile(animate)
        local newName = Data.ShowPlayerName and player.DisplayName or "User"

        welcomeLabel.Text = wasReturning and "Welcome back," or "Welcome,"

        if animate then
            tween(nameLabel, 0.12, { TextTransparency = 1 }, Enum.EasingStyle.Quad)

            task.delay(0.13, function()
                nameLabel.Text = newName
                tween(nameLabel, 0.25, { TextTransparency = 0 }, Enum.EasingStyle.Quint)
            end)
        else
            nameLabel.Text = newName
        end
    end

    refreshProfile()

    -- Intro fade for the welcome text
    welcomeLabel.TextTransparency = 1
    nameLabel.TextTransparency = 1
    tween(welcomeLabel, 0.6, { TextTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.35)
    tween(nameLabel, 0.6, { TextTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.45)

    local function updateCog()
        tween(cog, 0.3, {
            BackgroundColor3 = settingsOpen and theme.Accent or theme.SurfaceHover
        }, Enum.EasingStyle.Quad)

        local color = settingsOpen and Color3.new(1, 1, 1) or theme.Muted

        if cogIcon then
            tween(cogIcon, 0.3, { ImageColor3 = color }, Enum.EasingStyle.Quad)

            -- The cog spins when settings open / close
            tween(cogIcon, 0.6, {
                Rotation = settingsOpen and 180 or 0
            }, Enum.EasingStyle.Back)
        else
            tween(cog, 0.3, { TextColor3 = color }, Enum.EasingStyle.Quad)
        end
    end

    cog.MouseEnter:Connect(function()
        if not settingsOpen then
            tween(cog, 0.2, { BackgroundColor3 = theme.Border })
        end
    end)

    cog.MouseLeave:Connect(function()
        if not settingsOpen then
            tween(cog, 0.2, { BackgroundColor3 = theme.SurfaceHover })
        end
    end)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(getSidebarWidth(), 54),
        Size = UDim2.new(1, -getSidebarWidth(), 1, -54),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, inner)

    local function updateResponsive()
        if not root.Parent then return end

        local width = getSidebarWidth()

        sidebar.Size = UDim2.new(0, width, 1, -54)
        content.Position = UDim2.fromOffset(width, 54)
        content.Size = UDim2.new(1, -width, 1, -54)
    end

    local viewportConnection
    local cameraConnection

    local function bindCamera(newCamera)
        if viewportConnection then
            viewportConnection:Disconnect()
            viewportConnection = nil
        end

        camera = newCamera

        if camera then
            viewport = camera.ViewportSize

            viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                viewport = camera.ViewportSize

                refreshWindowSize()

                updateResponsive()

                -- Pull the window back on screen if the screen got smaller
                root.Position = clampedWindowPosition(root.Position, Vector2.new(0, 0))
            end)
        end
    end

    cameraConnection = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindCamera(workspace.CurrentCamera)
    end)

    bindCamera(camera)

--// Drag bar: a small line attached to the window. It sits under the window and
--// hops above it when the bottom edge is too close to the screen edge.
local barSide = "Bottom"
local barFlipping = false
local barGrabbing = false
local barStart
local barWindowStart
local barToken = 0

local dragBar = make("TextButton", {
    Name = "DragBar",
    Text = "",
    AutoButtonColor = false,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(BAR_W, BAR_H),
    AnchorPoint = Vector2.new(0.5, 0),
    Visible = false,
    ZIndex = 90,
}, screenGui)

local barScale = make("UIScale", { Scale = 0 }, dragBar)

local barLine = make("Frame", {
    Name = "Line",
    BackgroundColor3 = theme.Muted,
    BackgroundTransparency = BAR_IDLE,
    BorderSizePixel = 0,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(100, 5),
    ZIndex = 91,
}, dragBar)

corner(barLine, 3)

local function barLineSize(active)
    return UDim2.fromOffset(active and 120 or 100, active and 7 or 5)
end

local function paintBar(active, duration)
    tween(barLine, duration or 0.3, {
        BackgroundColor3 = active and theme.Accent or theme.Muted,
        BackgroundTransparency = active and BAR_ACTIVE or BAR_IDLE,
        Size = barLineSize(active),
    }, active and Enum.EasingStyle.Back or Enum.EasingStyle.Quart)
end

local placeDragBar

-- Shrinks away, swaps sides, pops back in
local function flipDragBar(side)
    barFlipping = true
    barToken = barToken + 1
    local token = barToken

    tween(barScale, 0.15, { Scale = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

    task.delay(0.17, function()
        if token ~= barToken then return end

        barSide = side
        barFlipping = false
        placeDragBar()
        tween(barScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
end

placeDragBar = function(instant)
    local screen = screenGui.AbsoluteSize
    local size = root.AbsoluteSize
    local pos = root.Position

    local centerX = pos.X.Scale * screen.X + pos.X.Offset
    local centerY = pos.Y.Scale * screen.Y + pos.Y.Offset

    local left = centerX - size.X / 2
    local right = centerX + size.X / 2
    local top = centerY - size.Y / 2
    local bottom = centerY + size.Y / 2

    local needed = BAR_GAP + BAR_H + BAR_PAD
    local fitsBelow = bottom + needed <= screen.Y
    local fitsAbove = top - needed >= 0

    if not barFlipping then
        local wanted = barSide

        if barSide == "Bottom" and not fitsBelow and fitsAbove then
            wanted = "Top"
        elseif barSide == "Top" and bottom + needed + 30 <= screen.Y then
            wanted = "Bottom"
        end

        if wanted ~= barSide then
            if instant then
                barSide = wanted
            else
                flipDragBar(wanted)
            end
        end
    end

    local halfBar = BAR_W / 2

    -- Stay attached to the window, but never leave the screen
    local x = clampBetween(centerX, left + halfBar, right - halfBar)
    x = clampBetween(x, BAR_PAD + halfBar, screen.X - BAR_PAD - halfBar)

    local y = barSide == "Bottom" and (bottom + BAR_GAP) or (top - BAR_GAP - BAR_H)
    y = clampBetween(y, BAR_PAD, screen.Y - BAR_PAD - BAR_H)

    dragBar.Position = UDim2.fromOffset(x, y)
end

updateDragBar = function()
    barToken = barToken + 1
    barFlipping = false
    local token = barToken

    local show = not destroyed and not minimized

    if show then
        dragBar.Visible = true
        placeDragBar(true)
        tween(barScale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
    else
        tween(barScale, 0.25, { Scale = 0 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

        task.delay(0.27, function()
            if token == barToken then
                dragBar.Visible = false
            end
        end)
    end
end

dragBar.MouseEnter:Connect(function()
    if not barGrabbing then paintBar(true) end
end)

dragBar.MouseLeave:Connect(function()
    if not barGrabbing then paintBar(false) end
end)

dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        barGrabbing = true
        barStart = input.Position
        barWindowStart = root.Position

        playSound("DragBar")
        paintBar(true, 0.25)

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                barGrabbing = false
                paintBar(false)
            end
        end)
    end
end)

local barConnection = UserInputService.InputChanged:Connect(function(input)
    if barGrabbing and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        tween(root, 0.1, {
            Position = clampedWindowPosition(barWindowStart, input.Position - barStart)
        }, Enum.EasingStyle.Quad)
    end
end)

-- Keeps the bar glued to the window while it moves / tweens
local barFrameConnection = RunService.RenderStepped:Connect(function()
    if dragBar.Visible then
        placeDragBar()
    end
end)

    --// Destroy
    function window:Destroy()
        if destroyed then return end
        destroyed = true

        destroyedEvent:Fire()

        if barConnection then barConnection:Disconnect() end

        -- Let the last sound finish, then clean up
        task.delay(3, function()
            for _, sound in pairs(soundObjects) do
                sound:Destroy()
            end
        end)

        if dragConnection then dragConnection:Disconnect() end
        if restoreDragConnection then restoreDragConnection:Disconnect() end
        if viewportConnection then viewportConnection:Disconnect() end
        if cameraConnection then cameraConnection:Disconnect() end
        if barFrameConnection then barFrameConnection:Disconnect() end
        if shadowConnection then shadowConnection:Disconnect() end

        screenGui:Destroy()
    end

    -- If something else destroys the ScreenGui, still fire window.Destroyed
    screenGui.Destroying:Connect(function()
        window:Destroy()
    end)

    confirmButton.MouseButton1Click:Connect(function()
        playSound("Goodbye")
        closeConfirm()

        tween(root, 0.3, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(rootScale, 0.3, { Scale = 0.88 }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

        task.delay(0.32, function()
            window:Destroy()
        end)
    end)

    --// Notifications (slide in, progress bar, slide out, collapse)
    function window:Notify(config)
        config = config or {}

        local duration = config.Duration or 3

        playSound("Notify")
        local holder = screenGui:FindFirstChild("Notifications")

        if not holder then
            holder = make("Frame", {
                Name = "Notifications",
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(1, -18, 1, -18),
                Size = UDim2.fromOffset(280, 220),
                ZIndex = 50,
            }, screenGui)

            make("UIListLayout", {
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, holder)
        end

        local wrapper = make("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 70),
        }, holder)

        local card = make("CanvasGroup", {
            BackgroundColor3 = theme.Surface,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromOffset(90, 0),
            GroupTransparency = 1,
            ZIndex = 51,
        }, wrapper)

        corner(card, 9)
        stroke(card, theme.Border, 0.1)

        -- Type = "success" | "error" | "info" (default) colours the side strip + timer bar
        local typeName = tostring(config.Type or "info"):lower()
        local typeColor = theme.Accent

        if typeName == "success" then
            typeColor = theme.Success
        elseif typeName == "error" or typeName == "danger" or typeName == "warning" then
            typeColor = theme.Danger
        end

        make("Frame", {
            Name = "Strip",
            BackgroundColor3 = typeColor,
            BorderSizePixel = 0,
            Size = UDim2.new(0, 3, 1, 0),
            ZIndex = 52,
        }, card)

        local heading = textLabel(
            card,
            config.Title or "Nameless",
            13,
            theme.Text,
            Enum.Font.GothamBold
        )

        heading.Position = UDim2.fromOffset(17, 8)
        heading.Size = UDim2.new(1, -24, 0, 20)
        heading.ZIndex = 52

        local body = textLabel(
            card,
            config.Content or config.Description or "",
            11,
            theme.Muted
        )

        body.Position = UDim2.fromOffset(17, 31)
        body.Size = UDim2.new(1, -24, 0, 28)
        body.TextWrapped = true
        body.ZIndex = 52

        local progress = make("Frame", {
            BackgroundColor3 = typeColor,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 2),
            ZIndex = 52,
        }, card)

        tween(card, 0.55, {
            Position = UDim2.fromOffset(0, 0),
            GroupTransparency = 0,
        }, Enum.EasingStyle.Quint)

        tween(progress, duration, {
            Size = UDim2.new(0, 0, 0, 2)
        }, Enum.EasingStyle.Linear)

        task.delay(duration, function()
            if not card.Parent then return end

            tween(card, 0.4, {
                Position = UDim2.fromOffset(90, 0),
                GroupTransparency = 1,
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

            task.wait(0.35)

            if wrapper.Parent then
                tween(wrapper, 0.3, {
                    Size = UDim2.new(1, 0, 0, 0)
                }, Enum.EasingStyle.Quad)

                task.wait(0.32)

                if wrapper.Parent then
                    wrapper:Destroy()
                end
            end
        end)
    end

    --// Page + tab animation helpers
    local function paintTab(target, active)
        tween(target.Button, 0.3, {
            BackgroundColor3 = active and theme.SurfaceHover:Lerp(theme.Accent, 0.16) or theme.Sidebar
        }, Enum.EasingStyle.Quad)

        tween(target.Label, 0.3, {
            TextColor3 = active and theme.Text or theme.Muted
        }, Enum.EasingStyle.Quad)

        local iconTarget = target.IconImage or target.IconLabel
        local iconProperty = target.IconImage and "ImageColor3" or "TextColor3"

        tween(iconTarget, 0.3, {
            [iconProperty] = active and theme.Accent or theme.Muted
        }, Enum.EasingStyle.Quad)

        -- Accent bar pops out on the active tab
        tween(target.Bar, active and 0.5 or 0.25, {
            Size = UDim2.fromOffset(3, active and 18 or 0)
        }, active and Enum.EasingStyle.Back or Enum.EasingStyle.Quart)
    end

    local function hidePage(group)
        if not group.Visible then return end

        tween(group, 0.16, {
            GroupTransparency = 1
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        task.delay(0.17, function()
            if group.GroupTransparency >= 0.99 then
                group.Visible = false
            end
        end)
    end

    local function playPageIn(target)
        local group = target.Page

        group.Visible = true
        group.GroupTransparency = 1
        group.Position = UDim2.fromOffset(0, 18)

        tween(group, 0.4, {
            GroupTransparency = 0,
            Position = UDim2.fromOffset(0, 0),
        }, Enum.EasingStyle.Quint)

        -- Sections cascade in one after another
        local index = 0

        for _, child in ipairs(target.Scroll:GetChildren()) do
            if child:IsA("CanvasGroup") then
                child.GroupTransparency = 1

                tween(child, 0.45, {
                    GroupTransparency = 0
                }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, math.min(index, 8) * 0.05)

                index = index + 1
            end
        end
    end

    --// Tabs
    function window:CreateTab(tabOptions)
        tabOptions = tabOptions or {}

        local isInternal = tabOptions.Internal == true
        local tabName = tabOptions.Name or ("Tab " .. (#self.Tabs + 1))
        local iconName = tabOptions.Icon or "circle"

        -- Internal tabs (like Settings) have no sidebar button
        local buttonParent = tabList

        if isInternal then
            buttonParent = nil
        end

        local tabButton = make("TextButton", {
            Name = tabName .. "Button",
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = theme.Sidebar,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 38),
        }, buttonParent)

        corner(tabButton, 7)

        local iconAsset = Nameless:GetIcon(iconName)
        local icon

        if iconAsset then
            icon = make("ImageLabel", {
                Name = "Icon",
                BackgroundTransparency = 1,
                Image = iconAsset,
                ImageColor3 = theme.Muted,
                Size = UDim2.fromOffset(18, 18),
                Position = UDim2.fromOffset(13, 10),
                ScaleType = Enum.ScaleType.Fit,
            }, tabButton)
        else
            icon = textLabel(tabButton, iconName, 15, theme.Muted, Enum.Font.GothamBold)
            icon.Position = UDim2.fromOffset(11, 0)
            icon.Size = UDim2.fromOffset(22, 38)
            icon.TextXAlignment = Enum.TextXAlignment.Center
        end

        local tabText = textLabel(
            tabButton,
            tabName,
            12,
            theme.Muted,
            Enum.Font.GothamMedium
        )

        tabText.Position = UDim2.fromOffset(40, 0)
        tabText.Size = UDim2.new(1, -48, 1, 0)

        local bar = make("Frame", {
            Name = "Indicator",
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(3, 0),
        }, tabButton)

        corner(bar, 3)
        bindAccent(bar, "BackgroundColor3")

        local pageGroup = make("CanvasGroup", {
            Name = tabName .. "Page",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            GroupTransparency = 1,
            Visible = false,
        }, content)

        local page = make("ScrollingFrame", {
            Name = "Scroll",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.Accent,
        }, pageGroup)

        bindAccent(page, "ScrollBarImageColor3")

        make("UIListLayout", {
            Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)

        addPadding(page, 16, 16, 16, 16)

        -- Page header: big title (+ optional description) above the sections
        local header = make("Frame", {
            Name = "Header",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, tabOptions.Description and 46 or 28),
            LayoutOrder = -1,
        }, page)

        local headerTitle = textLabel(header, tabName, 18, theme.Text, Enum.Font.GothamBold)
        headerTitle.Size = UDim2.new(1, 0, 0, 24)

        if tabOptions.Description then
            local headerDescription = textLabel(header, tabOptions.Description, 11, theme.Muted)
            headerDescription.Position = UDim2.fromOffset(0, 25)
            headerDescription.Size = UDim2.new(1, 0, 0, 16)
            headerDescription.TextTruncate = Enum.TextTruncate.AtEnd
        end

        local tab = {
            Name = tabName,
            Button = tabButton,
            Page = pageGroup,
            Scroll = page,
            Bar = bar,
            Sections = {},
            Label = tabText,
            IconLabel = icon,
            IconImage = iconAsset and icon or nil,
        }

        function tab:Select()
            if window.ActiveTab == tab and not settingsOpen then
                return
            end

            -- Leave the settings screen if it's open
            if settingsOpen then
                settingsOpen = false

                if settingsTab then
                    hidePage(settingsTab.Page)
                end

                updateCog()
            end

            for _, other in ipairs(window.Tabs) do
                if other ~= tab then
                    hidePage(other.Page)
                    paintTab(other, false)
                end
            end

            if windowReady then
                playSound("Tab")
            end

            paintTab(tab, true)
            window.ActiveTab = tab
            playPageIn(tab)
        end

        --// Sections
        function tab:CreateSection(sectionName)
            local sectionFrame = make("CanvasGroup", {
                Name = sectionName or "Section",
                GroupTransparency = 1,
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 50),
                AutomaticSize = Enum.AutomaticSize.Y,
            }, page)

            corner(sectionFrame, 9)
            stroke(sectionFrame, theme.Border, 0.25)

            tween(sectionFrame, 0.5, {
                GroupTransparency = 0
            }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, math.min(#tab.Sections, 8) * 0.05)

            local sectionPill = make("Frame", {
                Name = "Pill",
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(13, 11),
                Size = UDim2.fromOffset(3, 14),
            }, sectionFrame)

            corner(sectionPill, 2)
            bindAccent(sectionPill, "BackgroundColor3")

            local sectionTitle = textLabel(
                sectionFrame,
                sectionName or "Section",
                12,
                theme.Text,
                Enum.Font.GothamBold
            )

            sectionTitle.Position = UDim2.fromOffset(24, 8)
            sectionTitle.Size = UDim2.new(1, -36, 0, 20)

            make("Frame", {
                Name = "Divider",
                BackgroundColor3 = theme.Border,
                BackgroundTransparency = 0.5,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(12, 35),
                Size = UDim2.new(1, -24, 0, 1),
            }, sectionFrame)

            local elements = make("Frame", {
                Name = "Elements",
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 40),
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
            }, sectionFrame)

            make("UIListLayout", {
                Padding = UDim.new(0, 7),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, elements)

            addPadding(elements, 12, 12, 2, 12)

            local section = {
                Frame = sectionFrame,
                Elements = elements,
            }

            local function makeRow(height)
                return make("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, height or 38),
                }, elements)
            end

            --// Label
            function section:CreateLabel(config)
                config = typeof(config) == "table" and config or {
                    Name = tostring(config)
                }

                local row = makeRow(config.Height or 28)

                local label = textLabel(
                    row,
                    config.Name or config.Text or "Label",
                    config.TextSize or 12,
                    config.Color or theme.Text
                )

                label.Size = UDim2.fromScale(1, 1)
                label.TextWrapped = true

                return {
                    Instance = label,

                    Set = function(_, value)
                        label.Text = tostring(value)
                    end,
                }
            end

            --// Button
            function section:CreateButton(config)
                config = config or {}

                -- Style = "Primary" gives a solid accent button
                local primary = config.Style == "Primary" or config.Primary == true
                local row = makeRow(config.Height or 36)

                local baseColor = config.Color or (primary and theme.Accent or theme.SurfaceHover)

                local button = make("TextButton", {
                    Text = config.Name or "Button",
                    TextSize = config.TextSize or 12,
                    Font = Enum.Font.GothamMedium,
                    TextColor3 = config.TextColor or (primary and Color3.new(1, 1, 1) or theme.Text),
                    BackgroundColor3 = baseColor,
                    BorderSizePixel = 0,
                    Size = UDim2.fromScale(1, 1),
                    AutoButtonColor = false,
                }, row)

                corner(button, 8)

                local buttonStroke = stroke(
                    button,
                    primary and theme.Accent or theme.Border,
                    primary and 0.55 or 0.4
                )

                if primary and not config.Color then
                    bindAccent(button, "BackgroundColor3")
                    bindAccent(buttonStroke, "Color")
                end

                button.AnchorPoint = Vector2.new(0.5, 0.5)
                button.Position = UDim2.fromScale(0.5, 0.5)
                button.ClipsDescendants = true

                pressable(button, 0.03)

                button.MouseButton1Down:Connect(function(x, y)
                    ripple(button, x, y)
                end)

                button.MouseEnter:Connect(function()
                    if primary then
                        tween(button, 0.2, {
                            BackgroundColor3 = (config.Color or theme.Accent):Lerp(Color3.new(1, 1, 1), 0.14)
                        })
                    else
                        tween(button, 0.2, {
                            BackgroundColor3 = baseColor:Lerp(theme.Accent, 0.18)
                        })

                        tween(buttonStroke, 0.2, {
                            Color = theme.Accent,
                            Transparency = 0.35,
                        })
                    end
                end)

                button.MouseLeave:Connect(function()
                    tween(button, 0.25, {
                        BackgroundColor3 = config.Color or (primary and theme.Accent or theme.SurfaceHover)
                    })

                    if not primary then
                        tween(buttonStroke, 0.25, {
                            Color = theme.Border,
                            Transparency = 0.4,
                        })
                    end
                end)

                button.MouseButton1Click:Connect(function()
                    playSound("Click")
                    safeCallback(config.Callback)
                end)

                return {
                    Instance = button,

                    SetText = function(_, value)
                        button.Text = tostring(value)
                    end,
                }
            end

            --// Image Label
            function section:CreateImageLabel(config)
                config = config or {}

                local height = config.Height or 110
                local row = makeRow(height)

                local image = make("ImageLabel", {
                    Name = config.Name or "ImageLabel",
                    BackgroundColor3 = config.BackgroundColor or theme.SurfaceHover,
                    BackgroundTransparency = config.BackgroundTransparency or 0,
                    BorderSizePixel = 0,
                    Image = normalizeImage(config.Image),
                    ImageColor3 = config.ImageColor or Color3.new(1, 1, 1),
                    ImageTransparency = config.ImageTransparency or 0,
                    ScaleType = config.ScaleType or Enum.ScaleType.Fit,
                    Size = UDim2.new(1, 0, 1, 0),
                }, row)

                corner(image, config.Radius or 8)

                if config.Caption then
                    local caption = textLabel(
                        row,
                        config.Caption,
                        config.CaptionSize or 11,
                        config.CaptionColor or theme.Text
                    )

                    caption.Position = UDim2.new(0, 8, 1, -25)
                    caption.Size = UDim2.new(1, -16, 0, 20)
                    caption.ZIndex = 2
                    caption.TextStrokeTransparency = 0.5
                end

                return {
                    Instance = image,

                    SetImage = function(_, value)
                        image.Image = normalizeImage(value)
                    end,

                    SetCaption = function(_, value)
                        local caption = row:FindFirstChildOfClass("TextLabel")
                        if caption then
                            caption.Text = tostring(value)
                        end
                    end,
                }
            end

            --// Image Button
            function section:CreateImageButton(config)
                config = config or {}

                local height = config.Height or 100
                local row = makeRow(height)

                local button = make("ImageButton", {
                    Name = config.Name or "ImageButton",
                    BackgroundColor3 = config.BackgroundColor or theme.SurfaceHover,
                    BackgroundTransparency = config.BackgroundTransparency or 0,
                    BorderSizePixel = 0,
                    Image = normalizeImage(config.Image),
                    ImageColor3 = config.ImageColor or Color3.new(1, 1, 1),
                    ImageTransparency = config.ImageTransparency or 0,
                    ScaleType = config.ScaleType or Enum.ScaleType.Fit,
                    Size = UDim2.new(1, 0, 1, 0),
                    AutoButtonColor = false,
                }, row)

                corner(button, config.Radius or 8)
                stroke(button, theme.Border, 0.45)

                button.AnchorPoint = Vector2.new(0.5, 0.5)
                button.Position = UDim2.fromScale(0.5, 0.5)

                pressable(button, 0.04)

                if config.Caption or config.Name then
                    local caption = make("TextLabel", {
                        BackgroundColor3 = Color3.new(0, 0, 0),
                        BackgroundTransparency = 0.35,
                        Text = config.Caption or config.Name,
                        TextColor3 = theme.Text,
                        TextSize = config.CaptionSize or 12,
                        Font = Enum.Font.GothamMedium,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 0, 1, -26),
                        Size = UDim2.new(1, 0, 0, 26),
                        ZIndex = 2,
                    }, button)

                    corner(caption, 6)
                end

                button.MouseButton1Click:Connect(function()
                    playSound("Click")
                    safeCallback(config.Callback)
                end)

                return {
                    Instance = button,

                    SetImage = function(_, value)
                        button.Image = normalizeImage(value)
                    end,

                    SetCaption = function(_, value)
                        local caption = button:FindFirstChildOfClass("TextLabel")
                        if caption then
                            caption.Text = tostring(value)
                        end
                    end,
                }
            end

            --// Toggle
            function section:CreateToggle(config)
                config = config or {}

                local value = config.Default == true
                local hasDescription = config.Description ~= nil
                local row = makeRow(config.Height or (hasDescription and 48 or 38))

                local label = textLabel(
                    row,
                    config.Name or "Toggle",
                    12,
                    theme.Text
                )

                if hasDescription then
                    label.Position = UDim2.fromOffset(0, 5)
                    label.Size = UDim2.new(1, -65, 0, 18)

                    local description = textLabel(row, tostring(config.Description), 10, theme.Muted)
                    description.Position = UDim2.fromOffset(0, 24)
                    description.Size = UDim2.new(1, -65, 0, 16)
                    description.TextTruncate = Enum.TextTruncate.AtEnd
                else
                    label.Size = UDim2.new(1, -65, 1, 0)
                end

                local track = make("TextButton", {
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundColor3 = value and theme.Accent or theme.Border,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(42, 23),
                }, row)

                corner(track, 20)

                local knob = make("Frame", {
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.fromOffset(17, 17),
                    Position = value
                        and UDim2.new(1, -20, 0.5, 0)
                        or UDim2.new(0, 3, 0.5, 0),
                }, track)

                corner(knob, 20)

                onAccent(function()
                    tween(track, 0.45, {
                        BackgroundColor3 = value and theme.Accent or theme.Border
                    }, Enum.EasingStyle.Quad)
                end)

                local function set(nextValue, fire)
                    value = nextValue == true

                    tween(track, 0.3, {
                        BackgroundColor3 = value and theme.Accent or theme.Border
                    }, Enum.EasingStyle.Quad)

                    -- Knob stretches while it slides, then snaps back with a bounce
                    tween(knob, 0.1, {
                        Size = UDim2.fromOffset(22, 17)
                    }, Enum.EasingStyle.Quad)

                    tween(knob, 0.4, {
                        Position = value
                            and UDim2.new(1, -20, 0.5, 0)
                            or UDim2.new(0, 3, 0.5, 0)
                    }, Enum.EasingStyle.Back)

                    tween(knob, 0.35, {
                        Size = UDim2.fromOffset(17, 17)
                    }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.1)

                    if fire ~= false then
                        safeCallback(config.Callback, value)
                    end
                end

                track.MouseButton1Click:Connect(function()
                    playSound(value and "ToggleOff" or "ToggleOn")
                    set(not value)
                end)

                return {
                    Instance = track,
                    Get = function() return value end,
                    Set = function(_, v) set(v) end,
                }
            end

            --// Slider
 function section:CreateSlider(config)
    config = config or {}

    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100

    if maximum <= minimum then
        maximum = minimum + 1
    end

    local step = tonumber(config.Increment) or 1

    if step <= 0 then step = 1 end

    -- Rounds to the nearest increment (10.001 -> 10, 10.8 -> 11 with a step of 0.5),
    -- then keeps the result inside min / max
    local function snap(raw)
        local snapped = math.floor(raw / step + 0.5) * step
        snapped = math.floor(snapped * 1000000 + 0.5) / 1000000
        return math.clamp(snapped, minimum, maximum)
    end

    local function formatValue(number)
        return tostring(math.floor(number * 100 + 0.5) / 100)
    end

    local value = math.clamp(
        tonumber(config.Default) or minimum,
        minimum,
        maximum
    )

    local row = makeRow(54)

    local label = textLabel(row, config.Name or "Slider", 12, theme.Text)
    label.Size = UDim2.new(1, -62, 0, 20)

    -- The number is a TextBox: click it, type a value, press Enter
    local valueBox = make("TextBox", {
        Text = formatValue(value),
        TextColor3 = theme.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Center,
        BackgroundColor3 = theme.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(56, 22),
    }, row)

    corner(valueBox, 6)
    local valueStroke = stroke(valueBox, theme.Border, 1)

    local bar = make("Frame", {
        BackgroundColor3 = theme.Border,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 33),
        Size = UDim2.new(1, 0, 0, 7),
    }, row)

    corner(bar, 8)

    local fill = make("Frame", {
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0),
    }, bar)

    corner(fill, 8)
    bindAccent(fill, "BackgroundColor3")

    local knob = make("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((value - minimum) / (maximum - minimum), 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
    }, bar)

    corner(knob, 20)

    local knobStroke = stroke(knob, theme.Accent, 0)
    knobStroke.Thickness = 2
    bindAccent(knobStroke, "Color")

    local draggingSlider = false
    local typing = false

    local function set(nextValue, fire)
        value = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)

        local alpha = (value - minimum) / (maximum - minimum)

        tween(fill, 0.14, { Size = UDim2.new(alpha, 0, 1, 0) }, Enum.EasingStyle.Quad)
        tween(knob, 0.14, { Position = UDim2.new(alpha, 0, 0.5, 0) }, Enum.EasingStyle.Quad)

        valueBox.Text = formatValue(value)

        if fire ~= false then
            safeCallback(config.Callback, value)
        end
    end

    local function update(input)
        if bar.AbsoluteSize.X <= 0 then return end

        local alpha = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0,
            1
        )

        local snapped = snap(minimum + (maximum - minimum) * alpha)
        local changed = snapped ~= value

        -- Tick pitch rises as the slider fills
        if changed then
            playSound("Tick", nil, 0.8 + alpha * 0.6)
        end

        set(snapped, changed)
    end

    -- Number box behaviour
    valueBox.MouseEnter:Connect(function()
        if not typing then
            tween(valueBox, 0.15, { BackgroundTransparency = 0, TextColor3 = theme.Text })
        end
    end)

    valueBox.MouseLeave:Connect(function()
        if not typing then
            tween(valueBox, 0.2, { BackgroundTransparency = 1, TextColor3 = theme.Muted })
        end
    end)

    valueBox.Focused:Connect(function()
        typing = true

        tween(valueBox, 0.2, { BackgroundTransparency = 0, TextColor3 = theme.Text })
        tween(valueStroke, 0.3, {
            Color = theme.Accent,
            Transparency = 0,
        }, Enum.EasingStyle.Quint)
    end)

    valueBox.FocusLost:Connect(function()
        typing = false

        tween(valueBox, 0.2, { BackgroundTransparency = 1, TextColor3 = theme.Muted })
        tween(valueStroke, 0.3, {
            Color = theme.Border,
            Transparency = 1,
        }, Enum.EasingStyle.Quint)

        local typed = tonumber(valueBox.Text)

        if typed and typed == typed then
            local snapped = snap(typed)
            local changed = snapped ~= value

            if changed then
                playSound("Tick")
            end

            set(snapped, changed)
            safeCallback(config.ReleaseCallback, value)
        else
            -- Not a number, put the old value back
            valueBox.Text = formatValue(value)
        end
    end)

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true

            tween(knob, 0.25, { Size = UDim2.fromOffset(18, 18) }, Enum.EasingStyle.Back)

            update(input)
        end
    end)

    local changedConnection = UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input)
        end
    end)

    local endedConnection = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if draggingSlider then
                draggingSlider = false

                tween(knob, 0.3, { Size = UDim2.fromOffset(13, 13) }, Enum.EasingStyle.Back)

                -- Fires once when you let go (handy for expensive stuff like resizing)
                safeCallback(config.ReleaseCallback, value)
            end
        end
    end)

    return {
        Get = function() return value end,
        Set = function(_, v) set(v) end,

        Destroy = function()
            changedConnection:Disconnect()
            endedConnection:Disconnect()
        end,
    }
end

            --// Viewport (spinning, draggable 3D preview)
            function section:CreateViewport(config)
                config = config or {}

                local row = makeRow(config.Height or 150)

                local viewport = make("ViewportFrame", {
                    Name = config.Name or "Viewport",
                    BackgroundColor3 = config.BackgroundColor or theme.SurfaceHover,
                    BackgroundTransparency = config.BackgroundTransparency or 0,
                    BorderSizePixel = 0,
                    Size = UDim2.fromScale(1, 1),
                    Ambient = config.Ambient or Color3.fromRGB(165, 165, 180),
                    LightColor = config.LightColor or Color3.new(1, 1, 1),
                    LightDirection = config.LightDirection or Vector3.new(-1, -1, -0.5),
                }, row)

                corner(viewport, config.Radius or 8)
                stroke(viewport, theme.Border, 0.45)

                local camera = make("Camera", {
                    FieldOfView = config.FieldOfView or 45,
                }, viewport)

                viewport.CurrentCamera = camera

                local autoRotate = config.AutoRotate ~= false
                local rotateSpeed = config.RotationSpeed or 0.7
                local draggable = config.Draggable ~= false
                local zoomable = config.Zoomable ~= false
                local zoomFactor = config.Zoom or 1

                local current
                local center = Vector3.new(0, 0, 0)
                local baseDistance = 8
                local distance = 8
                local targetDistance = 8
                local yaw = 0
                local yawVelocity = 0
                local pitch = -math.rad(config.Pitch or 14)
                local dragging = false
                local hovering = false
                local lastTick = os.clock()
                local connections = {}
                local cleaned = false

                local function cleanup()
                    if cleaned then return end
                    cleaned = true

                    for _, connection in ipairs(connections) do
                        connection:Disconnect()
                    end

                    if current then
                        current:Destroy()
                        current = nil
                    end
                end

                local function setModel(source)
                    if current then
                        current:Destroy()
                        current = nil
                    end

                    if typeof(source) ~= "Instance" then return end

                    local wasArchivable = source.Archivable
                    source.Archivable = true

                    local success, clone = pcall(function()
                        return source:Clone()
                    end)

                    source.Archivable = wasArchivable

                    if not success or not clone then
                        warn("[Nameless UI] Viewport could not clone the model")
                        return
                    end

                    -- Scripts do nothing in a viewport, drop them
                    for _, descendant in ipairs(clone:GetDescendants()) do
                        if descendant:IsA("LuaSourceContainer") then
                            descendant:Destroy()
                        end
                    end

                    if not clone:IsA("Model") and not clone:IsA("BasePart") then
                        local wrapper = Instance.new("Model")
                        clone.Parent = wrapper
                        clone = wrapper
                    end

                    local boundsCFrame, boundsSize

                    if clone:IsA("Model") then
                        boundsCFrame, boundsSize = clone:GetBoundingBox()
                    else
                        boundsCFrame, boundsSize = clone.CFrame, clone.Size
                    end

                    clone.Parent = viewport
                    current = clone

                    center = boundsCFrame.Position

                    local radius = math.max(boundsSize.Magnitude / 2, 0.5)
                    local halfFov = math.rad(camera.FieldOfView / 2)

                    baseDistance = (radius / math.sin(halfFov)) * 1.05 * zoomFactor
                    targetDistance = baseDistance

                    -- Camera glides in from far away
                    distance = baseDistance * 1.7

                    yaw = clone:FindFirstChildOfClass("Humanoid") and math.pi or 0
                    yawVelocity = 0
                end

                local function setCharacter()
                    task.spawn(function()
                        local character = player.Character or player.CharacterAdded:Wait()
                        setModel(character)
                    end)
                end

                if config.UseCharacter then
                    setCharacter()
                elseif config.Model then
                    setModel(config.Model)
                end

                table.insert(connections, viewport.InputBegan:Connect(function(input)
                    if draggable and (
                        input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch
                    ) then
                        dragging = true
                        yawVelocity = 0
                        lastTick = os.clock()
                    end
                end))

                table.insert(connections, viewport.MouseEnter:Connect(function()
                    hovering = true
                end))

                table.insert(connections, viewport.MouseLeave:Connect(function()
                    hovering = false
                end))

                table.insert(connections, UserInputService.InputChanged:Connect(function(input)
                    if dragging and (
                        input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch
                    ) then
                        local now = os.clock()
                        local elapsed = math.max(now - lastTick, 1 / 120)
                        lastTick = now

                        local deltaX = input.Delta.X * 0.012

                        yaw = yaw + deltaX
                        yawVelocity = math.clamp(deltaX / elapsed, -8, 8)
                        pitch = math.clamp(pitch - input.Delta.Y * 0.008, -1.2, 1.2)
                    elseif hovering and zoomable
                        and input.UserInputType == Enum.UserInputType.MouseWheel then
                        targetDistance = math.clamp(
                            targetDistance * (1 - input.Position.Z * 0.1),
                            baseDistance * 0.4,
                            baseDistance * 2.5
                        )
                    end
                end))

                table.insert(connections, UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end))

                table.insert(connections, RunService.RenderStepped:Connect(function(dt)
                    if not viewport:IsDescendantOf(game) then
                        cleanup()
                        return
                    end

                    if not (pageGroup.Visible and root.Visible) then
                        return
                    end

                    if not dragging then
                        -- Momentum from a throw eases into the idle spin
                        local target = autoRotate and rotateSpeed or 0
                        yawVelocity = yawVelocity + (target - yawVelocity) * math.min(1, dt * 2.5)
                        yaw = yaw + yawVelocity * dt
                    end

                    distance = distance + (targetDistance - distance) * math.min(1, dt * 6)

                    camera.CFrame = CFrame.new(center)
                        * CFrame.Angles(0, yaw, 0)
                        * CFrame.Angles(pitch, 0, 0)
                        * CFrame.new(0, 0, distance)
                end))

                table.insert(connections, viewport.Destroying:Connect(cleanup))

                return {
                    Instance = viewport,
                    Camera = camera,

                    SetModel = function(_, model)
                        setModel(model)
                    end,

                    SetCharacter = function()
                        setCharacter()
                    end,

                    SetAutoRotate = function(_, value)
                        autoRotate = value == true
                    end,

                    SetRotationSpeed = function(_, value)
                        rotateSpeed = tonumber(value) or rotateSpeed
                    end,

                    SetZoom = function(_, value)
                        targetDistance = math.clamp(
                            baseDistance * (tonumber(value) or 1),
                            baseDistance * 0.4,
                            baseDistance * 2.5
                        )
                    end,

                    Destroy = cleanup,
                }
            end

            --// Shared searchable dropdown popup
            local function createDropdownPopup(config, row, button, getOptions, isMulti, getSelected, setSelected)
                local expanded = false
                local options = getOptions()
                local popupHeight = config.PopupHeight or 180
                local searchable = config.Searchable ~= false

                local optionHolder = make("Frame", {
                    Name = isMulti and "MultiDropdownOptions" or "DropdownOptions",
                    BackgroundColor3 = theme.Surface,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Visible = false,
                    ZIndex = 150,
                }, screenGui)

                corner(optionHolder, 8)
                stroke(optionHolder, theme.Border, 0.1)

                local searchBox

                if searchable then
                    searchBox = make("TextBox", {
                        Name = "Search",
                        Text = "",
                        PlaceholderText = "Search options...",
                        PlaceholderColor3 = theme.Muted,
                        TextColor3 = theme.Text,
                        TextSize = 11,
                        Font = Enum.Font.Gotham,
                        BackgroundColor3 = theme.SurfaceHover,
                        BorderSizePixel = 0,
                        ClearTextOnFocus = false,
                        Position = UDim2.fromOffset(7, 7),
                        Size = UDim2.new(1, -14, 0, 28),
                        ZIndex = 152,
                    }, optionHolder)

                    corner(searchBox, 6)
                    addPadding(searchBox, 8, 8, 0, 0)
                end

                local optionList = make("ScrollingFrame", {
                    Name = "OptionList",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(5, searchable and 42 or 5),
                    Size = UDim2.new(1, -10, 1, searchable and -47 or -10),
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = theme.Accent,
                    ZIndex = 151,
                }, optionHolder)

                bindAccent(optionList, "ScrollBarImageColor3")

                make("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, optionList)

                local function positionPopup(skipSize)
                    if not button.Parent then return end

                    local pos = button.AbsolutePosition
                    local size = button.AbsoluteSize
                    local screenSize = screenGui.AbsoluteSize
                    local height = math.min(popupHeight, screenSize.Y - 16)

                    local y = pos.Y + size.Y + 5

                    if y + height > screenSize.Y - 8 then
                        y = pos.Y - height - 5
                    end

                    y = math.clamp(y, 4, math.max(4, screenSize.Y - height - 4))

                    local x = math.clamp(
                        pos.X,
                        4,
                        math.max(4, screenSize.X - size.X - 4)
                    )

                    optionHolder.Position = UDim2.fromOffset(x, y)

                    if not skipSize then
                        optionHolder.Size = UDim2.fromOffset(size.X, expanded and height or 0)
                    end

                    return height, size.X
                end

                local arrow = button:FindFirstChild("Arrow")
                local openToken = 0

                local function closePopup()
                    if not expanded then return end

                    expanded = false
                    openToken = openToken + 1
                    local token = openToken

                    if arrow then
                        tween(arrow, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back)
                    end

                    tween(optionHolder, 0.2, {
                        Size = UDim2.fromOffset(optionHolder.AbsoluteSize.X, 0)
                    }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

                    task.delay(0.21, function()
                        if token == openToken and not expanded then
                            optionHolder.Visible = false
                        end
                    end)
                end

                -- Dropdown button hover
                button.MouseEnter:Connect(function()
                    tween(button, 0.2, {
                        BackgroundColor3 = theme.SurfaceHover:Lerp(Color3.new(1, 1, 1), 0.06)
                    })
                end)

                button.MouseLeave:Connect(function()
                    tween(button, 0.2, { BackgroundColor3 = theme.SurfaceHover })
                end)

                local function rebuildOptions(animateIn)
                    for _, child in ipairs(optionList:GetChildren()) do
                        if child:IsA("TextButton") then
                            child:Destroy()
                        end
                    end

                    options = getOptions()

                    local query = searchBox and searchBox.Text:lower() or ""

                    for index, option in ipairs(options) do
                        local optionText = tostring(option)

                        if query == "" or optionText:lower():find(query, 1, true) then
                            local optionButton = make("TextButton", {
                                Name = "Option_" .. index,
                                Text = "",
                                BackgroundColor3 = theme.Surface,
                                BorderSizePixel = 0,
                                Size = UDim2.new(1, 0, 0, 29),
                                LayoutOrder = index,
                                AutoButtonColor = false,
                                ZIndex = 152,
                            }, optionList)

                            local selected = getSelected(option)

                            local optionLabel = textLabel(
                                optionButton,
                                (isMulti and (selected and "✓  " or "○  ") or "") .. optionText,
                                11,
                                selected and theme.Accent or theme.Text
                            )

                            optionLabel.Position = UDim2.fromOffset(8, 0)
                            optionLabel.Size = UDim2.new(1, -16, 1, 0)
                            optionLabel.ZIndex = 153

                            -- Options fade in one after another when the list opens
                            if animateIn and index <= 10 then
                                optionLabel.TextTransparency = 1

                                tween(optionLabel, 0.3, {
                                    TextTransparency = 0
                                }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.04 + index * 0.025)
                            end

                            optionButton.MouseButton1Click:Connect(function()
                                playSound("Select")
                                setSelected(option)
                                rebuildOptions()

                                if not isMulti then
                                    closePopup()
                                end
                            end)

                            optionButton.MouseEnter:Connect(function()
                                tween(optionButton, 0.15, { BackgroundColor3 = theme.SurfaceHover })
                            end)

                            optionButton.MouseLeave:Connect(function()
                                tween(optionButton, 0.15, { BackgroundColor3 = theme.Surface })
                            end)
                        end
                    end
                end

                if searchBox then
                    searchBox:GetPropertyChangedSignal("Text"):Connect(rebuildOptions)
                end

                local positionConnection = button:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                    if expanded then positionPopup() end
                end)

                local sizeConnection = button:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if expanded then positionPopup() end
                end)

                local function openPopup()
                    playSound("DropdownOpen")
                    expanded = true
                    openToken = openToken + 1
                    optionHolder.Visible = true

                    if searchBox then searchBox.Text = "" end

                    rebuildOptions(true)

                    local height, width = positionPopup(true)

                    if height then
                        optionHolder.Size = UDim2.fromOffset(width, 0)

                        tween(optionHolder, 0.35, {
                            Size = UDim2.fromOffset(width, height)
                        }, Enum.EasingStyle.Quint)
                    end

                    if arrow then
                        tween(arrow, 0.4, { Rotation = 180 }, Enum.EasingStyle.Back)
                    end
                end

                local function togglePopup()
                    if expanded then
                        playSound("DropdownClose")
                        closePopup()
                    else
                        openPopup()
                    end
                end

                button.MouseButton1Click:Connect(togglePopup)

                local function destroyPopup()
                    closePopup()

                    if positionConnection then positionConnection:Disconnect() end
                    if sizeConnection then sizeConnection:Disconnect() end

                    if optionHolder.Parent then
                        optionHolder:Destroy()
                    end
                end

                button.Destroying:Connect(destroyPopup)

                return {
                    Refresh = function()
                        rebuildOptions()
                    end,

                    Close = closePopup,
                    Destroy = destroyPopup,
                    Popup = optionHolder,
                }
            end

            --// Single Dropdown
            function section:CreateDropdown(config)
                config = config or {}

                local options = config.Options or {}
                local selected = config.Default
                local row = makeRow(38)

                local button = make("TextButton", {
                    Text = "",
                    BackgroundColor3 = theme.SurfaceHover,
                    BorderSizePixel = 0,
                    Size = UDim2.fromScale(1, 1),
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, row)

                corner(button, 7)

                local label = textLabel(
                    button,
                    config.Name or "Dropdown",
                    11,
                    theme.Muted
                )

                label.Position = UDim2.fromOffset(10, 2)
                label.Size = UDim2.new(1, -20, 0, 15)
                label.ZIndex = 4

                local choice = textLabel(
                    button,
                    selected and tostring(selected) or "Select an option",
                    12,
                    theme.Text
                )

                choice.Position = UDim2.fromOffset(10, 17)
                choice.Size = UDim2.new(1, -35, 0, 17)
                choice.ZIndex = 4

                local arrowAsset = Nameless:GetIcon("chevron-down")

                if arrowAsset then
                    make("ImageLabel", {
                        Name = "Arrow",
                        BackgroundTransparency = 1,
                        Image = arrowAsset,
                        ImageColor3 = theme.Muted,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(1, -17, 0.5, 0),
                        Size = UDim2.fromOffset(16, 16),
                        ZIndex = 4,
                    }, button)
                else
                    local arrow = textLabel(button, "⌄", 15, theme.Muted)
                    arrow.Name = "Arrow"
                    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
                    arrow.Position = UDim2.new(1, -17, 0.5, -2)
                    arrow.Size = UDim2.fromOffset(18, 22)
                    arrow.TextXAlignment = Enum.TextXAlignment.Center
                    arrow.ZIndex = 4
                end

                local popup = createDropdownPopup(
                    config,
                    row,
                    button,
                    function() return options end,
                    false,
                    function(option) return selected == option end,
                    function(option)
                        selected = option
                        choice.Text = tostring(option)
                        safeCallback(config.Callback, option)
                    end
                )

                return {
                    Get = function()
                        return selected
                    end,

                    Set = function(_, value)
                        selected = value
                        choice.Text = value ~= nil and tostring(value) or "Select an option"
                    end,

                    Refresh = function(_, newOptions)
                        options = newOptions or {}
                        popup.Refresh()
                    end,

                    Destroy = popup.Destroy,
                }
            end

            --// Multi Dropdown
            function section:CreateMultiDropdown(config)
                config = config or {}

                local options = config.Options or {}
                local selected = {}

                if typeof(config.Default) == "table" then
                    for _, value in ipairs(config.Default) do
                        selected[value] = true
                    end
                end

                local row = makeRow(38)

                local button = make("TextButton", {
                    Text = "",
                    BackgroundColor3 = theme.SurfaceHover,
                    BorderSizePixel = 0,
                    Size = UDim2.fromScale(1, 1),
                    AutoButtonColor = false,
                    ZIndex = 3,
                }, row)

                corner(button, 7)

                local label = textLabel(
                    button,
                    config.Name or "Multi Dropdown",
                    11,
                    theme.Muted
                )

                label.Position = UDim2.fromOffset(10, 2)
                label.Size = UDim2.new(1, -20, 0, 15)
                label.ZIndex = 4

                local choice = textLabel(
                    button,
                    "Select options",
                    12,
                    theme.Text
                )

                choice.Position = UDim2.fromOffset(10, 17)
                choice.Size = UDim2.new(1, -35, 0, 17)
                choice.ZIndex = 4

                local arrowAsset = Nameless:GetIcon("chevron-down")

                if arrowAsset then
                    make("ImageLabel", {
                        Name = "Arrow",
                        BackgroundTransparency = 1,
                        Image = arrowAsset,
                        ImageColor3 = theme.Muted,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(1, -17, 0.5, 0),
                        Size = UDim2.fromOffset(16, 16),
                        ZIndex = 4,
                    }, button)
                else
                    local arrow = textLabel(button, "⌄", 15, theme.Muted)
                    arrow.Name = "Arrow"
                    arrow.AnchorPoint = Vector2.new(0.5, 0.5)
                    arrow.Position = UDim2.new(1, -17, 0.5, -2)
                    arrow.Size = UDim2.fromOffset(18, 22)
                    arrow.TextXAlignment = Enum.TextXAlignment.Center
                    arrow.ZIndex = 4
                end

                local function getSelectedArray()
                    local result = {}

                    for _, option in ipairs(options) do
                        if selected[option] then
                            table.insert(result, option)
                        end
                    end

                    return result
                end

                local function updateText()
                    local values = getSelectedArray()

                    if #values == 0 then
                        choice.Text = "Select options"
                    elseif #values <= 2 then
                        choice.Text = table.concat(values, ", ")
                    else
                        choice.Text = #values .. " options selected"
                    end
                end

                updateText()

                local popup = createDropdownPopup(
                    config,
                    row,
                    button,
                    function() return options end,
                    true,
                    function(option) return selected[option] == true end,
                    function(option)
                        selected[option] = not selected[option] or nil
                        updateText()
                        safeCallback(config.Callback, getSelectedArray())
                    end
                )

                return {
                    Get = function()
                        return getSelectedArray()
                    end,

                    Set = function(_, values)
                        selected = {}

                        if typeof(values) == "table" then
                            for _, value in ipairs(values) do
                                selected[value] = true
                            end
                        end

                        updateText()
                        popup.Refresh()
                    end,

                    Refresh = function(_, newOptions)
                        options = newOptions or {}
                        updateText()
                        popup.Refresh()
                    end,

                    Clear = function()
                        selected = {}
                        updateText()
                        popup.Refresh()
                        safeCallback(config.Callback, {})
                    end,

                    Destroy = popup.Destroy,
                }
            end

            --// Input
            function section:CreateInput(config)
                config = config or {}

                local row = makeRow(38)

                local box = make("TextBox", {
                    Text = config.Default or "",
                    PlaceholderText = config.Placeholder or config.Name or "Enter text...",
                    PlaceholderColor3 = theme.Muted,
                    TextColor3 = theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.Gotham,
                    BackgroundColor3 = theme.SurfaceHover,
                    BorderSizePixel = 0,
                    ClearTextOnFocus = false,
                    Size = UDim2.fromScale(1, 1),
                }, row)

                corner(box, 7)
                addPadding(box, 10, 10, 0, 0)

                local boxStroke = stroke(box, theme.Border, 0.5)

                box.Focused:Connect(function()
                    tween(boxStroke, 0.3, {
                        Color = theme.Accent,
                        Transparency = 0,
                    }, Enum.EasingStyle.Quint)
                end)

                box.FocusLost:Connect(function(enterPressed)
                    tween(boxStroke, 0.3, {
                        Color = theme.Border,
                        Transparency = 0.5,
                    }, Enum.EasingStyle.Quint)

                    safeCallback(config.Callback, box.Text, enterPressed)
                end)

                return {
                    Instance = box,

                    Get = function()
                        return box.Text
                    end,

                    Set = function(_, value)
                        box.Text = tostring(value)
                    end,
                }
            end

            --// Keybind
            function section:CreateKeybind(config)
                config = config or {}

                local key = config.Default or Enum.KeyCode.RightShift
                local listening = false

                local row = makeRow(36)

                local label = textLabel(
                    row,
                    config.Name or "Keybind",
                    12,
                    theme.Text
                )

                label.Size = UDim2.new(1, -110, 1, 0)

                local button = make("TextButton", {
                    Text = key.Name,
                    TextColor3 = theme.Text,
                    TextSize = 11,
                    Font = Enum.Font.GothamMedium,
                    BackgroundColor3 = theme.SurfaceHover,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(100, 28),
                    AutoButtonColor = false,
                }, row)

                corner(button, 6)

                pressable(button, 0.05)

                button.MouseButton1Click:Connect(function()
                    listening = true
                    playSound("Click")
                    button.Text = "Press a key..."

                    tween(button, 0.25, {
                        BackgroundColor3 = theme.Accent
                    }, Enum.EasingStyle.Quad)
                end)

                local connection = UserInputService.InputBegan:Connect(function(input, processed)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = input.KeyCode
                            button.Text = key.Name
                            listening = false
                            playSound("KeybindSet")

                            tween(button, 0.3, {
                                BackgroundColor3 = theme.SurfaceHover
                            }, Enum.EasingStyle.Quad)
                        end
                    elseif not processed and input.KeyCode == key then
                        safeCallback(config.Callback, key)
                    end
                end)

                return {
                    Get = function() return key end,

                    Set = function(_, newKey)
                        if typeof(newKey) == "EnumItem"
                            and newKey.EnumType == Enum.KeyCode then
                            key = newKey
                            button.Text = key.Name
                        end
                    end,

                    Destroy = function()
                        connection:Disconnect()
                    end,
                }
            end

            table.insert(tab.Sections, section)

            return section
        end

        if not isInternal then
            table.insert(self.Tabs, tab)
        end

        tabButton.MouseButton1Click:Connect(function()
            tab:Select()
        end)

        tabButton.MouseEnter:Connect(function()
            if window.ActiveTab ~= tab then
                tween(tabButton, 0.12, {
                    BackgroundColor3 = theme.Surface
                })
            end
        end)

        tabButton.MouseLeave:Connect(function()
            if window.ActiveTab ~= tab then
                tween(tabButton, 0.12, {
                    BackgroundColor3 = theme.Sidebar
                })
            end
        end)

        if not isInternal and #self.Tabs == 1 then
            tab:Select()
        end

        return tab
    end

    --// Live accent updating
    local function applyAccent()
        for _, refresh in ipairs(accentRefreshers) do
            pcall(refresh)
        end

        local active = window.ActiveTab

        if active and not settingsOpen then
            paintTab(active, true)
        end

        updateCog()
    end

    function window:SetAccent(color)
        theme.Accent = color
        DEFAULT_THEME.Accent = color
        applyAccent()
    end

    --// Settings screen (not a real tab, opened with the cog)
    settingsTab = window:CreateTab({
        Name = "Settings",
        Icon = "settings",
        Description = "Make it yours. Saved automatically.",
        Internal = true,
    })

    window.SettingsTab = settingsTab

    local profileSection = settingsTab:CreateSection("Profile")

    profileSection:CreateToggle({
        Name = "Show player name",
        Default = Data.ShowPlayerName,
        Callback = function(value)
            Data.ShowPlayerName = value
            saveData()
            refreshProfile(true)
        end,
    })

    local audioSection = settingsTab:CreateSection("Audio")

    window.MuteToggle = audioSection:CreateToggle({
        Name = "Mute sounds",
        Default = Data.MuteSounds,
        Callback = function(muted)
            Data.MuteSounds = muted
            saveData()

            if not muted then
                playSound("Click")
            end
        end,
    })

    local appearanceSection = settingsTab:CreateSection("Appearance")

    -- Switches accent + background tint together, fading every colour smoothly
local themeToken = 0

function window:SetThemePreset(name)
    local preset = THEME_PRESETS[name]

    if not preset then return end

    themeToken = themeToken + 1
    local token = themeToken

    local tintKeys = { "Background", "Surface", "SurfaceHover", "Sidebar", "Border" }
    local old = {}

    for _, key in ipairs(tintKeys) do
        old[key] = theme[key]
    end

    -- Tolerance instead of exact equality (tweened colors are often a hair off)
    local function sameColor(a, b)
        return math.abs(a.R - b.R) < 0.005
            and math.abs(a.G - b.G) < 0.005
            and math.abs(a.B - b.B) < 0.005
    end

    local function retint(color)
        for _, key in ipairs(tintKeys) do
            if sameColor(color, old[key]) then
                return preset[key]
            end
        end

        return nil
    end

    local function applyTint(animated)
        for _, object in ipairs(screenGui:GetDescendants()) do
            local property

            if object:IsA("GuiObject") then
                property = "BackgroundColor3"
            elseif object:IsA("UIStroke") then
                property = "Color"
            end

            if property then
                local newColor = retint(object[property])

                if newColor then
                    if animated then
                        tween(object, 0.5, { [property] = newColor }, Enum.EasingStyle.Quad)
                    else
                        object[property] = newColor
                    end
                end
            end
        end
    end

    applyTint(true)

    for _, key in ipairs(tintKeys) do
        theme[key] = preset[key]
        DEFAULT_THEME[key] = preset[key]
    end

    -- Second pass: catches anything that was mid-hover-tween toward the old color
    task.delay(0.6, function()
        if token == themeToken and not destroyed then
            applyTint(false)
        end
    end)

    window:SetAccent(preset.Accent)
end

    appearanceSection:CreateDropdown({
        Name = "Theme color",
        Options = THEME_ORDER,
        Default = Data.Theme,
        Searchable = false,
        PopupHeight = 150,
        Callback = function(name)
            if THEME_PRESETS[name] then
                Data.Theme = name
                saveData()
                playSound("Theme")
                window:SetThemePreset(name)
            end
        end,
    })

appearanceSection:CreateSlider({
    Name = "Window size (%)",
    Min = 50,
    Max = 150,
    Default = Data.WindowScale,
    Increment = 5,
    ReleaseCallback = function(percent)
        Data.WindowScale = percent
        saveData()

        userScale = percent / 100

        -- Really resize the window, and scale the contents inside it
        tween(innerScale, 0.35, { Scale = userScale }, Enum.EasingStyle.Quint)
        tween(root, 0.35, { Size = scaledSize(userScale) }, Enum.EasingStyle.Quint)

        -- Pull the window back if it ended up too far off screen
        task.delay(0.4, function()
            if not destroyed then
                root.Position = clampedWindowPosition(root.Position, Vector2.new(0, 0))
            end
        end)
    end,
})

    local function setSettingsOpen(open)
        if open == settingsOpen then return end

        playSound(open and "Settings" or "SettingsBack")

        if open then
            for _, other in ipairs(window.Tabs) do
                hidePage(other.Page)
                paintTab(other, false)
            end

            settingsOpen = true
            playPageIn(settingsTab)
        else
            local active = window.ActiveTab

            settingsOpen = false
            hidePage(settingsTab.Page)

            if active then
                paintTab(active, true)
                playPageIn(active)
            end
        end

        updateCog()
    end

    cog.MouseButton1Click:Connect(function()
        setSettingsOpen(not settingsOpen)
    end)

    function window:OpenSettings()
        setSettingsOpen(true)
    end

    function window:CloseSettings()
        setSettingsOpen(false)
    end

    task.delay(0.8, function()
        if destroyed then return end

        windowReady = true
        loadedEvent:Fire(window)
    end)

    task.delay(1, function()
        if not destroyed then
            updateDragBar()
        end
    end)

    return window
end

return setmetatable({}, Nameless)
