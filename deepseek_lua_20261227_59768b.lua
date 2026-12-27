print("[Rect Autobuild] loading...")

local Players    = game:GetService("Players")
local UIS        = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LP         = Players.LocalPlayer
local PG         = LP:WaitForChild("PlayerGui")

local old = PG:FindFirstChild("RectAutobuild")
if old then old:Destroy() end

_G.stopautobuild = false
local building = false

local CONFIG = {
    BUILD_HEIGHT_OFFSET      = 12,
    LATERAL_OFFSET           = 8,
    MAX_RETRY_ROUNDS         = 4,
    RESIZE_TIMEOUT           = 1.0,
    DELETE_TIMEOUT           = 0.6,
    ADJ_WAIT                 = 0,
    TERRAIN_WAIT             = 0,
    RESIZE_WAIT              = 0,
    AUTO_BUILD_DELAY         = 0.05,
    ALREADY_THERE_TOLERANCE  = 1.5,
    NO_TELEPORT_RADIUS       = 20,
    CLUSTER_RADIUS           = 16,
    YIELD_BATCH              = 8,
    FAIL_THRESHOLD           = 2,
    ROW_BY_ROW               = true,
    ROW_PAUSE                = 0,
    PROGRESSIVE_DELAY_PER_STUD = 0,
    PROGRESSIVE_DELAY_MAX    = 0,
    DEFAULT_DELAY            = 0,
}

local cornerMode = "off"
local corners = {}
local cornerMarkers = {}
local markerFolder = nil
local manualBase = nil
local buildSource = "rect"

local gui = Instance.new("ScreenGui")
gui.Name = "RectAutobuild"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = PG

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 320, 0, 796)
main.Position = UDim2.new(0.5, -160, 0.5, -398)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

do
    local d, s, p
    main.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            d, s, p = true, i.Position, main.Position
        end
    end)
    main.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then d = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if d and (i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch) then
            local dd = i.Position - s
            main.Position = UDim2.new(p.X.Scale, p.X.Offset + dd.X,
                                      p.Y.Scale, p.Y.Offset + dd.Y)
        end
    end)
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Rect Autobuild"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -32, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 40)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

local sourceRow = Instance.new("Frame")
sourceRow.Size = UDim2.new(1, -24, 0, 26)
sourceRow.Position = UDim2.new(0, 12, 0, 36)
sourceRow.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
sourceRow.BorderSizePixel = 0
sourceRow.Parent = main
Instance.new("UICorner", sourceRow).CornerRadius = UDim.new(0, 6)

local rectSrcBtn = Instance.new("TextButton")
rectSrcBtn.Size = UDim2.new(0.5, 0, 1, 0)
rectSrcBtn.Position = UDim2.new(0, 0, 0, 0)
rectSrcBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 220)
rectSrcBtn.BorderSizePixel = 0
rectSrcBtn.Text = "Rectangle"
rectSrcBtn.TextColor3 = Color3.fromRGB(255,255,255)
rectSrcBtn.Font = Enum.Font.GothamBold
rectSrcBtn.TextSize = 12
rectSrcBtn.Parent = sourceRow
Instance.new("UICorner", rectSrcBtn).CornerRadius = UDim.new(0, 6)

local impSrcBtn = Instance.new("TextButton")
impSrcBtn.Size = UDim2.new(0.5, 0, 1, 0)
impSrcBtn.Position = UDim2.new(0.5, 0, 0, 0)
impSrcBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
impSrcBtn.BorderSizePixel = 0
impSrcBtn.Text = "Import"
impSrcBtn.TextColor3 = Color3.fromRGB(255,255,255)
impSrcBtn.Font = Enum.Font.GothamBold
impSrcBtn.TextSize = 12
impSrcBtn.Parent = sourceRow
Instance.new("UICorner", impSrcBtn).CornerRadius = UDim.new(0, 6)

local function makeInput(label, default, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 150, 0, 28)
    l.Position = UDim2.new(0, 12, 0, y)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(220,220,220)
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = main

    local b = Instance.new("TextBox")
    b.Size = UDim2.new(0, 130, 0, 28)
    b.Position = UDim2.new(1, -142, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    b.BorderSizePixel = 0
    b.Text = default
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Font = Enum.Font.Code
    b.TextSize = 13
    b.ClearTextOnFocus = false
    b.Parent = main
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    return b
end

local wBox     = makeInput("Width (X, studs)",   "20", 70)
local hBox     = makeInput("Height (Y, studs)",  "16", 100)
local dBox     = makeInput("Depth (Z, studs)",   "20", 130)
local bsBox    = makeInput("Block size (1-4)",   "4",  160)
local distBox  = makeInput("Distance from you",  "16", 190)
local delayBox = makeInput("Delay/block (sec)",  tostring(CONFIG.DEFAULT_DELAY), 220)

local importLbl = Instance.new("TextLabel")
importLbl.Size = UDim2.new(1, -24, 0, 18)
importLbl.Position = UDim2.new(0, 12, 0, 252)
importLbl.BackgroundTransparency = 1
importLbl.Text = "Build string (paste from Save):"
importLbl.TextColor3 = Color3.fromRGB(200,200,200)
importLbl.Font = Enum.Font.Gotham
importLbl.TextSize = 11
importLbl.TextXAlignment = Enum.TextXAlignment.Left
importLbl.Parent = main

local importBox = Instance.new("TextBox")
importBox.Size = UDim2.new(1, -24, 0, 60)
importBox.Position = UDim2.new(0, 12, 0, 270)
importBox.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
importBox.BorderSizePixel = 0
importBox.Text = ""
importBox.PlaceholderText = "|RRGGBB!4,4,4.10.0,0.0,10.0.|"
importBox.TextColor3 = Color3.fromRGB(255,255,255)
importBox.PlaceholderColor3 = Color3.fromRGB(120,120,130)
importBox.Font = Enum.Font.Code
importBox.TextSize = 11
importBox.TextWrapped = true
importBox.TextXAlignment = Enum.TextXAlignment.Left
importBox.TextYAlignment = Enum.TextYAlignment.Top
importBox.MultiLine = true
importBox.ClearTextOnFocus = false
importBox.Parent = main
Instance.new("UICorner", importBox).CornerRadius = UDim.new(0, 5)
do
    local p = Instance.new("UIPadding", importBox)
    p.PaddingTop = UDim.new(0, 3)
    p.PaddingLeft = UDim.new(0, 3)
end

local function setSource(s)
    buildSource = s
    local isRect = (s == "rect")
    rectSrcBtn.BackgroundColor3 = isRect and Color3.fromRGB(0, 130, 220)
                                          or Color3.fromRGB(40, 40, 50)
    impSrcBtn.BackgroundColor3  = isRect and Color3.fromRGB(40, 40, 50)
                                          or Color3.fromRGB(0, 130, 220)
    for _, c in ipairs({wBox, hBox, dBox, bsBox, distBox}) do c.Visible = isRect end
    for _, c in ipairs(main:GetChildren()) do
        if c:IsA("TextLabel") and (c.Text:match("studs") or c.Text:match("Distance")) then
            c.Visible = isRect
        end
    end
    importLbl.Visible = not isRect
    importBox.Visible = not isRect
end
rectSrcBtn.MouseButton1Click:Connect(function() setSource("rect") end)
impSrcBtn.MouseButton1Click:Connect(function() setSource("import") end)

local speedLbl = Instance.new("TextLabel")
speedLbl.Size = UDim2.new(1, -24, 0, 18)
speedLbl.Position = UDim2.new(0, 12, 0, 340)
speedLbl.BackgroundTransparency = 1
speedLbl.Text = "Speed preset:"
speedLbl.TextColor3 = Color3.fromRGB(200,200,200)
speedLbl.Font = Enum.Font.Gotham
speedLbl.TextSize = 11
speedLbl.TextXAlignment = Enum.TextXAlignment.Left
speedLbl.Parent = main

local speedRow = Instance.new("Frame")
speedRow.Size = UDim2.new(1, -24, 0, 26)
speedRow.Position = UDim2.new(0, 12, 0, 358)
speedRow.BackgroundTransparency = 1
speedRow.Parent = main
local srl = Instance.new("UIListLayout", speedRow)
srl.FillDirection = Enum.FillDirection.Horizontal
srl.Padding = UDim.new(0, 4)

local presets = {
    { name = "Slow",   delay = 0.06  },
    { name = "Normal", delay = 0.02  },
    { name = "Fast",   delay = 0.008 },
    { name = "Insane", delay = 0.0   },
}
local function makeSpeedBtn(p, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 68, 0, 26)
    b.Position = UDim2.new(0, x, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
    b.BorderSizePixel = 0
    b.Text = p.name
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.Parent = speedRow
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    b.MouseButton1Click:Connect(function()
        delayBox.Text = tostring(p.delay)
        for _, c in ipairs(speedRow:GetChildren()) do
            if c:IsA("TextButton") then
                c.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
            end
        end
        b.BackgroundColor3 = Color3.fromRGB(0, 130, 220)
    end)
    return b
end
makeSpeedBtn(presets[1], 0)
makeSpeedBtn(presets[2], 72)
makeSpeedBtn(presets[3], 144)
makeSpeedBtn(presets[4], 216)
delayBox.Text = tostring(CONFIG.DEFAULT_DELAY)

local cornerLbl = Instance.new("TextLabel")
cornerLbl.Size = UDim2.new(1, -24, 0, 16)
cornerLbl.Position = UDim2.new(0, 12, 0, 390)
cornerLbl.BackgroundTransparency = 1
cornerLbl.Text = "Corner pick: click ground after enabling"
cornerLbl.TextColor3 = Color3.fromRGB(200,200,200)
cornerLbl.Font = Enum.Font.Gotham
cornerLbl.TextSize = 11
cornerLbl.TextXAlignment = Enum.TextXAlignment.Left
cornerLbl.Parent = main

local cornerBtn = Instance.new("TextButton")
cornerBtn.Size = UDim2.new(0, 210, 0, 28)
cornerBtn.Position = UDim2.new(0, 12, 0, 408)
cornerBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
cornerBtn.BorderSizePixel = 0
cornerBtn.Text = "Corner Mode: OFF"
cornerBtn.TextColor3 = Color3.fromRGB(255,255,255)
cornerBtn.Font = Enum.Font.Gotham
cornerBtn.TextSize = 12
cornerBtn.Parent = main
Instance.new("UICorner", cornerBtn).CornerRadius = UDim.new(0, 6)

local clearCornersBtn = Instance.new("TextButton")
clearCornersBtn.Size = UDim2.new(0, 74, 0, 28)
clearCornersBtn.Position = UDim2.new(1, -86, 0, 408)
clearCornersBtn.BackgroundColor3 = Color3.fromRGB(120, 80, 40)
clearCornersBtn.BorderSizePixel = 0
clearCornersBtn.Text = "Clear Pts"
clearCornersBtn.TextColor3 = Color3.fromRGB(255,255,255)
clearCornersBtn.Font = Enum.Font.Gotham
clearCornersBtn.TextSize = 11
clearCornersBtn.Parent = main
Instance.new("UICorner", clearCornersBtn).CornerRadius = UDim.new(0, 6)

local placeOnOthersBtn = Instance.new("TextButton")
placeOnOthersBtn.Size = UDim2.new(1, -24, 0, 30)
placeOnOthersBtn.Position = UDim2.new(0, 12, 0, 442)
placeOnOthersBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 90)
placeOnOthersBtn.BorderSizePixel = 0
placeOnOthersBtn.Text = "Place on Others: ON (no resize needed)"
placeOnOthersBtn.TextColor3 = Color3.fromRGB(255,255,255)
placeOnOthersBtn.Font = Enum.Font.GothamBold
placeOnOthersBtn.TextSize = 12
placeOnOthersBtn.Parent = main
Instance.new("UICorner", placeOnOthersBtn).CornerRadius = UDim.new(0, 6)

local placeOnOthers = true
placeOnOthersBtn.MouseButton1Click:Connect(function()
    placeOnOthers = not placeOnOthers
    placeOnOthersBtn.BackgroundColor3 = placeOnOthers
        and Color3.fromRGB(0, 140, 90) or Color3.fromRGB(90, 60, 60)
    placeOnOthersBtn.Text = placeOnOthers
        and "Place on Others: ON (no resize needed)"
        or  "Place on Others: OFF (uses Shape)"
end)

local autoDeleteBtn = Instance.new("TextButton")
autoDeleteBtn.Size = UDim2.new(1, -24, 0, 30)
autoDeleteBtn.Position = UDim2.new(0, 12, 0, 476)
autoDeleteBtn.BackgroundColor3 = Color3.fromRGB(180, 70, 60)
autoDeleteBtn.BorderSizePixel = 0
autoDeleteBtn.Text = "Auto-Delete Wrong Size: ON"
autoDeleteBtn.TextColor3 = Color3.fromRGB(255,255,255)
autoDeleteBtn.Font = Enum.Font.GothamBold
autoDeleteBtn.TextSize = 12
autoDeleteBtn.Parent = main
Instance.new("UICorner", autoDeleteBtn).CornerRadius = UDim.new(0, 6)

local autoDelete = true
autoDeleteBtn.MouseButton1Click:Connect(function()
    autoDelete = not autoDelete
    autoDeleteBtn.BackgroundColor3 = autoDelete
        and Color3.fromRGB(180, 70, 60) or Color3.fromRGB(90, 60, 60)
    autoDeleteBtn.Text = autoDelete
        and "Auto-Delete Wrong Size: ON"
        or  "Auto-Delete Wrong Size: OFF (resize instead)"
end)

local autoBuildBtn = Instance.new("TextButton")
autoBuildBtn.Size = UDim2.new(1, -24, 0, 30)
autoBuildBtn.Position = UDim2.new(0, 12, 0, 510)
autoBuildBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
autoBuildBtn.BorderSizePixel = 0
autoBuildBtn.Text = "Auto-Build: ON (fires after you drop preview)"
autoBuildBtn.TextColor3 = Color3.fromRGB(255,255,255)
autoBuildBtn.Font = Enum.Font.GothamBold
autoBuildBtn.TextSize = 12
autoBuildBtn.Parent = main
Instance.new("UICorner", autoBuildBtn).CornerRadius = UDim.new(0, 6)

local autoBuild = true
autoBuildBtn.MouseButton1Click:Connect(function()
    autoBuild = not autoBuild
    autoBuildBtn.BackgroundColor3 = autoBuild
        and Color3.fromRGB(0, 150, 200) or Color3.fromRGB(70, 70, 80)
    autoBuildBtn.Text = autoBuild
        and "Auto-Build: ON (fires after you drop preview)"
        or  "Auto-Build: OFF (manual only)"
end)

local muted = false
local savedVolumes = {}
local soundWatcherConn
local function muteSound(s)
    if not savedVolumes[s] then savedVolumes[s] = s.Volume end
    s.Volume = 0; s.Playing = false
end
local function unmuteSound(s) s.Volume = savedVolumes[s] or 1 end
local function muteAll()
    muted = true; savedVolumes = {}
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("Sound") then pcall(muteSound, d) end
    end
    if soundWatcherConn then soundWatcherConn:Disconnect() end
    soundWatcherConn = game.DescendantAdded:Connect(function(d)
        if muted and d:IsA("Sound") then pcall(muteSound, d) end
    end)
end
local function unmuteAll()
    muted = false
    if soundWatcherConn then soundWatcherConn:Disconnect() soundWatcherConn = nil end
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("Sound") then pcall(unmuteSound, d) end
    end
    savedVolumes = {}
end

local muteBtn = Instance.new("TextButton")
muteBtn.Size = UDim2.new(1, -24, 0, 28)
muteBtn.Position = UDim2.new(0, 12, 0, 544)
muteBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
muteBtn.BorderSizePixel = 0
muteBtn.Text = "Mute All Sounds: OFF"
muteBtn.TextColor3 = Color3.fromRGB(255,255,255)
muteBtn.Font = Enum.Font.Gotham
muteBtn.TextSize = 12
muteBtn.Parent = main
Instance.new("UICorner", muteBtn).CornerRadius = UDim.new(0, 6)
muteBtn.MouseButton1Click:Connect(function()
    if muted then
        pcall(unmuteAll)
        muteBtn.Text = "Mute All Sounds: OFF"
        muteBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    else
        pcall(muteAll)
        muteBtn.Text = "Mute All Sounds: ON"
        muteBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    end
end)

local hollowBtn = Instance.new("TextButton")
hollowBtn.Size = UDim2.new(1, -24, 0, 28)
hollowBtn.Position = UDim2.new(0, 12, 0, 576)
hollowBtn.BackgroundColor3 = Color3.fromRGB(60, 120, 60)
hollowBtn.BorderSizePixel = 0
hollowBtn.Text = "Mode: Hollow (walls only)"
hollowBtn.TextColor3 = Color3.fromRGB(255,255,255)
hollowBtn.Font = Enum.Font.Gotham
hollowBtn.TextSize = 12
hollowBtn.Parent = main
Instance.new("UICorner", hollowBtn).CornerRadius = UDim.new(0, 6)

local hollow = true
hollowBtn.MouseButton1Click:Connect(function()
    hollow = not hollow
    hollowBtn.Text = hollow and "Mode: Hollow (walls only)" or "Mode: Solid (filled)"
    hollowBtn.BackgroundColor3 = hollow and Color3.fromRGB(60,120,60)
                                       or  Color3.fromRGB(120,60,60)
end)

local previewRow = Instance.new("Frame")
previewRow.Size = UDim2.new(1, -24, 0, 30)
previewRow.Position = UDim2.new(0, 12, 0, 610)
previewRow.BackgroundTransparency = 1
previewRow.Parent = main

local previewBtn = Instance.new("TextButton")
previewBtn.Size = UDim2.new(0, 200, 0, 30)
previewBtn.Position = UDim2.new(0, 0, 0, 0)
previewBtn.BackgroundColor3 = Color3.fromRGB(60, 90, 150)
previewBtn.BorderSizePixel = 0
previewBtn.Text = "PREVIEW + Drag"
previewBtn.TextColor3 = Color3.fromRGB(255,255,255)
previewBtn.Font = Enum.Font.GothamBold
previewBtn.TextSize = 12
previewBtn.Parent = previewRow
Instance.new("UICorner", previewBtn).CornerRadius = UDim.new(0, 6)

local rotateBtn = Instance.new("TextButton")
rotateBtn.Size = UDim2.new(0, 84, 0, 30)
rotateBtn.Position = UDim2.new(1, -84, 0, 0)
rotateBtn.BackgroundColor3 = Color3.fromRGB(150, 90, 180)
rotateBtn.BorderSizePixel = 0
rotateBtn.Text = "Rotate 90°"
rotateBtn.TextColor3 = Color3.fromRGB(255,255,255)
rotateBtn.Font = Enum.Font.GothamBold
rotateBtn.TextSize = 12
rotateBtn.Parent = previewRow
Instance.new("UICorner", rotateBtn).CornerRadius = UDim.new(0, 6)

local buildBtn = Instance.new("TextButton")
buildBtn.Size = UDim2.new(1, -24, 0, 44)
buildBtn.Position = UDim2.new(0, 12, 0, 646)
buildBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
buildBtn.BorderSizePixel = 0
buildBtn.Text = "BUILD"
buildBtn.TextColor3 = Color3.fromRGB(255,255,255)
buildBtn.Font = Enum.Font.GothamBold
buildBtn.TextSize = 16
buildBtn.Parent = main
Instance.new("UICorner", buildBtn).CornerRadius = UDim.new(0, 6)

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(1, -24, 0, 26)
clearBtn.Position = UDim2.new(0, 12, 0, 696)
clearBtn.BackgroundColor3 = Color3.fromRGB(120, 40, 40)
clearBtn.BorderSizePixel = 0
clearBtn.Text = "Clear Preview + Handles"
clearBtn.TextColor3 = Color3.fromRGB(255,255,255)
clearBtn.Font = Enum.Font.Gotham
clearBtn.TextSize = 12
clearBtn.Parent = main
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 6)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 70)
status.Position = UDim2.new(0, 12, 0, 726)
status.BackgroundTransparency = 1
status.Text = "Ready."
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
status.Parent = main

setSource("rect")

local function log(msg)
    print("[Rect Autobuild] " .. tostring(msg))
    status.Text = tostring(msg)
end

local function scanFor(n)
    for _, loc in ipairs({LP.Character, LP.Backpack}) do
        if loc then
            for _, t in ipairs(loc:GetChildren()) do
                if t:IsA("Tool") and t.Name == n then
                    local scr = t:FindFirstChild("Script", true)
                    local ev = scr and scr:FindFirstChild("Event")
                    if ev then return {tool = t, event = ev} end
                end
            end
        end
    end
    return nil
end

local function getMyFolder()
    local b = workspace:FindFirstChild("Bricks")
    if not b then return nil end
    return b:FindFirstChild(LP.Name)
end

local _cachedFolder, _cachedFolderTime = nil, 0
local function getMyFolderCached()
    local now = tick()
    if _cachedFolder and _cachedFolder.Parent and (now - _cachedFolderTime) < 0.5 then
        return _cachedFolder
    end
    _cachedFolder = getMyFolder()
    _cachedFolderTime = now
    return _cachedFolder
end

local noclipConn
local function enableNoclip()
    if noclipConn then noclipConn:Disconnect() end
    noclipConn = RunService.Stepped:Connect(function()
        local ch = LP.Character
        if ch then
            for _, p in ipairs(ch:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end)
end
local function disableNoclip()
    if noclipConn then noclipConn:Disconnect() noclipConn = nil end
    local ch = LP.Character
    if ch then
        for _, p in ipairs(ch:GetChildren()) do
            if p:IsA("BasePart") then
                local skip = p.Name:match("Hand") or p.Name:match("Arm") or p.Name == "Head"
                p.CanCollide = not skip
            end
        end
    end
end

local posLock
local function lockPos(p)
    if posLock then posLock:Disconnect() end
    posLock = RunService.Stepped:Connect(function()
        local ch = LP.Character
        if not ch then return end
        local h = ch:FindFirstChild("HumanoidRootPart")
        if not h then return end
        h.CFrame = CFrame.new(p)
        h.AssemblyLinearVelocity  = Vector3.zero
        h.AssemblyAngularVelocity = Vector3.zero
    end)
end
local function unlockPos()
    if posLock then posLock:Disconnect() posLock = nil end
end

local function teleportAndWait(targetPos, label)
    if _G.stopautobuild then return false end
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    lockPos(targetPos)
    hrp.CFrame = CFrame.new(targetPos)
    hrp.AssemblyLinearVelocity  = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    return true
end

local function teleportAround(targetPos, label)
    local ch = LP.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local dist = (hrp.Position - targetPos).Magnitude
    if dist <= CONFIG.ALREADY_THERE_TOLERANCE
    or dist <= CONFIG.NO_TELEPORT_RADIUS then
        return true
    end

    return teleportAndWait(targetPos, label)
end

local toolConn, forcing
local function startForcing()
    forcing = true
    local ch = LP.Character
    if ch then
        for _, t in ipairs(LP.Backpack:GetChildren()) do
            if t:IsA("Tool") and (t.Name == "Build" or t.Name == "Paint"
            or t.Name == "Shape" or t.Name == "Delete") then
                t.Parent = ch
            end
        end
    end
    if toolConn then toolConn:Disconnect() end
    toolConn = LP.Backpack.ChildAdded:Connect(function(t)
        if not forcing then return end
        if t:IsA("Tool") and (t.Name == "Build" or t.Name == "Paint"
        or t.Name == "Shape" or t.Name == "Delete") then
            task.wait(0.01)
            if LP.Character and t.Parent == LP.Backpack then
                t.Parent = LP.Character
            end
        end
    end)
end
local function stopForcing()
    forcing = false
    if toolConn then toolConn:Disconnect() toolConn = nil end
end

local function deleteBrick(brick)
    local dt = scanFor("Delete")
    if not dt then return false end
    if not brick or not brick.Parent then return true end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    if not teleportAround(brick.Position, "delete") then return false end
    hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    pcall(function() dt.event:FireServer(brick, hrp.Position) end)
    local t0 = tick()
    while brick.Parent and (tick() - t0) < CONFIG.DELETE_TIMEOUT do
        task.wait()
    end
    return not brick.Parent
end

local function resizeBrick(brick, tgt)
    local st = scanFor("Shape")
    if not st then return false end
    if not brick or not brick.Parent then return false end

    if not teleportAround(brick.Position, "resize") then return false end

    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local hp = hrp.Position
    local rx = math.floor(tgt.X - 1)
    local ry = math.floor(tgt.Y - 1)
    local rz = math.floor(tgt.Z - 1)
    local maxIter = math.max(rx, ry, rz)
    if maxIter <= 0 then return true end
    for i = 1, maxIter do
        if not brick.Parent then return false end
        if i <= rx then pcall(function()
            st.event:FireServer(brick, Enum.NormalId.Right, hp, "increase") end) end
        if i <= ry then pcall(function()
            st.event:FireServer(brick, Enum.NormalId.Top, hp, "increase") end) end
        if i <= rz then pcall(function()
            st.event:FireServer(brick, Enum.NormalId.Back, hp, "increase") end) end
        if CONFIG.RESIZE_WAIT > 0 then task.wait(CONFIG.RESIZE_WAIT) end
    end
    local t0 = tick()
    while brick.Parent and brick.Size ~= tgt and (tick() - t0) < CONFIG.RESIZE_TIMEOUT do
        task.wait()
    end
    return brick.Parent and brick.Size == tgt
end

local SymbolToMaterial = {
    ["!"]=Enum.Material.SmoothPlastic, ["@"]=Enum.Material.Plastic,
    ["#"]=Enum.Material.CeramicTiles,  ["$"]=Enum.Material.Brick,
    ["%"]=Enum.Material.WoodPlanks,    ["^"]=Enum.Material.Ice,
    ["&"]=Enum.Material.Grass,         ["*"]=Enum.Material.Sand,
    ["("]=Enum.Material.Snow,          [")"]=Enum.Material.Glass,
    ["-"]=Enum.Material.Wood,          ["_"]=Enum.Material.Slate,
    ["="]=Enum.Material.Pebble,        ["+"]=Enum.Material.Marble,
    ["["]=Enum.Material.Granite,       ["]"]=Enum.Material.DiamondPlate,
    ["{"]=Enum.Material.Metal,         ["}"]=Enum.Material.Asphalt,
    ["~"]=Enum.Material.Concrete,      ["`"]=Enum.Material.Pavement,
    ["?"]=Enum.Material.Neon,
}
local function hexToColor(h)
    return Color3.new(tonumber(h:sub(1,2),16)/255,
                      tonumber(h:sub(3,4),16)/255,
                      tonumber(h:sub(5,6),16)/255)
end

local function parseBuildString(s)
    local out = {}
    for entry in s:gmatch("|([^|]+)") do
        local hex  = entry:sub(1,6)
        local mat  = entry:sub(7,7)
        local rest = entry:sub(8)
        local canCollide = true
        if rest:sub(1,1) == "^" then canCollide = false; rest = rest:sub(2) end
        local sizeData, posData = rest:match("^([%d,]+)%.([%-%.%d,]+)%.?")
        if sizeData and posData then
            local sx,sy,sz = sizeData:match("(%d+),(%d+),(%d+)")
            local px,py,pz = posData:match("([%-]?%d+%.?%d*),([%-]?%d+%.?%d*),([%-]?%d+%.?%d*)")
            if sx then
                table.insert(out, {
                    size = Vector3.new(tonumber(sx),tonumber(sy),tonumber(sz)),
                    centerPos = Vector3.new(tonumber(px),tonumber(py),tonumber(pz)),
                    color = hexToColor(hex),
                    material = SymbolToMaterial[mat] or Enum.Material.SmoothPlastic,
                    canCollide = canCollide,
                })
            end
        end
    end
    return out
end

local function roundTo(v, step)
    return math.floor(v / step + 0.5) * step
end

local function generateRect()
    local W    = tonumber(wBox.Text) or 20
    local H    = tonumber(hBox.Text) or 16
    local D    = tonumber(dBox.Text) or 20
    local BS   = tonumber(bsBox.Text) or 4
    local dist = tonumber(distBox.Text) or 16
    BS = math.clamp(math.floor(BS), 1, 4)

    local baseX, baseY, baseZ
    if manualBase then
        baseX, baseY, baseZ = manualBase.X, manualBase.Y, manualBase.Z
    else
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil, "No character." end
        local look = hrp.CFrame.LookVector
        look = Vector3.new(look.X, 0, look.Z)
        if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) end
        look = look.Unit
        local front = hrp.Position + look * dist
        local nxT = math.max(1, math.floor(W / BS))
        local nzT = math.max(1, math.floor(D / BS))
        baseX = roundTo(front.X - (nxT * BS) / 2, BS)
        baseY = roundTo(hrp.Position.Y, BS)
        baseZ = roundTo(front.Z - (nzT * BS) / 2, BS)
    end

    local nx = math.max(1, math.floor(W / BS))
    local ny = math.max(1, math.floor(H / BS))
    local nz = math.max(1, math.floor(D / BS))

    local blocks = {}
    local solid = not hollow
    for ix = 0, nx - 1 do
        for iy = 0, ny - 1 do
            for iz = 0, nz - 1 do
                local include
                if solid then
                    include = true
                else
                    include = (ix == 0 or ix == nx - 1)
                           or (iy == 0 or iy == ny - 1)
                           or (iz == 0 or iz == nz - 1)
                end
                if include then
                    local cx = baseX + ix * BS + BS / 2
                    local cy = baseY + iy * BS + BS / 2
                    local cz = baseZ + iz * BS + BS / 2
                    table.insert(blocks, {
                        centerPos = Vector3.new(cx, cy, cz),
                        size = Vector3.new(BS, BS, BS),
                        ix = ix, iy = iy, iz = iz,
                        nx = nx, ny = ny, nz = nz,
                    })
                end
            end
        end
    end
    return blocks
end

local function getBuildBlocks()
    if buildSource == "import" then
        local s = importBox.Text
        if not s or s == "" then return nil, "Paste a build string first." end
        local blocks = parseBuildString(s)
        if #blocks == 0 then return nil, "No blocks parsed from string." end
        return blocks
    else
        return generateRect()
    end
end

local function isSize4(sz)
    return sz.X == 4 and sz.Y == 4 and sz.Z == 4
end
local function isSize1(sz)
    return sz.X == 1 and sz.Y == 1 and sz.Z == 1
end

local function planPlacePos(bd)
    local needsResize = not isSize1(bd.size) and not isSize4(bd.size)
    local placePos
    if needsResize then
        local h = bd.size / 2
        placePos = Vector3.new(bd.centerPos.X - h.X + 0.5,
                               bd.centerPos.Y - h.Y + 0.5,
                               bd.centerPos.Z - h.Z + 0.5)
    else
        placePos = bd.centerPos
    end
    return placePos, needsResize
end

local function findBrickAt(pos, tol)
    local f = getMyFolderCached()
    if not f then return nil end
    tol = tol or 1.2
    for _, c in ipairs(f:GetChildren()) do
        if c:IsA("BasePart") and c.Name == "Brick" then
            if (c.Position - pos).Magnitude < tol then return c end
        end
    end
    return nil
end

local function brickKey(pos, size)
    return string.format("%d|%d|%d|%d|%d|%d",
        math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5),
        math.floor(size.X + 0.5), math.floor(size.Y + 0.5), math.floor(size.Z + 0.5))
end

local function blockKey(bd)
    return brickKey(bd.centerPos, bd.size)
end

local function buildExistingIndex()
    local index = {}
    local f = getMyFolderCached()
    if not f then return index end
    for _, c in ipairs(f:GetChildren()) do
        if c:IsA("BasePart") and c.Name == "Brick" then
            index[brickKey(c.Position, c.Size)] = c
        end
    end
    return index
end

local blockFailures = {}

local function recordFail(bd)
    local k = blockKey(bd)
    blockFailures[k] = (blockFailures[k] or 0) + 1
    return blockFailures[k]
end

local function recordSuccess(bd)
    blockFailures[blockKey(bd)] = nil
end

-- Record a failure but never pause. Missed blocks fail fast and are retried
-- in the next retry round.
local function noteFailureAndPause(bd, context)
    return recordFail(bd)
end

local function sortBlocksRowByRow(blocks)
    if #blocks < 2 then return blocks end
    table.sort(blocks, function(a, b)
        local ay, by = a.centerPos.Y, b.centerPos.Y
        if math.abs(ay - by) > 0.01 then return ay < by end
        local az, bz = a.centerPos.Z, b.centerPos.Z
        if math.abs(az - bz) > 0.01 then return az < bz end
        return a.centerPos.X < b.centerPos.X
    end)
    return blocks
end

local previewFolder = nil
local centerHandle = nil
local dragHandles = nil
local autoBuildToken = 0

local function cancelAutoBuild()
    autoBuildToken = autoBuildToken + 1
end

local function scheduleAutoBuild()
    if not autoBuild then return end
    autoBuildToken = autoBuildToken + 1
    local myToken = autoBuildToken
    task.delay(CONFIG.AUTO_BUILD_DELAY, function()
        if myToken ~= autoBuildToken then return end
        if building then return end
        if not previewFolder then return end
        task.spawn(function()
            if autoBuildRunner then autoBuildRunner() end
        end)
    end)
end

local function clearPreview()
    cancelAutoBuild()
    if previewFolder then
        pcall(function() previewFolder:Destroy() end)
        previewFolder = nil
    end
    if dragHandles then
        pcall(function() dragHandles:Destroy() end)
        dragHandles = nil
    end
    centerHandle = nil
end

local function buildPreviewFolder(blocks)
    clearPreview()
    previewFolder = Instance.new("Folder")
    previewFolder.Name = "RectPreview"
    previewFolder.Parent = workspace

    local sum = Vector3.zero
    for _, b in ipairs(blocks) do sum = sum + b.centerPos end
    local center = (#blocks > 0) and (sum / #blocks) or Vector3.zero

    centerHandle = Instance.new("Part")
    centerHandle.Name = "CenterHandle"
    centerHandle.Size = Vector3.new(2, 2, 2)
    centerHandle.Position = center
    centerHandle.Anchored = true
    centerHandle.CanCollide = false
    centerHandle.Transparency = 1
    centerHandle.Parent = previewFolder

    for i, b in ipairs(blocks) do
        local p = Instance.new("Part")
        p.Name = "PV_" .. i
        p.Size = b.size
        p.CFrame = CFrame.new(b.centerPos)
        p.Anchored = true
        p.CanCollide = false
        p.Color = b.color or Color3.fromRGB(180, 180, 180)
        p.Material = b.material or Enum.Material.SmoothPlastic
        p.Transparency = 0.5
        p:SetAttribute("SizeX", b.size.X)
        p:SetAttribute("SizeY", b.size.Y)
        p:SetAttribute("SizeZ", b.size.Z)
        p.Parent = previewFolder
    end
    return center
end

local function attachDragHandles()
    if dragHandles then dragHandles:Destroy() end
    if not centerHandle then return end

    dragHandles = Instance.new("Handles")
    dragHandles.Style = Enum.HandlesStyle.Movement
    dragHandles.Adornee = centerHandle
    dragHandles.Parent = PG

    local dragging = false
    local startPositions = {}

    dragHandles.MouseButton1Down:Connect(function()
        dragging = true
        cancelAutoBuild()
        startPositions = {}
        for _, c in ipairs(previewFolder:GetChildren()) do
            if c:IsA("BasePart") then startPositions[c] = c.Position end
        end
    end)

    dragHandles.MouseDrag:Connect(function(face, distance)
        if not dragging then return end
        local dir = Vector3.zero
        if face == Enum.NormalId.Right then dir = Vector3.new(1, 0, 0)
        elseif face == Enum.NormalId.Left then dir = Vector3.new(-1, 0, 0)
        elseif face == Enum.NormalId.Top then dir = Vector3.new(0, 1, 0)
        elseif face == Enum.NormalId.Bottom then dir = Vector3.new(0, -1, 0)
        elseif face == Enum.NormalId.Front then dir = Vector3.new(0, 0, -1)
        elseif face == Enum.NormalId.Back then dir = Vector3.new(0, 0, 1)
        end
        local off = dir * math.round(distance)
        for part, sp in pairs(startPositions) do
            if part and part.Parent then part.Position = sp + off end
        end
    end)

    dragHandles.MouseButton1Up:Connect(function()
        dragging = false
        startPositions = {}
        scheduleAutoBuild()
    end)
end

local function rotate90()
    if not previewFolder or not centerHandle then
        log("Nothing to rotate — click PREVIEW first.")
        return
    end
    cancelAutoBuild()
    local c = centerHandle.Position
    local parts = {}
    for _, p in ipairs(previewFolder:GetChildren()) do
        if p:IsA("BasePart") and p.Name ~= "CenterHandle" then
            table.insert(parts, p)
        end
    end
    for _, p in ipairs(parts) do
        local rel = p.Position - c
        local newRel = Vector3.new(rel.Z, rel.Y, -rel.X)
        p.Position = c + newRel
        local sx = p:GetAttribute("SizeX") or p.Size.X
        local sy = p:GetAttribute("SizeY") or p.Size.Y
        local sz = p:GetAttribute("SizeZ") or p.Size.Z
        if math.abs(sx - sz) > 0.01 then
            p:SetAttribute("SizeX", sz)
            p:SetAttribute("SizeZ", sx)
            p.Size = Vector3.new(sz, sy, sx)
        end
    end
    log(string.format("Rotated 90° around (%.0f, %.0f, %.0f)", c.X, c.Y, c.Z))
    scheduleAutoBuild()
end

rotateBtn.MouseButton1Click:Connect(function()
    local ok, err = pcall(rotate90)
    if not ok then log("Rotate error: " .. tostring(err)) end
end)

previewBtn.MouseButton1Click:Connect(function()
    local ok, err = pcall(function()
        local blocks, e = getBuildBlocks()
        if not blocks or #blocks == 0 then
            log("Preview failed: " .. tostring(e or "no blocks"))
            return
        end
        buildPreviewFolder(blocks)
        attachDragHandles()
        log(string.format("Preview: %d blocks (%s). Drag, Rotate, or wait.",
            #blocks, hollow and "hollow" or "filled"))
        scheduleAutoBuild()
    end)
    if not ok then log("Preview error: " .. tostring(err)) end
end)

clearBtn.MouseButton1Click:Connect(function()
    clearPreview()
    log("Preview + handles cleared.")
end)

local function ensureMarkerFolder()
    if not markerFolder or not markerFolder.Parent then
        local f = workspace:FindFirstChild("RectCornerPts")
        if f then f:Destroy() end
        markerFolder = Instance.new("Folder")
        markerFolder.Name = "RectCornerPts"
        markerFolder.Parent = workspace
    end
    return markerFolder
end

local function clearCornerMarkers()
    if markerFolder then markerFolder:Destroy() markerFolder = nil end
    cornerMarkers = {}
end

local function addCornerMarker(pos, idx)
    ensureMarkerFolder()
    local p = Instance.new("Part")
    p.Name = "Corner" .. idx
    p.Size = Vector3.new(1.5, 1.5, 1.5)
    p.Position = pos + Vector3.new(0, 0.75, 0)
    p.Anchored = true
    p.CanCollide = false
    p.Material = Enum.Material.Neon
    p.Color = (idx == 1) and Color3.fromRGB(80, 220, 120)
                          or Color3.fromRGB(80, 180, 255)
    p.Transparency = 0.2
    p.Parent = markerFolder
    table.insert(cornerMarkers, p)
end

local function isOverOurGui(x, y)
    local abs = main.AbsolutePosition
    local sz  = main.AbsoluteSize
    return x >= abs.X and x <= abs.X + sz.X
       and y >= abs.Y and y <= abs.Y + sz.Y
end

local function captureCorner(sx, sy)
    local BS = math.clamp(math.floor(tonumber(bsBox.Text) or 4), 1, 4)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local ray = cam:ScreenPointToRay(sx, sy)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = {}
    if LP.Character then table.insert(exclude, LP.Character) end
    if previewFolder then table.insert(exclude, previewFolder) end
    if markerFolder then table.insert(exclude, markerFolder) end
    params.FilterDescendantsInstances = exclude
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
    if not hit then return nil end
    return Vector3.new(roundTo(hit.Position.X, BS),
                       roundTo(hit.Position.Y, BS),
                       roundTo(hit.Position.Z, BS))
end

local function applyCorners()
    local BS = math.clamp(math.floor(tonumber(bsBox.Text) or 4), 1, 4)
    if cornerMode == "2" and #corners >= 2 then
        local a, b = corners[1], corners[2]
        local W = math.max(BS, math.abs(b.X - a.X))
        local D = math.max(BS, math.abs(b.Z - a.Z))
        local baseY = math.min(a.Y, b.Y)
        local H = tonumber(hBox.Text) or 16
        wBox.Text = tostring(W); dBox.Text = tostring(D)
        manualBase = Vector3.new(math.min(a.X, b.X), baseY, math.min(a.Z, b.Z))
        log(string.format("2-corner set: W=%d D=%d H=%d", W, D, H))
    elseif cornerMode == "3" and #corners >= 3 then
        local a, b, c = corners[1], corners[2], corners[3]
        local W = math.max(BS, math.abs(b.X - a.X))
        local D = math.max(BS, math.abs(b.Z - a.Z))
        local baseY = math.min(a.Y, b.Y)
        local H = math.max(BS, math.abs(c.Y - baseY))
        wBox.Text = tostring(W); dBox.Text = tostring(D); hBox.Text = tostring(H)
        manualBase = Vector3.new(math.min(a.X, b.X), baseY, math.min(a.Z, b.Z))
        log(string.format("3-corner set: W=%d D=%d H=%d", W, D, H))
    end
    corners = {}
    cornerMode = "off"
    cornerBtn.Text = "Corner Mode: OFF"
    cornerBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
end

cornerBtn.MouseButton1Click:Connect(function()
    if cornerMode == "off" then
        cornerMode = "2"; corners = {}; clearCornerMarkers(); manualBase = nil
        cornerBtn.Text = "Corner Mode: 2-Corner (0/2)"
        cornerBtn.BackgroundColor3 = Color3.fromRGB(0, 130, 220)
        log("Corner mode ON (2-corner). Click 2 ground points.")
    elseif cornerMode == "2" then
        cornerMode = "3"; corners = {}; clearCornerMarkers(); manualBase = nil
        cornerBtn.Text = "Corner Mode: 3-Corner (0/3)"
        cornerBtn.BackgroundColor3 = Color3.fromRGB(160, 100, 220)
        log("Corner mode ON (3-corner). Click 2 base + 1 top.")
    else
        cornerMode = "off"; corners = {}; clearCornerMarkers()
        cornerBtn.Text = "Corner Mode: OFF"
        cornerBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
        log("Corner mode OFF.")
    end
end)

clearCornersBtn.MouseButton1Click:Connect(function()
    corners = {}; cornerMode = "off"; manualBase = nil; clearCornerMarkers()
    cornerBtn.Text = "Corner Mode: OFF"
    cornerBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 90)
    log("Cleared corners.")
end)

UIS.InputBegan:Connect(function(input)
    if cornerMode == "off" then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
    and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local x, y = input.Position.X, input.Position.Y
    if isOverOurGui(x, y) then return end
    local pt = captureCorner(x, y)
    if not pt then log("Corner click missed (no surface).") return end
    table.insert(corners, pt)
    addCornerMarker(pt, #corners)
    local needed = cornerMode == "2" and 2 or 3
    if #corners >= needed then applyCorners()
    else
        cornerBtn.Text = string.format("Corner Mode: %d-Corner (%d/%d)",
            tonumber(cornerMode), #corners, needed)
        log(string.format("Corner %d/%d at (%.0f, %.0f, %.0f)",
            #corners, needed, pt.X, pt.Y, pt.Z))
    end
end)

local function findAdjacent(bd)
    local f = getMyFolderCached()
    if not f then return nil, nil end
    local half = bd.size / 2
    for _, brick in ipairs(f:GetChildren()) do
        if brick:IsA("BasePart") and brick.Name == "Brick"
        and brick.Size == bd.size then
            local d = bd.centerPos - brick.Position
            local eX = half.X + brick.Size.X / 2
            local eY = half.Y + brick.Size.Y / 2
            local eZ = half.Z + brick.Size.Z / 2
            local face
            if math.abs(math.abs(d.X) - eX) < 1
               and math.abs(d.Y) < half.Y + 0.5
               and math.abs(d.Z) < half.Z + 0.5 then
                face = d.X > 0 and Enum.NormalId.Right or Enum.NormalId.Left
            elseif math.abs(math.abs(d.Y) - eY) < 1
               and math.abs(d.X) < half.X + 0.5
               and math.abs(d.Z) < half.Z + 0.5 then
                face = d.Y > 0 and Enum.NormalId.Top or Enum.NormalId.Bottom
            elseif math.abs(math.abs(d.Z) - eZ) < 1
               and math.abs(d.X) < half.X + 0.5
               and math.abs(d.Y) < half.Y + 0.5 then
                face = d.Z > 0 and Enum.NormalId.Back or Enum.NormalId.Front
            end
            if face then return brick, face end
        end
    end
    return nil, nil
end

local function blockStatus(bd)
    local f = getMyFolderCached()
    if not f then return "missing", nil end
    local h = bd.size / 2
    local cornerPos = Vector3.new(bd.centerPos.X - h.X + 0.5,
                                  bd.centerPos.Y - h.Y + 0.5,
                                  bd.centerPos.Z - h.Z + 0.5)
    for _, c in ipairs(f:GetChildren()) do
        if c:IsA("BasePart") and c.Name == "Brick" then
            if c.Size == bd.size
            and (c.Position - bd.centerPos).Magnitude < 0.6 then
                return "ok", c
            end
        end
    end
    for _, c in ipairs(f:GetChildren()) do
        if c:IsA("BasePart") and c.Name == "Brick" then
            if c.Size ~= bd.size then
                local nearCenter = (c.Position - bd.centerPos).Magnitude < 1.6
                local nearCorner = (c.Position - cornerPos).Magnitude < 1.6
                if nearCenter or nearCorner then return "needs_resize", c end
            end
        end
    end
    return "missing", nil
end

local function placeOne(buildTool, bd)
    local is4 = isSize4(bd.size)

    if placeOnOthers then
        local adj, face = findAdjacent(bd)
        if adj and face then
            if not teleportAround(bd.centerPos, "adjacent") then
                return "failed"
            end
            pcall(function()
                buildTool.event:FireServer(adj, face, bd.centerPos, "normal")
            end)
            if CONFIG.ADJ_WAIT > 0 then task.wait(CONFIG.ADJ_WAIT) end
            return "adjacent"
        end
    end

    local placePos, needsResize = planPlacePos(bd)
    if not teleportAround(placePos, "terrain") then
        return "failed"
    end

    local mode = is4 and "normal" or "detailed"
    pcall(function()
        buildTool.event:FireServer(workspace.Terrain, Enum.NormalId.Top,
                                   placePos, mode)
    end)
    if CONFIG.TERRAIN_WAIT > 0 then task.wait(CONFIG.TERRAIN_WAIT) end

    if needsResize then
        local brick = findBrickAt(placePos, 1.4)
        if not brick then return "failed" end
        resizeBrick(brick, bd.size)
        return "resized"
    end
    return "placed"
end

local function computeBlockDelay(bd, baseDelay, baseY)
    if baseDelay == -1 then return -1 end
    if baseDelay <= 0 then return 0 end
    local height = math.max(0, bd.centerPos.Y - baseY)
    local extra = math.min(height * CONFIG.PROGRESSIVE_DELAY_PER_STUD,
                           CONFIG.PROGRESSIVE_DELAY_MAX)
    return baseDelay + extra
end

-- Cluster-based build pass.
-- For each cluster:
--   1. Seed = first remaining block in row order.
--   2. Cluster = all remaining blocks within CLUSTER_RADIUS of the seed.
--   3. Sort cluster row-by-row (bottom-up, front-to-back, left-to-right).
--   4. One snap to the seed center for the whole cluster.
--   5. Build the entire cluster with zero further teleports (every block is
--      within CLUSTER_RADIUS + corner offset < NO_TELEPORT_RADIUS of the
--      character, so teleportAround short-circuits for all placeOne /
--      resizeBrick calls).
--   6. Move on to the next cluster.
local function runBuildPass(blocks, perBlockDelay)
    local buildTool = scanFor("Build")
    if not buildTool then return 0, 0, 0, 0 end
    local placed, adjacent, shape, skipped = 0, 0, 0, 0
    local total = #blocks
    local lastStatus = tick()
    local existing = buildExistingIndex()

    local baseY = math.huge
    for _, b in ipairs(blocks) do
        if b.centerPos.Y < baseY then baseY = b.centerPos.Y end
    end
    if baseY == math.huge then baseY = 0 end

    local processed = 0
    local remaining = {}
    for i, b in ipairs(blocks) do remaining[i] = b end

    local clusterIdx = 0
    while #remaining > 0 do
        if _G.stopautobuild then break end

        local seed = remaining[1]
        local cluster = {}
        local nextRemaining = {}
        for _, b in ipairs(remaining) do
            if (b.centerPos - seed.centerPos).Magnitude <= CONFIG.CLUSTER_RADIUS then
                table.insert(cluster, b)
            else
                table.insert(nextRemaining, b)
            end
        end

        if CONFIG.ROW_BY_ROW then
            sortBlocksRowByRow(cluster)
        end

        clusterIdx = clusterIdx + 1

        -- Single snap for the entire cluster.
        teleportAndWait(seed.centerPos, "cluster" .. clusterIdx)

        local lastRowKey = nil
        for _, bd in ipairs(cluster) do
            if _G.stopautobuild then break end
            processed = processed + 1

            if CONFIG.ROW_BY_ROW and CONFIG.ROW_PAUSE > 0 and perBlockDelay > 0 then
                local rowKey = string.format("%.1f_%.1f", bd.centerPos.Y, bd.centerPos.Z)
                if lastRowKey and lastRowKey ~= rowKey then
                    task.wait(CONFIG.ROW_PAUSE)
                end
                lastRowKey = rowKey
            end

            if existing[blockKey(bd)] then
                skipped = skipped + 1
            else
                local result = placeOne(buildTool, bd)
                if result == "failed" then
                    noteFailureAndPause(bd, "build")
                else
                    recordSuccess(bd)
                    if result == "adjacent" then adjacent = adjacent + 1
                    elseif result == "resized" then shape = shape + 1 end
                    placed = placed + 1
                end
            end

            local delay = computeBlockDelay(bd, perBlockDelay, baseY)
            if delay == -1 then task.wait()
            elseif delay > 0 then task.wait(delay)
            elseif processed % CONFIG.YIELD_BATCH == 0 then task.wait() end

            if processed % 30 == 0 then buildTool = scanFor("Build") or buildTool end
            local now = tick()
            if (now - lastStatus) > 0.25 or processed == total then
                local height = math.max(0, bd.centerPos.Y - baseY)
                log(string.format("Pass: %d/%d [c%d] (adj %d, shape %d, skip %d, h %d)",
                    processed, total, clusterIdx, adjacent, shape, skipped,
                    math.floor(height)))
                lastStatus = now
            end
        end

        remaining = nextRemaining
    end

    unlockPos()
    return placed, adjacent, shape, skipped
end

local function runRetryPass(problemList, perBlockDelay)
    local buildTool = scanFor("Build")
    if not buildTool then return 0, problemList, 0, 0 end
    local fixed, stillBad = 0, {}
    local sizeFixes, deleted = 0, 0
    local ridx = 0
    for _, bd in ipairs(problemList) do
        ridx = ridx + 1
        if _G.stopautobuild then break end

        local wasFixed = false
        local status, brick = blockStatus(bd)
        if status == "ok" then
            wasFixed = true
        elseif status == "needs_resize" then
            if autoDelete then
                local tpOk = teleportAround(brick.Position, "fix-del")
                local deletedOk = false
                if tpOk then deletedOk = deleteBrick(brick) end
                if deletedOk then
                    deleted = deleted + 1
                    placeOne(buildTool, bd)
                    if blockStatus(bd) == "ok" then
                        wasFixed = true; sizeFixes = sizeFixes + 1
                    end
                else
                    resizeBrick(brick, bd.size)
                    if blockStatus(bd) == "ok" then
                        wasFixed = true; sizeFixes = sizeFixes + 1
                    end
                end
            else
                resizeBrick(brick, bd.size)
                if blockStatus(bd) == "ok" then
                    wasFixed = true; sizeFixes = sizeFixes + 1
                end
            end
        else
            placeOne(buildTool, bd)
            if blockStatus(bd) == "ok" then wasFixed = true end
        end

        if wasFixed then
            fixed = fixed + 1
            recordSuccess(bd)
        else
            table.insert(stillBad, bd)
            noteFailureAndPause(bd, "retry")
        end

        if perBlockDelay > 0 then task.wait(perBlockDelay * 0.5)
        elseif ridx % CONFIG.YIELD_BATCH == 0 then task.wait() end
    end
    unlockPos()
    return fixed, stillBad, sizeFixes, deleted
end

local function findProblems(blocks)
    local out = {}
    for _, bd in ipairs(blocks) do
        if blockStatus(bd) ~= "ok" then table.insert(out, bd) end
    end
    return out
end

local function collectBuildBlocks()
    if previewFolder then
        local out = {}
        for _, p in ipairs(previewFolder:GetChildren()) do
            if p:IsA("BasePart") and p.Name ~= "CenterHandle" then
                local sx = p:GetAttribute("SizeX") or p.Size.X
                local sy = p:GetAttribute("SizeY") or p.Size.Y
                local sz = p:GetAttribute("SizeZ") or p.Size.Z
                table.insert(out, {
                    centerPos = p.Position,
                    size = Vector3.new(sx, sy, sz),
                })
            end
        end
        if #out > 0 then return out, "preview" end
    end
    local blocks, e = getBuildBlocks()
    return blocks, e
end

local function runBuildFast()
    local buildTool = scanFor("Build")
    if not buildTool then log("No Build tool equipped.") return end

    local blocks, src = collectBuildBlocks()
    if not blocks or #blocks == 0 then
        log("Nothing to build: " .. tostring(src or "0 blocks"))
        return
    end

    -- Sort row-by-row first so the first remaining block is always the
    -- lowest/front/leftmost cluster seed.
    if CONFIG.ROW_BY_ROW then
        blocks = sortBlocksRowByRow(blocks)
    end

    local perBlockDelay = tonumber(delayBox.Text) or CONFIG.DEFAULT_DELAY
    local total = #blocks
    local t0 = tick()
    startForcing()
    enableNoclip()

    local modeStr = placeOnOthers and "on-others" or "terrain"
    local fillStr = hollow and "hollow" or "filled"
    local sortStr = CONFIG.ROW_BY_ROW and "row-by-row" or "natural"
    log(string.format("Pass 1: %d blocks (src=%s, %s, %s, %s, cluster %.0f, batch %d)...",
        total, src, fillStr, modeStr, sortStr,
        CONFIG.CLUSTER_RADIUS, CONFIG.YIELD_BATCH))

    local placed, adj, shr, skipped = runBuildPass(blocks, perBlockDelay)
    task.wait()

    if skipped and skipped > 0 then
        log(string.format("Skipped %d already-built blocks.", skipped))
    end

    local round = 1
    local totalSizeFixes, totalDeleted = 0, 0
    while round <= CONFIG.MAX_RETRY_ROUNDS do
        if _G.stopautobuild then break end
        local problems = findProblems(blocks)
        if #problems == 0 then
            log(string.format("All %d blocks confirmed!", total))
            break
        end
        log(string.format("Retry %d/%d: %d problems...",
            round, CONFIG.MAX_RETRY_ROUNDS, #problems))
        local fixed, still, sizeFixes, deleted = runRetryPass(problems, perBlockDelay)
        totalSizeFixes = totalSizeFixes + (sizeFixes or 0)
        totalDeleted = totalDeleted + (deleted or 0)
        log(string.format("  -> fixed %d (size %d, del %d), still %d",
            fixed, sizeFixes or 0, deleted or 0, #(still or {})))
        task.wait()
        round = round + 1
    end

    local finalBad = findProblems(blocks)
    local dt = tick() - t0
    if #finalBad == 0 then
        log(string.format("Done. %d blocks in %.1fs [adj %d, shape %d, skip %d, del %d]",
            total, dt, adj, shr + totalSizeFixes, skipped or 0, totalDeleted))
    else
        log(string.format("Done %d/%d. %d stubborn. %.1fs",
            total - #finalBad, total, #finalBad, dt))
    end
    stopForcing()
    disableNoclip()
end

local function triggerBuild()
    if building then return end
    building = true
    _G.stopautobuild = false
    blockFailures = {}
    buildBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    buildBtn.Text = "STOP"
    task.spawn(function()
        local ok, err = pcall(runBuildFast)
        if not ok then log("Build error: " .. tostring(err)) end
        building = false
        buildBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
        buildBtn.Text = "BUILD"
    end)
end

local function autoBuildRunner()
    triggerBuild()
end

buildBtn.MouseButton1Click:Connect(function()
    if building then
        _G.stopautobuild = true
        building = false
        buildBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 90)
        buildBtn.Text = "BUILD"
        log("Stopping...")
        return
    end
    triggerBuild()
end)

print("[Rect Autobuild] ready")