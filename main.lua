local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- === TETAPAN AWAL ===
local Settings = {
    EspEnabled = true,
    EspChams = true,
    EspBox = true,
    EspInfo = true,
    EspTracer = false,
    ShowTeam = false,
    HitboxEnabled = true,
    HitboxPart = "Head",       -- "Head" atau "Torso"
    HitboxSize = 6,            -- 4 / 6 / 8 / 10 / 12
    HitboxTransparency = 0.65, -- 0.65 (Semi) atau 1 (Halimunan)
    IgnoreDowned = true
}

local ENEMY_COLOR = Color3.fromRGB(255, 60, 60)
local DOWNED_COLOR = Color3.fromRGB(255, 185, 50)
local TEAM_COLOR = Color3.fromRGB(65, 165, 255)

-- === BINA MENU GUI (PC + MOBILE TOUCH) ===
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local guiParent = (gethui and gethui())
    or (pcall(function() return CoreGui.Name end) and CoreGui)
    or LocalPlayer:WaitForChild("PlayerGui")

if guiParent:FindFirstChild("HelmetcamHub") then
    guiParent.HelmetcamHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HelmetcamHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent

-- Fungsi seret universal (Mouse PC + Sentuhan Mobile)
local function makeDraggable(dragHandle, targetFrame, onTap)
    local dragging = false
    local moved = false
    local dragInput, dragStart, startPos

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onTap then
                        onTap()
                    end
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
            end
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local menuW = isMobile and 215 or 240
local menuH = isMobile and 255 or 386

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, menuW, 0, menuH)
MainFrame.Position = isMobile and UDim2.new(0.03, 0, 0.16, 0) or UDim2.new(0.04, 0, 0.25, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(65, 65, 82)
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

-- Butang Terapung Mobile / PC (Tap untuk sorok/buka menu, seret untuk alih)
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "FloatToggle"
FloatBtn.Size = UDim2.new(0, 44, 0, 44)
FloatBtn.Position = UDim2.new(0, 14, 0.5, -22)
FloatBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
FloatBtn.Text = "HC"
FloatBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 14
FloatBtn.AutoButtonColor = true
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local FloatStroke = Instance.new("UIStroke")
FloatStroke.Color = Color3.fromRGB(255, 70, 70)
FloatStroke.Thickness = 1.5
FloatStroke.Parent = FloatBtn

makeDraggable(FloatBtn, FloatBtn, function()
    MainFrame.Visible = not MainFrame.Visible
end)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "HELMETCAM ESP & Hitbox"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = isMobile and 12 or 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -30, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

makeDraggable(TopBar, MainFrame)

-- Sorok / Papar GUI dengan RightShift (PC)
UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -16, 1, -42)
Container.Position = UDim2.new(0, 8, 0, 38)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.ScrollBarThickness = isMobile and 4 or 0
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 6)
UIList.Parent = Container

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Container.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, menuW, 0, 34) or UDim2.new(0, menuW, 0, menuH)
    MinBtn.Text = minimized and "+" or "-"
end)

local function createToggle(labelText, defaultState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = defaultState and Color3.fromRGB(46, 140, 87) or Color3.fromRGB(45, 45, 58)
    btn.Text = labelText .. ": " .. (defaultState and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(46, 140, 87) or Color3.fromRGB(45, 45, 58)
        btn.Text = labelText .. ": " .. (state and "ON" or "OFF")
        callback(state)
    end)
    return btn
end

local function createOption(initialText, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
    btn.Text = initialText
    btn.TextColor3 = Color3.fromRGB(215, 215, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() onClick(btn) end)
    return btn
end

local restoreAllHitboxes -- forward declaration

createToggle("ESP (Chams + Box)", Settings.EspEnabled, function(v)
    Settings.EspEnabled = v
end)
createToggle("ESP Tracer", Settings.EspTracer, function(v)
    Settings.EspTracer = v
end)
createToggle("Tunjuk Teammate", Settings.ShowTeam, function(v)
    Settings.ShowTeam = v
end)
createToggle("Hitbox Expander", Settings.HitboxEnabled, function(v)
    Settings.HitboxEnabled = v
    if not v and restoreAllHitboxes then
        restoreAllHitboxes()
    end
end)

-- Target Part (Head / Torso)
local partOpts = {"Head", "Torso"}
local partIdx = 1
createOption("Target Hitbox: " .. Settings.HitboxPart, function(btn)
    if restoreAllHitboxes then restoreAllHitboxes() end
    partIdx = (partIdx % #partOpts) + 1
    Settings.HitboxPart = partOpts[partIdx]
    btn.Text = "Target Hitbox: " .. Settings.HitboxPart
end)

-- Saiz Hitbox (4 / 6 / 8 / 10 / 12)
local sizeOpts = {4, 6, 8, 10, 12}
local sizeIdx = 2
createOption("Saiz Hitbox: " .. Settings.HitboxSize, function(btn)
    sizeIdx = (sizeIdx % #sizeOpts) + 1
    Settings.HitboxSize = sizeOpts[sizeIdx]
    btn.Text = "Saiz Hitbox: " .. Settings.HitboxSize
end)

-- Visual Hitbox (Semi / Halimunan)
local visOpts = {
    { label = "Semi (0.65)", t = 0.65 },
    { label = "Halimunan (1.0)", t = 1.0 }
}
local visIdx = 1
createOption("Visual Hitbox: " .. visOpts[visIdx].label, function(btn)
    visIdx = (visIdx % #visOpts) + 1
    Settings.HitboxTransparency = visOpts[visIdx].t
    btn.Text = "Visual Hitbox: " .. visOpts[visIdx].label
end)

createToggle("Abai Musuh Downed", Settings.IgnoreDowned, function(v)
    Settings.IgnoreDowned = v
end)

local HintLbl = Instance.new("TextLabel")
HintLbl.Size = UDim2.new(1, 0, 0, 18)
HintLbl.BackgroundTransparency = 1
HintLbl.Text = isMobile and "Tap butang [HC] untuk sorok/buka" or "[RightShift / HC] Sorok / Tunjuk"
HintLbl.TextColor3 = Color3.fromRGB(145, 145, 165)
HintLbl.Font = Enum.Font.Gotham
HintLbl.TextSize = 11
HintLbl.Parent = Container

-- === HELPER KHAS HELMETCAM ===
-- Cari Head walaupun namanya ditukar secara rawak (cth: atsinmyca) melalui Torso.Neck.Part1
local function getHeadPart(model)
    local direct = model:FindFirstChild("Head")
    if direct and direct:IsA("BasePart") then return direct end

    local torso = model:FindFirstChild("Torso")
    if torso then
        local neck = torso:FindFirstChild("Neck")
        if neck and neck:IsA("Motor6D") and neck.Part1 and neck.Part1:IsA("BasePart") then
            return neck.Part1
        end
    end

    -- Fallback: cari part R6 saiz ~ (2,1,1) yang bukan Torso/HRP/Arms/Legs
    for _, c in ipairs(model:GetChildren()) do
        if c:IsA("BasePart") then
            local n = c.Name
            if n ~= "Torso" and n ~= "HumanoidRootPart" and n ~= "Left Arm" and n ~= "Right Arm" and n ~= "Left Leg" and n ~= "Right Leg" then
                if c.CollisionGroup == "LiveBody" then
                    return c
                end
            end
        end
    end
    return nil
end

-- Kenal pasti pasukan (ALPHA = Biru, BRAVO = Merah) menerusi TeamArmband.Handle.SpecialMesh.VertexColor
local function getModelTeamName(model)
    local ab = model:FindFirstChild("TeamArmband")
    local handle = ab and ab:FindFirstChild("Handle")
    local mesh = handle and handle:FindFirstChildOfClass("SpecialMesh")
    if mesh then
        local vc = mesh.VertexColor
        if vc.Z > vc.X + 0.15 then
            return "ALPHA"
        elseif vc.X > vc.Z + 0.15 then
            return "BRAVO"
        end
    end
    return nil
end

local function getMyTeamName()
    if LocalPlayer.Team then
        return LocalPlayer.Team.Name
    end
    if LocalPlayer.Character then
        return getModelTeamName(LocalPlayer.Character)
    end
    return nil
end

local function isEnemyModel(model)
    local myTeam = getMyTeamName()
    local theirTeam = getModelTeamName(model)
    if myTeam and theirTeam then
        return myTeam ~= theirTeam
    end
    return true
end

local function getWeaponName(model)
    local tool = model:FindFirstChildOfClass("Tool")
    if tool then return tool.Name end
    return ""
end

local function isValidCharacterModel(m)
    if not m or not m:IsA("Model") or m.Parent ~= workspace then return false end
    if m == LocalPlayer.Character then return false end
    if m.Name == "__R6Port" or m.Name == "Corpses" or m.Name == "ActiveMap" then return false end
    if not m:FindFirstChildOfClass("Humanoid") then return false end
    if not m:FindFirstChild("HumanoidRootPart") and not m:FindFirstChild("Torso") then return false end
    if CollectionService:HasTag(m, "ProceduralBody") or m:FindFirstChild("TeamArmband") then
        return true
    end
    return m.Name == "Model"
end

-- === PENGURUSAN HITBOX & ESP ===
local tracked = {} -- [model] = { hl, box, text, tracer, origPart, origSize, origTrans, origCC, origMassless }
local hasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "userdata") and (typeof(Drawing.new) == "function")

local function safeDrawing(kind)
    if not hasDrawing then return nil end
    local ok, obj = pcall(Drawing.new, kind)
    return ok and obj or nil
end

local function restoreEntryHitbox(entry)
    if not entry or not entry.origPart then return end
    local p = entry.origPart
    if p and p.Parent then
        pcall(function()
            p.Size = entry.origSize
            p.Transparency = entry.origTrans
            p.CanCollide = entry.origCC
            p.Massless = entry.origMassless
        end)
    end
    entry.origPart = nil
end

restoreAllHitboxes = function()
    for _, entry in pairs(tracked) do
        restoreEntryHitbox(entry)
    end
end

local function removeTracked(model)
    local entry = tracked[model]
    if not entry then return end
    restoreEntryHitbox(entry)
    if entry.hl then pcall(function() entry.hl:Destroy() end) end
    if entry.bb then pcall(function() entry.bb:Destroy() end) end
    if entry.box then pcall(function() entry.box:Remove() end) end
    if entry.text then pcall(function() entry.text:Remove() end) end
    if entry.tracer then pcall(function() entry.tracer:Remove() end) end
    tracked[model] = nil
end

local function addTracked(model)
    if tracked[model] or not isValidCharacterModel(model) then return end

    local hl = Instance.new("Highlight")
    hl.Name = "HCamESP"
    hl.FillTransparency = 0.65
    hl.OutlineTransparency = 0.05
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = model
    hl.Enabled = false
    hl.Parent = ScreenGui

    local box = safeDrawing("Square")
    if box then
        box.Visible = false
        box.Thickness = 1.5
        box.Filled = false
        box.ZIndex = 2
    end

    local text = safeDrawing("Text")
    if text then
        text.Visible = false
        text.Size = 13
        text.Center = true
        text.Outline = true
        text.Font = 2
        text.ZIndex = 3
    end

    local tracer = safeDrawing("Line")
    if tracer then
        tracer.Visible = false
        tracer.Thickness = 1.2
        tracer.ZIndex = 1
    end

    -- Fallback BillboardGui untuk executor mobile yang tidak menyokong Drawing API
    local bb, bbLabel = nil, nil
    if not text then
        bb = Instance.new("BillboardGui")
        bb.Name = "HCamInfo"
        bb.Size = UDim2.new(0, 160, 0, 22)
        bb.StudsOffset = Vector3.new(0, 3.2, 0)
        bb.AlwaysOnTop = true
        bb.Enabled = false
        bb.Parent = ScreenGui

        bbLabel = Instance.new("TextLabel")
        bbLabel.Size = UDim2.new(1, 0, 1, 0)
        bbLabel.BackgroundTransparency = 1
        bbLabel.Font = Enum.Font.GothamBold
        bbLabel.TextSize = 12
        bbLabel.TextStrokeTransparency = 0.2
        bbLabel.Text = ""
        bbLabel.Parent = bb
    end

    tracked[model] = {
        hl = hl,
        bb = bb,
        bbLabel = bbLabel,
        box = box,
        text = text,
        tracer = tracer,
    }
end

for _, c in ipairs(workspace:GetChildren()) do
    if isValidCharacterModel(c) then
        addTracked(c)
    end
end

workspace.ChildAdded:Connect(function(c)
    if c:IsA("Model") then
        task.defer(function()
            task.wait(0.15)
            if c.Parent == workspace and isValidCharacterModel(c) then
                addTracked(c)
            end
        end)
    end
end)

workspace.ChildRemoved:Connect(function(c)
    if tracked[c] then
        removeTracked(c)
    end
end)

-- === GELUNG KEMAS KINI (ESP + HITBOX) ===
local renderConn
renderConn = RunService.RenderStepped:Connect(function()
    if not ScreenGui or not ScreenGui.Parent then
        restoreAllHitboxes()
        for m in pairs(tracked) do removeTracked(m) end
        if renderConn then renderConn:Disconnect() end
        return
    end

    Camera = workspace.CurrentCamera
    if not Camera then return end
    local vp = Camera.ViewportSize
    local myChar = LocalPlayer.Character
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    -- Pastikan model baharu yang baru menerima tag/Humanoid turut dikesan
    for _, c in ipairs(workspace:GetChildren()) do
        if not tracked[c] and isValidCharacterModel(c) then
            addTracked(c)
        end
    end

    for model, entry in pairs(tracked) do
        if not model or model.Parent ~= workspace or model == myChar then
            removeTracked(model)
            continue
        end

        local hum = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso")
        local head = getHeadPart(model)
        local alive = hum and hum.Health > 0 and hrp ~= nil
        local downed = model:GetAttribute("BodyDown") == true
        local enemy = isEnemyModel(model)

        -- 1) HITBOX EXPANDER (Musuh sahaja!)
        local shouldExpand = Settings.HitboxEnabled
            and alive
            and enemy
            and (not Settings.IgnoreDowned or not downed)

        local targetPart = nil
        if shouldExpand then
            targetPart = (Settings.HitboxPart == "Head") and head or model:FindFirstChild("Torso")
        end

        if targetPart then
            if entry.origPart ~= targetPart then
                restoreEntryHitbox(entry)
                entry.origPart = targetPart
                entry.origSize = targetPart.Size
                entry.origTrans = targetPart.Transparency
                entry.origCC = targetPart.CanCollide
                entry.origMassless = targetPart.Massless
            end
            local sz = Settings.HitboxSize
            targetPart.Size = Vector3.new(sz, sz, sz)
            targetPart.Transparency = Settings.HitboxTransparency
            targetPart.CanCollide = false
            targetPart.Massless = true
        else
            restoreEntryHitbox(entry)
        end

        -- 2) ESP (Highlight + 2D Box + Info + Tracer)
        local showEsp = Settings.EspEnabled and alive and (enemy or Settings.ShowTeam)
        local col = enemy and (downed and DOWNED_COLOR or ENEMY_COLOR) or TEAM_COLOR

        if entry.hl then
            entry.hl.Enabled = showEsp and Settings.EspChams
            if entry.hl.Enabled then
                entry.hl.FillColor = col
                entry.hl.OutlineColor = col
            end
        end

        if entry.bb and entry.bbLabel then
            if showEsp and Settings.EspInfo and hrp then
                local dist = myHRP and math.floor((myHRP.Position - hrp.Position).Magnitude) or 0
                local hp = math.floor(hum.Health)
                local wpn = getWeaponName(model)
                local tag = downed and " [DOWN]" or ""
                local teamTag = enemy and "" or "[TEAM] "
                local wpnPart = (wpn ~= "" and (" | " .. wpn) or "")
                entry.bb.Adornee = hrp
                entry.bb.Enabled = true
                entry.bbLabel.Text = string.format("%s%dHP%s%s [%dm]", teamTag, hp, tag, wpnPart, dist)
                entry.bbLabel.TextColor3 = col
            else
                entry.bb.Enabled = false
            end
        end

        if showEsp and hrp then
            local topWorld = (head and head.Position or hrp.Position) + Vector3.new(0, 1.0, 0)
            local botWorld = hrp.Position - Vector3.new(0, 3.0, 0)
            local topPos, topOn = Camera:WorldToViewportPoint(topWorld)
            local botPos, botOn = Camera:WorldToViewportPoint(botWorld)
            local onScreen = (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0

            if onScreen then
                local h = math.clamp(math.abs(botPos.Y - topPos.Y), 10, vp.Y)
                local w = h * 0.55
                local cx = (topPos.X + botPos.X) * 0.5
                local yTop = math.min(topPos.Y, botPos.Y)

                if entry.box then
                    entry.box.Visible = Settings.EspBox
                    entry.box.Position = Vector2.new(cx - w * 0.5, yTop)
                    entry.box.Size = Vector2.new(w, h)
                    entry.box.Color = col
                end

                if entry.text then
                    entry.text.Visible = Settings.EspInfo
                    local dist = myHRP and math.floor((myHRP.Position - hrp.Position).Magnitude) or math.floor(topPos.Z)
                    local hp = math.floor(hum.Health)
                    local wpn = getWeaponName(model)
                    local tag = downed and " [DOWN]" or ""
                    local teamTag = enemy and "" or "[TEAM] "
                    local wpnPart = (wpn ~= "" and (" | " .. wpn) or "")
                    entry.text.Text = string.format("%s%dHP%s%s [%dm]", teamTag, hp, tag, wpnPart, dist)
                    entry.text.Position = Vector2.new(cx, yTop - 16)
                    entry.text.Color = col
                end

                if entry.tracer then
                    entry.tracer.Visible = Settings.EspTracer
                    entry.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                    entry.tracer.To = Vector2.new(cx, yTop + h)
                    entry.tracer.Color = col
                end
            else
                if entry.box then entry.box.Visible = false end
                if entry.text then entry.text.Visible = false end
                if entry.tracer then entry.tracer.Visible = false end
            end
        else
            if entry.box then entry.box.Visible = false end
            if entry.text then entry.text.Visible = false end
            if entry.tracer then entry.tracer.Visible = false end
        end
    end
end)
