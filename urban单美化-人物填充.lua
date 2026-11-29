-- urban单美化: only local appearance and preview controls.
local CityEnv = getgenv()
local old = CityEnv.CityUrbanCosmetics
if old and type(old.stop) == "function" then pcall(old.stop) end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "请进入游戏后运行")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
assert(PlayerGui, "PlayerGui 尚未加载")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local weapons = ReplicatedStorage:WaitForChild("Weapons", 15)
assert(weapons, "当前游戏缺少套装显示模块")
local clientState
local module = weapons:FindFirstChild("ClientState")
if module then
    local ok, value = pcall(require, module)
    if ok and type(value) == "table" then clientState = value end
end
local UI: any = {stopped = false, events = {}}
local extraConnections = {}
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "UrbanCosmetics", false, true
gui.DisplayOrder, gui.ZIndexBehavior, gui.Parent = 55, Enum.ZIndexBehavior.Sibling, PlayerGui
local panel = Instance.new("Frame")
panel.AnchorPoint, panel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
panel.BackgroundColor3, panel.BorderSizePixel, panel.Parent = Color3.fromRGB(20, 25, 34), 0, gui
local corner = Instance.new("UICorner")
corner.CornerRadius, corner.Parent = UDim.new(0, 12), panel
local title = Instance.new("TextLabel")
title.Text, title.Font, title.TextSize = "URBAN / 美化与人物填充", Enum.Font.GothamBold, 18
title.BackgroundTransparency, title.TextColor3 = 1, Color3.fromRGB(113, 224, 205)
title.TextXAlignment, title.Position, title.Size, title.Parent = Enum.TextXAlignment.Left,
    UDim2.fromOffset(14, 12), UDim2.new(1, -116, 0, 28), panel
local notice = Instance.new("TextLabel")
notice.Text, notice.Font, notice.TextSize = "本地显示 · 套装选择后开启 · 无外部 UI 依赖", Enum.Font.Gotham, 12
notice.BackgroundTransparency, notice.TextColor3, notice.TextWrapped = 1, Color3.fromRGB(173, 193, 202), true
notice.TextXAlignment, notice.Position, notice.Size, notice.Parent = Enum.TextXAlignment.Left,
    UDim2.fromOffset(14, 46), UDim2.new(1, -28, 0, 44), panel
local scroll = Instance.new("ScrollingFrame")
scroll.Position, scroll.Size, scroll.BackgroundTransparency, scroll.BorderSizePixel =
    UDim2.fromOffset(12, 96), UDim2.new(1, -24, 1, -108), 1, 0
scroll.AutomaticCanvasSize, scroll.CanvasSize, scroll.ScrollBarThickness = Enum.AutomaticSize.Y, UDim2.new(), 4
scroll.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 10), Enum.SortOrder.LayoutOrder, scroll
local function listen(signal, callback)
    local connection = signal:Connect(callback)
    extraConnections[#extraConnections + 1] = connection
    return connection
end
local Library: any = {Theme = {Accent = Color3.fromRGB(113, 224, 205)}}
function Library:Notification(message)
    if not UI.stopped then notice.Text = tostring(message) end
end
local function note(kind, message)
    UI.events[#UI.events + 1] = {timestamp = os.time(), kind = kind, message = tostring(message)}
    if #UI.events > 32 then table.remove(UI.events, 1) end
end
local function safe(callback, value)
    local ok, err = pcall(callback, value)
    if not ok then Library:Notification(err) end
end
local function newText(parent, text)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency, label.Font, label.TextSize = 1, Enum.Font.Gotham, 13
    label.TextColor3, label.TextWrapped, label.TextXAlignment = Color3.fromRGB(227, 237, 241), true, Enum.TextXAlignment.Left
    label.Text, label.Size, label.AutomaticSize, label.Parent = text, UDim2.new(1, -8, 0, 20), Enum.AutomaticSize.Y, parent
    return label
end
local sectionOrder = 0
local cosmeticPage: any = {}
function cosmeticPage:Section(options)
    sectionOrder += 1
    local frame = Instance.new("Frame")
    frame.BackgroundColor3, frame.BorderSizePixel = Color3.fromRGB(29, 37, 49), 0
    frame.Size, frame.AutomaticSize, frame.LayoutOrder, frame.Parent = UDim2.new(1, -8, 0, 0), Enum.AutomaticSize.Y, sectionOrder, scroll
    local rounding = Instance.new("UICorner")
    rounding.CornerRadius, rounding.Parent = UDim.new(0, 9), frame
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft, padding.PaddingRight, padding.PaddingTop, padding.PaddingBottom =
        UDim.new(0, 12), UDim.new(0, 12), UDim.new(0, 12), UDim.new(0, 12)
    padding.Parent = frame
    local stack = Instance.new("UIListLayout")
    stack.Padding, stack.SortOrder, stack.Parent = UDim.new(0, 8), Enum.SortOrder.LayoutOrder, frame
    local heading = newText(frame, options.Name)
    heading.TextColor3, heading.Font, heading.LayoutOrder = Library.Theme.Accent, Enum.Font.GothamBold, 0
    local order = 0
    local section: any = {}
    local function widget(text)
        order += 1
        local button = Instance.new("TextButton")
        button.Text, button.Font, button.TextSize, button.TextWrapped = text, Enum.Font.Gotham, 13, true
        button.TextColor3, button.BackgroundColor3, button.BorderSizePixel = Color3.fromRGB(227, 237, 241), Color3.fromRGB(41, 56, 70), 0
        button.Size, button.LayoutOrder, button.Parent = UDim2.new(1, 0, 0, 42), order, frame
        local radius = Instance.new("UICorner"); radius.CornerRadius, radius.Parent = UDim.new(0, 7), button
        return button
    end
    function section:Label(spec)
        order += 1
        local label = newText(frame, spec.Name)
        label.LayoutOrder = order
        return {SetText = function(_, text) if label.Text ~= tostring(text) then label.Text = tostring(text) end end,
            SetVisibility = function(_, visible) label.Visible = visible end}
    end
    function section:Button(spec)
        local button = widget(spec.Name)
        listen(button.Activated, function() safe(spec.Callback) end)
        return {SetVisibility = function(_, visible) button.Visible = visible end}
    end
    function section:Toggle(spec)
        local button = widget(spec.Name)
        local item: any = {Value = nil}
        function item:Set(value)
            value = value == true
            if item.Value == value then return end
            item.Value = value
            button.Text = spec.Name .. (value and "  [开启]" or "  [关闭]")
            button.BackgroundColor3 = value and Color3.fromRGB(36, 88, 82) or Color3.fromRGB(41, 56, 70)
            safe(spec.Callback or function() end, value)
        end
        function item:SetVisibility(value) button.Visible = value end
        listen(button.Activated, function() item:Set(not item.Value) end)
        item:Set(spec.Default)
        return item
    end
    function section:Dropdown(spec)
        order += 1
        local container = Instance.new("Frame")
        container.BackgroundTransparency, container.Size, container.AutomaticSize = 1, UDim2.new(1, 0, 0, 0), Enum.AutomaticSize.Y
        container.LayoutOrder, container.Parent = order, frame
        local stack = Instance.new("UIListLayout")
        stack.Padding, stack.SortOrder, stack.Parent = UDim.new(0, 5), Enum.SortOrder.LayoutOrder, container
        local header = widget(spec.Name)
        header.Parent, header.LayoutOrder = container, 0
        local item: any = {Value = spec.Default, IsOpen = false, choices = {}}
        function item:SetOpen(value)
            item.IsOpen = value == true and container.Visible
            for _, choice in ipairs(item.choices) do choice.Visible = item.IsOpen end
        end
        function item:SetVisibility(value) container.Visible = value; if not value then item:SetOpen(false) end end
        function item:Set(value)
            item.Value = value; header.Text = spec.Name .. "  /  " .. tostring(value) .. "  ▾"
            item:SetOpen(false)
            safe(spec.Callback or function() end, value)
        end
        for index, value in ipairs(spec.Items) do
            local choice = widget(tostring(value))
            choice.Parent, choice.LayoutOrder, choice.Visible = container, index, false
            item.choices[#item.choices + 1] = choice
            listen(choice.Activated, function() item:Set(value) end)
        end
        listen(header.Activated, function() item:SetOpen(not item.IsOpen) end)
        item:Set(spec.Default)
        return item
    end
    return section
end
-- Appearance lives in independent client-created models, outside the replicated character.
do
    local Cosmetic: any = {enabled = false, stopped = false, agentColor = "Black", secretBlack = false, trackerEnabled = true, shotEffects = true, shotSounds = true, screenOnKill = false, assetStatus = {}, version = 6, profile = "Moon", variant = "Bone", killEffects = true, status = "已关闭", applications = 0, shots = 0}
    UI.cosmetics = Cosmetic
    local Replicated = game:GetService("ReplicatedStorage")
    local Collection = game:GetService("CollectionService")
    local Debris = game:GetService("Debris")
    local catalog, registry, effects, poignee, moonStyle, moonSound
    local folder, bodyModel, gunModel, bodySource, gunSource, shotTool, shotConnection
    local lastGunSignature, nextGunRetry = nil, 0
    local links, hidden, effectNodes, bodyParts = {}, {}, {}, {}
    local bodyNames = {
        Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
        LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
        RightUpperArm = true, RightLowerArm = true, RightHand = true,
        LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
        RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
        ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
    }
    local profiles = {
        Moon = {label = "月亮", skin = "ShootingStars", message = "Eclipsed", color = Color3.fromRGB(139,154,177)},
        Sun = {label = "太阳", skin = "SolarWind", message = "Irradiated", color = Color3.fromRGB(255,174,58)},
        Skeleton = {label = "骷髅", message = "SixFeetUnder", color = Color3.fromRGB(222,222,205)},
        Agent = {label = "SECRET AGENT PACK", skin = "SecretAgent", message = "BlewCover", color = Color3.fromRGB(230,30,40)},
    }
    local look = {color = profiles.Moon.color, material = Enum.Material.Neon, noHead = true}
    for _, display in ipairs(Collection:GetTagged("VitrineSunMoon")) do
        local moon = display:FindFirstChild("Moon")
        local torso = moon and (moon:FindFirstChild("UpperTorso") or moon:FindFirstChild("Torso"))
        if torso and torso:IsA("BasePart") then
            local head = moon:FindFirstChild("Head")
            look.color, look.material = torso.Color, torso.Material
            look.noHead = not head or not head:IsA("BasePart") or head.Transparency >= 1
            break
        end
    end
    local function makeVisualOnly(object)
        local all = object:GetDescendants()
        table.insert(all, 1, object)
        for _, item in ipairs(all) do
            for _, tag in ipairs(item:GetTags()) do item:RemoveTag(tag) end
            if item:IsA("BasePart") then
                item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery = true, false, false, false
                item.Massless, item.CastShadow, item.LocalTransparencyModifier = true, false, 0
            elseif item:IsA("LuaSourceContainer") or item:IsA("JointInstance") or item:IsA("Constraint")
                or item:IsA("WeldConstraint") or item:IsA("BodyMover") or item:IsA("ObjectValue")
                or item:IsA("Humanoid") or item:IsA("Animator") or item:IsA("Sound") then
                item:Destroy()
            end
        end
    end
    local function hide(part, group)
        local state = hidden[part]
        if not state then
            state = {original = part.LocalTransparencyModifier, group = group}
            hidden[part] = state
        elseif part.LocalTransparencyModifier ~= 1 then
            state.original = part.LocalTransparencyModifier
        end
        if part.LocalTransparencyModifier ~= 1 then part.LocalTransparencyModifier = 1 end
    end
    local function clearGroup(group)
        for i = #links, 1, -1 do
            if links[i].group == group then table.remove(links, i) end
        end
        for i = #effectNodes, 1, -1 do
            if effectNodes[i].group == group then table.remove(effectNodes, i) end
        end
        for part, state in pairs(hidden) do
            if state.group == group then
                pcall(function()
                    if part.LocalTransparencyModifier == 1 then part.LocalTransparencyModifier = state.original end
                end)
                hidden[part] = nil
            end
        end
    end
    local function stripPartClone(copy)
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("BasePart") or item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam")
                or item.Name == "SkinOrigine" or item.Name:sub(1, 4) == "Skin" or item:IsA("SurfaceAppearance")
                or item:IsA("BillboardGui") or item:IsA("SurfaceGui") then item:Destroy() end
        end
        for name in pairs(copy:GetAttributes()) do
            if name:sub(1, 4) == "Skin" or name == "GlintColor" then copy:SetAttribute(name, nil) end
        end
    end
    local function clonePart(source, parent, group, recolor)
        local copy = source:Clone()
        assert(copy, "显示部件无法复制：" .. source.Name)
        makeVisualOnly(copy)
        stripPartClone(copy)
        if recolor then
            copy.Color, copy.Material, copy.MaterialVariant = look.color, look.material, ""
            if copy:IsA("MeshPart") then copy.TextureID = "" end
            if source.Name == "Head" and look.noHead then copy.Transparency = 1 end
            for _, item in ipairs(copy:GetDescendants()) do
                if item:IsA("SurfaceAppearance") or item:IsA("Decal") or item:IsA("Texture") then item:Destroy()
                elseif item:IsA("SpecialMesh") then item.TextureId, item.VertexColor = "", Vector3.one end
            end
        end
        copy.Parent = parent
        table.insert(links, {source = source, copy = copy, group = group, offset = CFrame.identity, body = recolor})
        hide(source, group)
        return copy
    end
    local function addCostume(template, anchor, perPart)
        local copy = template:Clone()
        local templateCF = copy.CFrame
        local pieces = {copy}
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("BasePart") then pieces[#pieces + 1] = item end
        end
        local offset = template:GetAttribute("Offset")
        if typeof(offset) ~= "CFrame" then offset = CFrame.identity end
        local scale = Vector3.one
        local ref = template:GetAttribute("RefSize")
        if typeof(ref) == "Vector3" and math.min(ref.X, ref.Y, ref.Z) > 0 then scale = anchor.Size / ref end
        local targetSize = perPart and anchor.Size * (tonumber(template:GetAttribute("PartScale")) or 1.1) or copy.Size * scale
        local area = function(v) return v.X * v.Y + v.X * v.Z + v.Y * v.Z end
        local rateScale = perPart and area(targetSize) / math.max(area(copy.Size), 0.001) or 1
        local spin = {}
        for _, part in ipairs(pieces) do spin[part] = tonumber(part:GetAttribute("Spin")) or 0 end
        makeVisualOnly(copy)
        copy.Name, copy.Size, copy.Transparency = "CityMoon_" .. template.Name, targetSize, 1
        for _, part in ipairs(pieces) do
            local relative = templateCF:ToObjectSpace(part.CFrame)
            local cf = offset * (relative.Rotation + relative.Position * scale)
            part.CFrame = anchor.CFrame * cf
            table.insert(links, {source = anchor, copy = part, group = "body", offset = cf, spin = math.rad(spin[part]), phase = 0, effect = true})
        end
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("ParticleEmitter") then
                item.Rate = (tonumber(item:GetAttribute("BaseRate")) or item.Rate) * rateScale
                table.insert(effectNodes, {object = item, group = "body", enabled = item.Enabled})
            end
        end
        copy.Parent = bodyModel
    end
    local function warnAsset(component, detail)
        Cosmetic.assetStatus[component] = tostring(detail)
    end
    local function optionalModule(parent, name)
        local module = parent and parent:FindFirstChild(name)
        if not module then return nil end
        local ok, value = pcall(require, module)
        if ok and type(value) == "table" then return value end
        return nil
    end
    local agentManifest = {
        body = "Invisible", skin = "SecretAgent", weapon = "G36",
        message = "BlewCover", kill = "Agent", tracer = "Agent", sound = "Agent",
        killTemplate = "Death.Death_Agent",
    }
    local secretFX, trackerGui, trackerLabel, trackerFill, trackerAmount, trackerIcon
    local trackerSet, trackerSteps = nil, {}
    local function destroyTracker()
        if trackerGui then trackerGui:Destroy() end
        trackerGui, trackerLabel, trackerFill, trackerAmount, trackerIcon = nil, nil, nil, nil, nil
    end
    local function applySecret(object)
        if Cosmetic.profile ~= "Agent" or not Cosmetic.secretBlack or not secretFX then return end
        local ok, err = pcall(secretFX.Apply, object, true)
        if not ok then Cosmetic.assetStatus.secretFX = "暗色效果失败：" .. tostring(err) end
    end
    local function findPath(parent, value)
        if type(value) ~= "string" or value == "" then return nil end
        local node = parent
        for segment in tostring(value or ""):gmatch("[^%.]+") do
            node = node and node:FindFirstChild(segment)
        end
        return node
    end
    local function weaponId(source)
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        local name = tool and tool:GetAttribute("Weapon")
        if type(name) == "string" then return name end
        if tool then return tool.Name end
        return source and source.Name or ""
    end
    local function jointC1(part)
        local rig = part:FindFirstAncestorOfClass("Model")
        for _, node in ipairs(rig and rig:GetDescendants() or part:GetChildren()) do
            if node:IsA("Motor6D") and node.Part1 == part then return node.Name, node.C1 end
            if node:IsA("AnimationConstraint") then
                local attachment = node.Attachment1
                if attachment and attachment.Parent == part then return node.Name, attachment.CFrame end
            end
        end
        return nil
    end
    local function bodyOffset(copy, source)
        local name, localCF = jointC1(copy)
        local sourceName, sourceCF = jointC1(source)
        if name and sourceName == name and sourceCF then return sourceCF * localCF:Inverse() end
        return CFrame.identity
    end
    local function resolveAgentAssets()
        local profile = profiles.Agent
        profile.skin, profile.message = agentManifest.skin, agentManifest.message
        Cosmetic.assetStatus = {}
        local skins = Replicated:FindFirstChild("AgentSkins")
        assert(skins and skins:FindFirstChild(Cosmetic.agentColor), "当前客户端没有 Agent " .. Cosmetic.agentColor .. " 模型")
        Cosmetic.assetStatus.body = "Invisible / " .. Cosmetic.agentColor
        local definition = catalog.Skins and catalog.Skins[agentManifest.skin]
        Cosmetic.assetStatus.camo = definition and "SecretAgent：仅 G36 整枪替换" or "SecretAgent 目录缺失"
        local model
        if definition and type(catalog.SkinVisual) == "function" then
            local ok, result = pcall(catalog.SkinVisual, agentManifest.weapon, {Skin = agentManifest.skin})
            if ok then model = result end
        end
        Cosmetic.assetStatus.gunModel = model and "G36_SecretAgent 已找到" or "G36_SecretAgent 尚未复制"
        local messages = optionalModule(Replicated, "KillMessages")
        Cosmetic.assetStatus.killScreen = messages and messages.ById and messages.ById[agentManifest.message]
            and "BlewCover / Agent 档案屏幕" or "BlewCover 屏幕目录缺失"
        local defs = optionalModule(Replicated, "KillEffects")
        local config = defs and defs.Effects and defs.Effects.Agent
        local source = config and findPath(Replicated:FindFirstChild("FX"), config.Template)
        if not source then
            local fallback = Replicated:FindFirstChild("KillFX")
            source = fallback and fallback:FindFirstChild("Agent")
        end
        Cosmetic.assetStatus.killFX = source and "Agent 原生击杀资源已找到" or "Agent 击杀资源缺失"
        local fx = Replicated:FindFirstChild("FX")
        local nativeTracer = fx and findPath(fx, "Tracers.Agent.Tracer")
        Cosmetic.assetStatus.tracer = nativeTracer and "Agent 双层曳光" or (moonStyle and "原生 TracerStyle" or "曳光缺失")
        Cosmetic.assetStatus.shotSound = moonSound and "Agent / 98642574363925" or "Agent 枪声目录缺失"
        secretFX = optionalModule(Replicated, "SecretFX")
        Cosmetic.assetStatus.secretFX = secretFX and "暗色效果可选" or "SecretFX 不可用"
        local wardrobe = optionalModule(Replicated, "WardrobeCatalog")
        trackerSet, trackerSteps = nil, {}
        if wardrobe then
            local familyId = agentManifest.body
            for key, entry in pairs(wardrobe.KillLockSets or {}) do
                if type(entry) == "table" and (key == agentManifest.body or entry.skin == agentManifest.body) then
                    trackerSet, familyId = entry, key
                    break
                end
            end
            local family = wardrobe.Families and (wardrobe.Families[familyId] or wardrobe.Families[agentManifest.body])
            if trackerSet then
                for _, style in ipairs(family and family.styles or {}) do
                    local required = trackerSet.locks and tonumber(trackerSet.locks[style.id])
                    if required then trackerSteps[#trackerSteps + 1] = {name = style.name, kills = required} end
                end
                table.sort(trackerSteps, function(a, b) return a.kills < b.kills end)
            end
        end
        Cosmetic.assetStatus.tracker = trackerSet and type(trackerSet.stat) == "string" and "读取真实计数，不改解锁状态" or "WardrobeCatalog 进度定义缺失"
    end
    local function updateAgentTracker()
        if not Cosmetic.enabled or Cosmetic.profile ~= "Agent" or not Cosmetic.trackerEnabled then destroyTracker(); return end
        if not trackerSet or type(trackerSet.stat) ~= "string" then return end
        if not trackerGui or not trackerGui.Parent then
            destroyTracker()
            local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local original = playerGui and playerGui:FindFirstChild("AgentTracker")
            local template = original and original:FindFirstChild("Tracker")
            trackerGui = Instance.new("ScreenGui")
            trackerGui.Name, trackerGui.ResetOnSpawn, trackerGui.IgnoreGuiInset = "UrbanAgentProgress", false, true
            trackerGui.DisplayOrder = 45
            if template then
                local root = template:Clone()
                for _, node in ipairs(root:GetDescendants()) do if node:IsA("LuaSourceContainer") then node:Destroy() end end
                root.Name, root.Visible = "Progress", true
                if root:IsA("CanvasGroup") then root.GroupTransparency = 0 end
                root.AnchorPoint, root.Position = Vector2.new(0, 0), UDim2.fromOffset(12, 58)
                root.Size, root.Parent = UDim2.fromOffset(260, 84), trackerGui
                local panel = root:FindFirstChild("Panel")
                trackerLabel = panel and panel:FindFirstChild("Title")
                local bar = panel and panel:FindFirstChild("Bar")
                trackerFill, trackerAmount = bar and bar:FindFirstChild("Fill"), bar and bar:FindFirstChild("Amount")
                local badge = panel and panel:FindFirstChild("Badge")
                trackerIcon = badge and badge:FindFirstChild("Icon")
            end
            if not trackerLabel then
                trackerGui:ClearAllChildren()
                local panel = Instance.new("Frame")
                panel.Name, panel.BackgroundColor3, panel.BackgroundTransparency = "Progress", Color3.fromRGB(22, 26, 33), 0.15
                panel.Size, panel.Position, panel.Parent = UDim2.fromOffset(260, 74), UDim2.fromOffset(12, 58), trackerGui
                trackerLabel = Instance.new("TextLabel")
                trackerLabel.Text, trackerLabel.Font, trackerLabel.TextSize, trackerLabel.TextWrapped = "", Enum.Font.Gotham, 13, true
                trackerLabel.TextColor3, trackerLabel.BackgroundTransparency = Color3.new(1, 1, 1), 1
                trackerLabel.Size, trackerLabel.Position, trackerLabel.Parent = UDim2.new(1, -12, 0, 58), UDim2.fromOffset(6, 4), panel
                trackerFill, trackerAmount, trackerIcon = nil, nil, nil
            end
            trackerGui.Parent = playerGui
        end
        local root = trackerGui:FindFirstChild("Progress")
        if root then root.Visible = not (clientState and (clientState.WardrobeOpen or clientState.BetaReveal)) end
        local count = tonumber(LocalPlayer:GetAttribute(trackerSet.stat))
        if not count then
            trackerLabel.Text = "AGENT · 真实统计尚未同步"
            if trackerAmount then trackerAmount.Text = "等待统计" end
            if trackerFill then trackerFill.Size = UDim2.fromScale(0, 1) end
            return
        end
        count = math.max(0, count)
        local target
        for _, entry in ipairs(trackerSteps) do if count < entry.kills then target = entry; break end end
        local title = target and ("AGENT · " .. tostring(target.name)) or "AGENT · 当前配色进度已完成"
        local amount = target and string.format("%d / %d %s KILLS", count, target.kills, tostring(trackerSet.weapon or "")) or (tostring(count) .. " KILLS")
        trackerLabel.Text = trackerAmount and title or title .. "\n" .. amount
        if trackerAmount then trackerAmount.Text = amount end
        if trackerFill then trackerFill.Size = UDim2.fromScale(target and math.clamp(count / math.max(1, target.kills), 0, 1) or 1, 1) end
        if trackerIcon and trackerSet.icon then trackerIcon.Image = trackerSet.icon end
    end
    local function buildAgentGun(source)
        local name = weaponId(source)
        if name ~= agentManifest.weapon then
            Cosmetic.assetStatus.camo = "SecretAgent 仅适配 G36；当前武器 " .. name
            return
        end
        local ok, template = pcall(catalog.SkinVisual, name, {Skin = agentManifest.skin})
        if not ok or not template or not template:IsA("Model") or not template.PrimaryPart then
            Cosmetic.assetStatus.gunModel = "G36_SecretAgent 缺失，保留原枪"
            return
        end
        local anchor = source:IsA("Model") and source.PrimaryPart or source:FindFirstChildWhichIsA("BasePart", true)
        if not anchor then Cosmetic.assetStatus.gunModel = "当前枪械显示根部件缺失"; return end
        local copy = template:Clone()
        gunModel = copy
        local templateRoot = copy.PrimaryPart
        local templateRootCF = templateRoot.CFrame
        local visualFolder = Replicated:FindFirstChild("WeaponVisuals")
        local baseModel = visualFolder and visualFolder:FindFirstChild(name)
        local baseRoot = baseModel and (baseModel:IsA("Model") and baseModel.PrimaryPart or baseModel:FindFirstChildWhichIsA("BasePart", true))
        local mods = {Skin = agentManifest.skin}
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        local encoded = tool and tool:GetAttribute("Mods")
        if encoded and type(catalog.Decode) == "function" then
            local decoded, value = pcall(catalog.Decode, encoded)
            if decoded and type(value) == "table" then mods = table.clone(value); mods.Skin = agentManifest.skin end
        end
        copy:SetAttribute("SkinShot", true)
        if type(catalog.Apply) == "function" then
            local applied, err = pcall(catalog.Apply, copy, name, mods)
            if not applied then warnAsset("attachments", tostring(err)) end
        end
        local unique, duplicate = {}, {}
        for _, part in ipairs(source:GetDescendants()) do
            if part:IsA("BasePart") then
                if unique[part.Name] then duplicate[part.Name] = true else unique[part.Name] = part end
            end
        end
        makeVisualOnly(copy)
        local count = 0
        for _, part in ipairs(copy:GetDescendants()) do
            if part:IsA("BasePart") then
                local live = not duplicate[part.Name] and unique[part.Name] or nil
                local canonical = baseModel and baseModel:FindFirstChild(part.Name, true)
                local relative = templateRootCF:ToObjectSpace(part.CFrame)
                local offset
                if live and canonical and canonical:IsA("BasePart") and baseRoot then
                    offset = baseRoot.CFrame:ToObjectSpace(canonical.CFrame):Inverse() * relative
                else live, offset = anchor, relative end
                part.CFrame = live.CFrame * offset
                links[#links + 1] = {source = live, copy = part, group = "gun", offset = offset, effect = true}
                count += 1
            elseif part:IsA("ParticleEmitter") then
                effectNodes[#effectNodes + 1] = {object = part, group = "gun", enabled = part.Enabled}
            end
        end
        assert(count > 0, "G36 专属模型没有部件")
        applySecret(copy)
        copy.Name, copy.Parent = "UrbanG36SecretAgent", folder
        for _, part in ipairs(source:GetDescendants()) do if part:IsA("BasePart") then hide(part, "gun") end end
        Cosmetic.assetStatus.gunModel = "G36_SecretAgent 已应用 / " .. count .. " 个部件"
        Cosmetic.assetStatus.camo = "SecretAgent 专属模型，保留原材质贴图"
        Cosmetic.applications += 1
    end
    local function agentTracer(origin, destination)
        local template = findPath(Replicated:FindFirstChild("FX"), "Tracers.Agent.Tracer")
        if not template then return false end
        local beams = {}
        for _, node in ipairs(template:GetDescendants()) do if node:IsA("Beam") then beams[#beams + 1] = node end end
        if #beams == 0 then return false end
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency, holder.CFrame = "UrbanAgentTracer", Vector3.one * 0.05, 1, CFrame.new(origin)
        holder.Anchored, holder.CanCollide, holder.CanTouch, holder.CanQuery, holder.CastShadow = true, false, false, false, false
        local first, last = Instance.new("Attachment"), Instance.new("Attachment")
        first.Parent, last.Parent, last.Position = holder, holder, destination - origin
        for _, beam in ipairs(beams) do
            local copy = beam:Clone()
            copy.Attachment0, copy.Attachment1, copy.Enabled, copy.Parent = first, last, true, holder
        end
        applySecret(holder)
        holder.Parent = folder
        Debris:AddItem(holder, 0.12)
        return true
    end
    local function buildAgentBody(character)
        clearGroup("body")
        if bodyModel then bodyModel:Destroy() end
        local skins = Replicated:FindFirstChild("AgentSkins")
        local template = skins and skins:FindFirstChild(Cosmetic.agentColor)
        assert(template and template:IsA("Model"), "Agent 配色模型缺失")
        local model = template:Clone()
        assert(model, "Agent 模型无法复制")
        bodyModel = model
        local appearanceHumanoid = model:FindFirstChildOfClass("Humanoid")
        local attachments = {}
        local firstSource = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso")
        assert(firstSource and firstSource:IsA("BasePart"), "角色骨架尚未加载")
        local templateRoot = model:FindFirstChild(firstSource.Name)
        if templateRoot and templateRoot:IsA("BasePart") then
            local ratio = firstSource.Size.Y / math.max(templateRoot.Size.Y, 0.01)
            model:ScaleTo(math.clamp(model:GetScale() * ratio, 0.5, 2))
        end
        for _, node in ipairs(model:GetDescendants()) do
            if node:IsA("BasePart") then node.Anchored = true
            elseif node:IsA("JointInstance") or node:IsA("WeldConstraint") or node:IsA("Constraint") then
                pcall(function() node.Enabled = false end)
            end
        end
        bodySource, bodyParts = character, {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and bodyNames[part.Name] then bodyParts[part.Name] = part end
        end
        for _, copy in ipairs(model:GetChildren()) do
            if copy:IsA("BasePart") then
                local source = character:FindFirstChild(copy.Name)
                if source and source:IsA("BasePart") then
                    local offset = bodyOffset(copy, source)
                    copy.CFrame = source.CFrame * offset
                    links[#links + 1] = {source = source, copy = copy, group = "body", offset = offset, body = true}
                    if copy.Name ~= "HumanoidRootPart" then hide(source, "body") end
                    for _, attachment in ipairs(copy:GetChildren()) do
                        if attachment:IsA("Attachment") then
                            attachments[attachment.Name] = {source = source, offset = offset, localCF = attachment.CFrame}
                        end
                    end
                else copy:Destroy() end
            end
        end
        for _, accessory in ipairs(model:GetChildren()) do
            if accessory:IsA("Accessory") then
                local handle = accessory:FindFirstChild("Handle")
                local attachment = handle and handle:FindFirstChildOfClass("Attachment")
                local anchor = attachment and attachments[attachment.Name]
                if handle and handle:IsA("BasePart") and anchor then
                    local offset = anchor.offset * anchor.localCF * attachment.CFrame:Inverse()
                    handle.CFrame = anchor.source.CFrame * offset
                    links[#links + 1] = {source = anchor.source, copy = handle, group = "body", offset = offset, effect = true}
                elseif handle and handle:IsA("BasePart") and templateRoot and templateRoot:IsA("BasePart") then
                    local original = template:FindFirstChild(firstSource.Name)
                    local originalHandle = template:FindFirstChild(accessory.Name)
                    originalHandle = originalHandle and originalHandle:FindFirstChild("Handle")
                    local offset = original and originalHandle and original.CFrame:ToObjectSpace(originalHandle.CFrame) or CFrame.identity
                    handle.CFrame = firstSource.CFrame * offset
                    links[#links + 1] = {source = firstSource, copy = handle, group = "body", offset = offset, effect = true}
                else
                    warnAsset(accessory.Name, "附件连接点缺失")
                    accessory:Destroy()
                end
            end
        end
        -- Keep the cloned Humanoid for classic clothing rendering; strip all executable/physics drivers.
        for _, node in ipairs(model:GetDescendants()) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("Animator")
                or node:IsA("ObjectValue") or node:IsA("Sound") then
                node:Destroy()
            elseif node:IsA("BasePart") then
                node.Anchored, node.CanCollide, node.CanTouch, node.CanQuery = true, false, false, false
                node.Massless, node.CastShadow, node.LocalTransparencyModifier = true, false, 0
            elseif node:IsA("ParticleEmitter") then
                effectNodes[#effectNodes + 1] = {object = node, group = "body", enabled = node.Enabled}
            end
        end
        if not appearanceHumanoid then appearanceHumanoid = Instance.new("Humanoid"); appearanceHumanoid.Parent = model end
        appearanceHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        appearanceHumanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        appearanceHumanoid.BreakJointsOnDeath, appearanceHumanoid.RequiresNeck = false, false
        pcall(function() appearanceHumanoid.EvaluateStateMachine = false end)
        applySecret(model)
        model.Name, model.Parent = "CityLocalAgent", folder
        Cosmetic.applications += 1
    end

    local function buildBody(character)
        if Cosmetic.profile == "Agent" then buildAgentBody(character); return end
        clearGroup("body")
        if bodyModel then bodyModel:Destroy() end
        bodyModel = Instance.new("Model")
        bodyModel.Name, bodyModel.Parent = "CityLocalCharacter", folder
        local skeletons = Replicated:FindFirstChild("SkeletonSkins")
        local skeleton = Cosmetic.profile == "Skeleton" and skeletons and skeletons:FindFirstChild(Cosmetic.variant)
        if Cosmetic.profile == "Skeleton" then assert(skeleton, "骷髅颜色资源未就绪") end
        bodySource = character
        bodyParts = {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and bodyNames[part.Name] then
                bodyParts[part.Name] = part
                if skeleton then
                    local template = skeleton:FindFirstChild(part.Name)
                    assert(template and template:IsA("BasePart"), "骷髅只适配 R15：" .. part.Name)
                    local copy = template:Clone()
                    makeVisualOnly(copy)
                    local scale = part.Size.Y / math.max(0.01, template.Size.Y)
                    copy.Size = template.Size * scale
                    copy.CFrame, copy.Parent = part.CFrame, bodyModel
                    table.insert(links, {source = part, copy = copy, group = "body", offset = CFrame.identity, body = true})
                    hide(part, "body")
                else
                    clonePart(part, bodyModel, "body", true)
                end
            end
        end
        local assets = Replicated:FindFirstChild("CostumeFX")
        local head, moon = character:FindFirstChild("Head"), assets and assets:FindFirstChild(Cosmetic.profile)
        if head and head:IsA("BasePart") and moon and moon:IsA("BasePart") then addCostume(moon, head, false) end
        local specks = assets and assets:FindFirstChild(Cosmetic.profile .. "Specks")
        if specks and specks:IsA("BasePart") then
            local skip = "," .. tostring(specks:GetAttribute("SkipParts") or "Head"):gsub("%s", "") .. ","
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") and bodyNames[part.Name] and not skip:find("," .. part.Name .. ",", 1, true) then addCostume(specks, part, true) end
            end
        end
    end
    local function buildGun(source)
        clearGroup("gun")
        if gunModel then gunModel:Destroy() end
        gunModel, gunSource = nil, source
        if not source or not profiles[Cosmetic.profile].skin then return end
        if Cosmetic.profile == "Agent" then
            nextGunRetry = os.clock() + 2
            buildAgentGun(source)
            return
        end
        gunModel = Instance.new("Model")
        gunModel.Name, gunModel.Parent = "CityMoonWeapon", folder
        local reverse = {}
        for _, part in ipairs(source:GetDescendants()) do
            local oldDecor, ancestor = false, part
            while ancestor ~= source and ancestor do
                if ancestor.Name == "SkinAura" or ancestor.Name == "TagPlaque" or ancestor.Name:sub(1, 10) == "SkinDecor_" then
                    oldDecor = true
                    break
                end
                ancestor = ancestor.Parent
            end
            if part:IsA("BasePart") and not oldDecor then
                local copy = clonePart(part, gunModel, "gun", false)
                reverse[copy] = part
                if source:IsA("Model") and source.PrimaryPart == part then gunModel.PrimaryPart = copy end
            end
        end
        gunModel.PrimaryPart = gunModel.PrimaryPart or gunModel:FindFirstChildWhichIsA("BasePart")
        assert(gunModel.PrimaryPart, "武器显示模型没有可用部件")
        catalog.SkinTool(gunModel, {Skin = profiles[Cosmetic.profile].skin})
        for _, part in ipairs(gunModel:GetDescendants()) do
            if part:IsA("BasePart") and not reverse[part] then
                local anchor = gunModel.PrimaryPart
                for _, weld in ipairs(part:GetDescendants()) do
                    if weld:IsA("JointInstance") or weld:IsA("WeldConstraint") then
                        if reverse[weld.Part0] then anchor = weld.Part0; break end
                        if reverse[weld.Part1] then anchor = weld.Part1; break end
                    end
                end
                part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
                table.insert(links, {source = reverse[anchor], copy = part, group = "gun", offset = anchor.CFrame:ToObjectSpace(part.CFrame)})
            end
        end
        for _, item in ipairs(gunModel:GetDescendants()) do
            if item:IsA("JointInstance") or item:IsA("WeldConstraint") then item:Destroy()
            elseif item:IsA("ParticleEmitter") then table.insert(effectNodes, {object = item, group = "gun", enabled = item.Enabled}) end
        end
        Cosmetic.applications = Cosmetic.applications + 1
    end
    local function localShot()
        if not Cosmetic.enabled or not folder or not shotTool or shotTool.Parent ~= LocalPlayer.Character then return end
        if not Cosmetic.shotEffects and not Cosmetic.shotSounds then return end
        if not moonStyle and not moonSound then return end
        local handle = poignee.Of(shotTool)
        local muzzle = gunModel and gunModel:FindFirstChild("Muzzle", true)
            or (handle and handle:FindFirstChild("Muzzle"))
        local camera = workspace.CurrentCamera
        if not camera or not muzzle or not muzzle:IsA("Attachment") then return end
        Cosmetic.shots = Cosmetic.shots + 1
        local origin, view = muzzle.WorldPosition, camera.ViewportSize * 0.5
        local ray = camera:ViewportPointToRay(view.X, view.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LocalPlayer.Character, folder, camera, workspace:FindFirstChild("FX")}
        params.IgnoreWater = true
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
        local destination = hit and hit.Position or ray.Origin + ray.Direction * 1500
        if Cosmetic.shotEffects then
            local custom = Cosmetic.profile == "Agent" and agentTracer(origin, destination)
            if not custom and moonStyle then
                effects.Tracer(origin, destination, false, nil, profiles[Cosmetic.profile].color, moonStyle)
            end
        end
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency = "CityMoonShot", Vector3.one * 0.05, 1
        holder.Anchored, holder.CanCollide, holder.CanTouch, holder.CanQuery = true, false, false, false
        holder.CFrame, holder.Parent = muzzle.WorldCFrame * CFrame.Angles(-math.pi / 2, 0, 0), folder
        Debris:AddItem(holder, 3)
        if Cosmetic.shotEffects and moonStyle and moonStyle.flash then
            local flash = moonStyle.flash:Clone()
            makeVisualOnly(flash)
            applySecret(flash)
            flash.Parent = holder
            for _, item in ipairs(flash:GetDescendants()) do
                if item:IsA("ParticleEmitter") then item:Emit(tonumber(item:GetAttribute("EmitCount")) or 3) end
            end
        end
        if not moonSound or not Cosmetic.shotSounds then return end
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://" .. tostring(moonSound.Sound)
        local variance = tonumber(moonSound.PitchVar) or 0
        sound.Volume, sound.PlaybackSpeed = moonSound.Volume or 1, (moonSound.Speed or 1) * (1 + (math.random() * 2 - 1) * variance)
        sound.RollOffMaxDistance, sound.Parent = 120, holder
        sound:Play()
    end
    local function disconnectShot()
        if shotConnection then shotConnection:Disconnect(); shotConnection = nil end
        shotTool = nil
    end
    local function protectedState(character)
        local values = {}
        for _, name in ipairs({"TracerFX", "KillFX", "SkyFX", "KillMsg", "ShotSound"}) do
            values[#values + 1] = "P|" .. name .. "|" .. tostring(LocalPlayer:GetAttribute(name))
        end
        if character then
            values[#values + 1] = "C|CostumeFX|" .. tostring(character:GetAttribute("CostumeFX"))
            for _, item in ipairs(character:GetDescendants()) do
                if not item:FindFirstAncestorWhichIsA("Tool") then
                    if item:IsA("MeshPart") then values[#values + 1] = "M|" .. item.Name .. "|" .. item.MeshId .. "|" .. item.TextureID
                    elseif item:IsA("SpecialMesh") then values[#values + 1] = "H|" .. item.MeshId .. "|" .. item.TextureId
                    elseif item:IsA("Shirt") then values[#values + 1] = "S|" .. item.ShirtTemplate
                    elseif item:IsA("Pants") then values[#values + 1] = "P|" .. item.PantsTemplate
                    elseif item:IsA("ShirtGraphic") then values[#values + 1] = "G|" .. item.Graphic
                    elseif item:IsA("Decal") and item.Name == "face" then values[#values + 1] = "F|" .. item.Texture end
                end
            end
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Tool") then
                    for _, name in ipairs({"Weapon", "Mods", "ShotSound"}) do
                        values[#values + 1] = "T|" .. item.Name .. "|" .. name .. "|" .. tostring(item:GetAttribute(name))
                    end
                end
            end
        end
        table.sort(values)
        return table.concat(values, "\n")
    end
    local previewGui, previewConnection, previewHandle
    local transforms = {}
    local function stopTransform(character)
        local state=transforms[character]
        if not state then return end
        transforms[character]=nil
        state.model:Destroy()
        for part,alpha in pairs(state.hidden) do
            if part.Parent and part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=alpha end
        end
    end
    local function clearTransforms()
        local all={}
        for character in pairs(transforms) do all[#all+1]=character end
        for _,character in ipairs(all) do stopTransform(character) end
    end
    local function skeletonTransform(character)
        if not character or transforms[character] or not folder then return end
        local assets=Replicated:FindFirstChild("FX")
        local death=assets and assets:FindFirstChild("Death")
        local template=death and death:FindFirstChild("SqueletteKill")
        local lower=character:FindFirstChild("LowerTorso")
        if not template or not lower then return end
        local model=template:Clone()
        makeVisualOnly(model)
        local sourceRoot=lower:FindFirstChild("RootRigAttachment")
        local copyRoot=model.LowerTorso:FindFirstChild("RootRigAttachment")
        if not sourceRoot or not copyRoot then model:Destroy();return end
        local scale=math.clamp(lower.Size.Y/model.LowerTorso.Size.Y,0.5,2)
        for _,part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") then
                part.Size*=scale
                for _,a in ipairs(part:GetChildren()) do if a:IsA("Attachment") then a.Position*=scale end end
            end
        end
        local joints={
            {"UpperTorso","LowerTorso","WaistRigAttachment"},{"Head","UpperTorso","NeckRigAttachment"},
            {"LeftUpperArm","UpperTorso","LeftShoulderRigAttachment"},{"LeftLowerArm","LeftUpperArm","LeftElbowRigAttachment"},{"LeftHand","LeftLowerArm","LeftWristRigAttachment"},
            {"RightUpperArm","UpperTorso","RightShoulderRigAttachment"},{"RightLowerArm","RightUpperArm","RightElbowRigAttachment"},{"RightHand","RightLowerArm","RightWristRigAttachment"},
            {"LeftUpperLeg","LowerTorso","LeftHipRigAttachment"},{"LeftLowerLeg","LeftUpperLeg","LeftKneeRigAttachment"},{"LeftFoot","LeftLowerLeg","LeftAnkleRigAttachment"},
            {"RightUpperLeg","LowerTorso","RightHipRigAttachment"},{"RightLowerLeg","RightUpperLeg","RightKneeRigAttachment"},{"RightFoot","RightLowerLeg","RightAnkleRigAttachment"}}
        local state={model=model,root=lower,offset=CFrame.new(sourceRoot.Position-copyRoot.Position),hidden={},joints={},start=os.clock()}
        for _,joint in ipairs(joints) do
            local child,parent=model:FindFirstChild(joint[1]),model:FindFirstChild(joint[2])
            local sourceChild,sourceParent=character:FindFirstChild(joint[1]),character:FindFirstChild(joint[2])
            local ca=child and child:FindFirstChild(joint[3])
            local pa=parent and parent:FindFirstChild(joint[3])
            local sca=sourceChild and sourceChild:FindFirstChild(joint[3])
            local spa=sourceParent and sourceParent:FindFirstChild(joint[3])
            if ca and pa and sca and spa then
                state.joints[#state.joints+1]={child=child,parent=parent,ca=ca.CFrame:Inverse(),pa=pa.CFrame,sc=sourceChild,sp=sourceParent,sca=sca.CFrame,spa=spa.CFrame}
            end
        end
        for _,v in ipairs(character:GetDescendants()) do
            if v:IsA("BasePart") then state.hidden[v]=v.LocalTransparencyModifier end
        end
        model.Name,model.Parent="CitySkeletonTransform",folder
        transforms[character]=state
    end
    table.insert(extraConnections,RunService.RenderStepped:Connect(function()
        for character,state in pairs(transforms) do
            local hum=character:FindFirstChildOfClass("Humanoid")
            local revived=os.clock()-state.start>0.5 and hum and hum.Health>0 and character:GetAttribute("Downed")~=true
            if not character.Parent or not state.root.Parent or not folder or revived or os.clock()-state.start>45 then
                stopTransform(character)
            else
                state.model.LowerTorso.CFrame=state.root.CFrame*state.offset
                for _,joint in ipairs(state.joints) do
                    if joint.sc.Parent and joint.sp.Parent then
                        local rotation=(joint.sp.CFrame*joint.spa):ToObjectSpace(joint.sc.CFrame*joint.sca).Rotation
                        joint.child.CFrame=joint.parent.CFrame*joint.pa*rotation*joint.ca
                    end
                end
                for part in pairs(state.hidden) do if part.Parent then part.LocalTransparencyModifier=1 end end
            end
        end
    end))
    local function closePreview()
        if previewConnection then previewConnection:Disconnect();previewConnection=nil end
        if type(previewHandle)=="function" then pcall(previewHandle)
        elseif type(previewHandle)=="table" then
            local stop=previewHandle.Stop or previewHandle.stop or previewHandle.Destroy or previewHandle.Cleanup
            if stop then pcall(stop,previewHandle) end
        end
        previewHandle=nil
        if previewGui then previewGui:Destroy();previewGui=nil end
    end
    local activeKillModels = {}
    local function playKillEffect(position, victim)
        if not folder then return end
        local id = Cosmetic.profile
        local defs = optionalModule(Replicated, "KillEffects")
        local config = defs and defs.Effects and defs.Effects[id]
        assert(config, "击杀特效目录不存在：" .. id)
        local source = findPath(Replicated:FindFirstChild("FX"), config.Template)
        if not source then
            local old = Replicated:FindFirstChild("KillFX")
            source = old and old:FindFirstChild(id)
        end
        assert(source, "击杀模板尚未复制：" .. tostring(config.Template))
        local copy = source:Clone()
        local root = copy:IsA("BasePart") and copy or (copy:IsA("Model") and copy.PrimaryPart)
            or copy:FindFirstChildWhichIsA("BasePart", true)
        if not root then copy:Destroy(); error("击杀模板无根部件") end
        local camera = workspace.CurrentCamera
        local distance = camera and (camera.CFrame.Position - position).Magnitude or 0
        local scale = defs.ScaleFor(distance, config)
        local old = root.CFrame
        local target = CFrame.new(position + (config.Offset or Vector3.zero) * scale) * old.Rotation
        local nodes = copy:GetDescendants()
        table.insert(nodes, 1, copy)
        local emitters = {}
        local offsets = {}
        for _, node in ipairs(nodes) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("BasePart") then
                offsets[node] = old:ToObjectSpace(node.CFrame)
                node.Anchored, node.CanCollide, node.CanTouch, node.CanQuery, node.CastShadow = true, false, false, false, false
            elseif node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("Sound") then
                node:Destroy()
            end
        end
        for _, node in ipairs(nodes) do
            if node:IsA("BasePart") then
                local offset = offsets[node]
                node.Size = node.Size * scale
                node.CFrame = target * (offset.Rotation + offset.Position * scale)
            elseif node:IsA("Attachment") then node.Position = node.Position * scale
            elseif node:IsA("ParticleEmitter") then
                local points = {}
                for i, point in ipairs(node.Size.Keypoints) do
                    points[i] = NumberSequenceKeypoint.new(point.Time, point.Value * scale, point.Envelope * scale)
                end
                node.Size = NumberSequence.new(points)
                node.Speed = NumberRange.new(node.Speed.Min * scale, node.Speed.Max * scale)
                node.Acceleration = node.Acceleration * scale
                emitters[#emitters + 1] = {node = node, enabled = node.Enabled}
                node.Enabled = false
            elseif node:IsA("Beam") then node.Width0 *= scale; node.Width1 *= scale
            elseif node:IsA("Light") then node.Range = math.min(60, node.Range * scale) end
        end
        applySecret(copy)
        copy.Name, copy.Parent = "UrbanKill_" .. id, folder
        while #activeKillModels >= 6 do local oldModel = table.remove(activeKillModels, 1); if oldModel.Parent then oldModel:Destroy() end end
        activeKillModels[#activeKillModels + 1] = copy
        if config.Sound and Cosmetic.shotSounds then
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://" .. tostring(config.Sound)
            local factor = type(defs.SoundVolumeFor) == "function" and defs.SoundVolumeFor(distance, false, config) or 1
            sound.Volume, sound.TimePosition = (config.Volume or 1) * factor, config.SoundStart or 0
            sound.RollOffMinDistance, sound.RollOffMaxDistance = config.SoundNear or 20, config.SoundFar or 250
            sound.Parent = root
            sound:Play()
        end
        local duration = 3
        for _, entry in ipairs(emitters) do
            local node = entry.node
            local delay = math.clamp(tonumber(node:GetAttribute("EmitDelay")) or 0, 0, 8)
            local count = tonumber(node:GetAttribute("EmitCount"))
            if count == nil then count = entry.enabled and 10 or 0 end
            duration = math.max(duration, delay + node.Lifetime.Max + 0.3)
            if count > 0 then
                task.delay(delay, function()
                    if copy.Parent and node.Parent then node:Emit(math.clamp(math.floor(count), 0, 200)) end
                end)
            end
        end
        Debris:AddItem(copy, math.clamp(duration, 5, 20))
        Cosmetic.killPreviews = (Cosmetic.killPreviews or 0) + 1
        if id == "Skeleton" and victim then skeletonTransform(victim) end
    end
    function Cosmetic.previewKill()
        assert(Cosmetic.enabled,"请先开启本地美化")
        local camera=workspace.CurrentCamera
        local pos=camera.CFrame.Position+camera.CFrame.LookVector*12
        playKillEffect(pos)
        if Cosmetic.profile=="Skeleton" then
            local assets=Replicated:FindFirstChild("FX")
            local template=assets and assets:FindFirstChild("Death") and assets.Death:FindFirstChild("SqueletteKill")
            if template then
                local dummy=template:Clone()
                makeVisualOnly(dummy)
                dummy.Name,dummy.Parent="CityTransformPreview",folder
                dummy:PivotTo(CFrame.new(pos))
                skeletonTransform(dummy)
                Debris:AddItem(dummy,5)
            end
        end
    end
    function Cosmetic.previewScreen(context)
        closePreview()
        context = type(context) == "table" and context or {}
        local messages = optionalModule(Replicated, "KillMessages")
        local messageId = profiles[Cosmetic.profile].message
        local entry = messages and messages.ById and messages.ById[messageId]
        assert(entry, "击杀屏幕目录缺失：" .. tostring(messageId))
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local source = game:GetService("StarterGui"):FindFirstChild("DeathScreen")
            or (playerGui and playerGui:FindFirstChild("DeathScreen"))
        assert(source and source:FindFirstChild("Bandeau"), "DeathScreen.Bandeau 尚未复制")
        previewGui = Instance.new("ScreenGui")
        previewGui.Name, previewGui.ResetOnSpawn, previewGui.IgnoreGuiInset = "UrbanPackPreview", false, true
        previewGui.DisplayOrder, previewGui.Parent = 120, playerGui
        local root = source.Bandeau:Clone()
        for _, node in ipairs(root:GetDescendants()) do
            if node:IsA("LuaSourceContainer") then node:Destroy()
            elseif node:IsA("Sound") then node:Stop() end
        end
        root.AnchorPoint, root.Position, root.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 0.42)
        root.Visible, root.Parent = true, previewGui
        local killer = context.killer or LocalPlayer.DisplayName
        local textLabel = root:FindFirstChild("Text")
        local formatted = messages.Format(messageId, killer, messages.LocalLang(), function(name)
            return string.format('<font color="#%s">%s</font>', entry.color:ToHex(), messages.Escape(name))
        end)
        if textLabel then textLabel.RichText, textLabel.Text = true, formatted end
        local themes = root:FindFirstChild("Themes")
        local theme = themes and themes:FindFirstChild(entry.theme)
        assert(theme, "屏幕主题缺失：" .. tostring(entry.theme))
        for _, node in ipairs(themes:GetChildren()) do if node:IsA("GuiObject") then node.Visible = node == theme end end
        for _, node in ipairs(root:GetChildren()) do
            if node:IsA("GuiObject") and node.Name:sub(1, 5) == "Liser" then node.BackgroundColor3 = entry.color end
        end
        local dossier = theme:FindFirstChild("Dossier", true)
        local dossierMode = dossier ~= nil and (entry.theme == "Agent" or theme:GetAttribute("Dossier"))
        if dossierMode then
            local animator = optionalModule(Replicated, "DossierKillScreen")
            assert(animator and type(animator.Play) == "function", "DossierKillScreen.Play 不可用")
            dossier.Parent, dossier.AnchorPoint = previewGui, Vector2.new(0.5, 0.5)
            dossier.Position, dossier.Size, dossier.Visible = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.96, 0.94), true
            root.Visible = false
            previewHandle = animator.Play(dossier, {
                victim = context.victim or LocalPlayer.DisplayName,
                victimId = context.victimId or LocalPlayer.UserId,
                accountAge = context.accountAge or LocalPlayer.AccountAge,
                killer = killer, weapon = context.weapon or weaponId(gunSource), sons = Cosmetic.shotSounds,
                typed = messages.Format(messages.DEFAULT, killer, messages.LocalLang()), message = formatted,
            })
            Cosmetic.assetStatus.killScreen = "BlewCover / DossierKillScreen 已播放"
        end
        local animated = {}
        if not dossierMode then
            for index, node in ipairs(theme:GetDescendants()) do
                if node:IsA("ImageLabel") or node:IsA("ImageButton") then
                    animated[#animated + 1] = {object = node, rotation = node.Rotation, position = node.Position,
                        alpha = node.ImageTransparency, spin = tonumber(node:GetAttribute("Spin")) or 0,
                        rise = tonumber(node:GetAttribute("Rise")) or 0, twinkle = node:GetAttribute("Twinkle"), phase = index * 0.71}
                elseif node:IsA("Sound") and Cosmetic.shotSounds then
                    task.delay(tonumber(node:GetAttribute("Delai")) or 0, function() if node.Parent then node:Play() end end)
                end
            end
        end
        local elapsed = 0
        previewConnection = RunService.RenderStepped:Connect(function(dt)
            elapsed += dt
            for _, entry in ipairs(animated) do
                local node = entry.object
                if node.Parent then
                    node.Rotation = entry.rotation + elapsed * entry.spin
                    if entry.twinkle then node.ImageTransparency = entry.alpha + (1 - entry.alpha) * (math.sin(elapsed * 2 + entry.phase) * 0.5 + 0.5) end
                    if entry.rise > 0 then node.Position = UDim2.new(entry.position.X.Scale, entry.position.X.Offset, 1.3 - (elapsed * entry.rise + entry.phase) % 1 * 1.6, 0) end
                end
            end
            if elapsed > 8 then closePreview() end
        end)
        local close = Instance.new("TextButton")
        close.Name, close.Text, close.TextSize = "Close", "关闭预览", 16
        close.Size, close.Position = UDim2.fromOffset(112, 40), UDim2.new(1, -124, 0, 12)
        close.BackgroundColor3, close.TextColor3, close.ZIndex, close.Parent = Color3.fromRGB(22, 27, 38), Color3.new(1, 1, 1), 100, previewGui
        close.Activated:Connect(closePreview)
    end
    local function showFeed(victimName)
        local playerGui=LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local feed=playerGui and playerGui:FindFirstChild("KillFeed")
        local holder=feed and feed:FindFirstChild("Frame")
        local template=holder and holder:FindFirstChild("Frame1")
        local styles=feed and feed:FindFirstChild("Styles")
        if not template or not styles then return end
        local lineModule=(require :: any)(Replicated:FindFirstChild("KillFeedLine"))
        local messages=(require :: any)(Replicated:FindFirstChild("KillMessages"))
        local style=styles:FindFirstChild(Cosmetic.profile)
        local line=lineModule.Build(template,messages.Escape(LocalPlayer.DisplayName),messages.Escape(victimName),style)
        line.row.Name,line.row.Parent,line.row.Visible="CityLocalFeed",holder,true
        line.fit()
        lineModule.Enter(line)
        task.delay(4,function()
            if line.row.Parent then lineModule.Leave(line);Debris:AddItem(line.row,1) end
        end)
        if folder then
            local connection
            connection=folder.Destroying:Connect(function() connection:Disconnect();line.row:Destroy() end)
            task.delay(6,function() if connection.Connected then connection:Disconnect() end end)
        end
    end
    function Cosmetic.previewFeed() showFeed("Preview") end
    Cosmetic.closePreview=closePreview
    local killRemote=Replicated:FindFirstChild("Remotes") and Replicated.Remotes:FindFirstChild("KillFeed")
    if killRemote then table.insert(extraConnections,killRemote.OnClientEvent:Connect(function(data)
        if not Cosmetic.enabled or not Cosmetic.killEffects or type(data)~="table" or tonumber(data.k)~=LocalPlayer.UserId then return end
        local ok,err=pcall(function()
            local victim=Players:GetPlayerByUserId(tonumber(data.v) or 0)
            local root=victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart")
            if root then playKillEffect(root.Position,victim.Character) end
            showFeed(tostring(data.vn or "Player"))
            if Cosmetic.screenOnKill then
                Cosmetic.previewScreen({victim = data.vn or "Player", victimId = tonumber(data.v),
                    accountAge = victim and victim.AccountAge, weapon = weaponId(gunSource), killer = LocalPlayer.DisplayName})
            end
        end)
        if not ok then Cosmetic.lastError=tostring(err) end
    end)) end

    local function cleanup()
        closePreview()
        destroyTracker()
        table.clear(activeKillModels)
        lastGunSignature, nextGunRetry = nil, 0
        clearTransforms()
        disconnectShot()
        clearGroup("body"); clearGroup("gun")
        if folder then folder:Destroy() end
        folder, bodyModel, gunModel, bodySource, gunSource = nil, nil, nil, nil, nil
        bodyParts = {}
    end
    local function handleError(message)
        Cosmetic.enabled, Cosmetic.lastError = false, tostring(message)
        cleanup()
        if UI.moonToggle then UI.moonToggle:Set(false) end
        Cosmetic.status = "加载失败，已还原显示"
        Library:Notification("套装美化：" .. tostring(message), 4, Library.Theme.Accent)
    end
    function Cosmetic.refresh()
        if not Cosmetic.enabled or Cosmetic.stopped then return end
        if folder and not folder.Parent then cleanup() end
        if not folder then
            folder = Instance.new("Folder")
            folder.Name, folder.Parent = "UrbanCosmeticsLocal", workspace.CurrentCamera or workspace
        end
        local character = LocalPlayer.Character
        local rigRoot = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
        if character and (not rigRoot or not rigRoot:IsA("BasePart") or not character:FindFirstChildOfClass("Humanoid")) then
            if bodySource ~= character then cleanup() end
            Cosmetic.status = "等待角色骨架加载"
            return
        end
        local originalState
        local bodyChanged = character ~= bodySource or not bodyModel or not bodyModel.Parent
        if character and not bodyChanged then
            for name, part in pairs(bodyParts) do
                if character:FindFirstChild(name) ~= part then bodyChanged = true; break end
            end
            if not bodyChanged then
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and bodyNames[part.Name] and bodyParts[part.Name] ~= part then bodyChanged = true; break end
                end
            end
        end
        if character and bodyChanged then originalState = protectedState(character); buildBody(character)
        elseif not character and bodySource then
            clearGroup("body")
            if bodyModel then bodyModel:Destroy() end
            bodyModel, bodySource = nil, nil
        end
        local visual = character and registry[character]
        if visual and not visual.Parent then visual = nil end
        local currentTool = character and character:FindFirstChildOfClass("Tool")
        local signature = weaponId(visual) .. "|" .. tostring(currentTool and currentTool:GetAttribute("Mods") or "")
        local retryAgent = Cosmetic.profile == "Agent" and weaponId(visual) == "G36" and not gunModel and os.clock() >= nextGunRetry
        if visual ~= gunSource or signature ~= lastGunSignature or (gunModel and not gunModel.Parent) or retryAgent then
            originalState = originalState or protectedState(character)
            lastGunSignature = signature
            local ok, err = pcall(buildGun, visual)
            if not ok then
                clearGroup("gun")
                if gunModel then gunModel:Destroy() end
                gunModel = nil
                nextGunRetry = os.clock() + 2
                Cosmetic.assetStatus.gunModel = "单项失败，已保留原枪：" .. tostring(err)
            end
        end
        local trackerOK, trackerError = pcall(updateAgentTracker)
        if not trackerOK then
            destroyTracker()
            Cosmetic.assetStatus.tracker = "进度显示暂停：" .. tostring(trackerError)
        end
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool ~= shotTool then
            disconnectShot()
            shotTool = tool
            if tool then shotConnection = tool:GetAttributeChangedSignal("ShotFX"):Connect(function()
                local ok, err = pcall(localShot)
                if not ok then Cosmetic.lastError = tostring(err) end
            end) end
        end
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Accessory") then
                    for _, part in ipairs(item:GetDescendants()) do if part:IsA("BasePart") then hide(part, "body") end end
                end
            end
        end
        if originalState and LocalPlayer.Character == character then
            Cosmetic.sourceUnchanged = protectedState(character) == originalState
            assert(Cosmetic.sourceUnchanged, "原角色或武器状态发生变化，已停止美化")
        end
        Cosmetic.status = character and (profiles[Cosmetic.profile].label .. (Cosmetic.profile == "Skeleton" and (" / " .. Cosmetic.variant) or Cosmetic.profile == "Agent" and (" / " .. Cosmetic.agentColor) or "") .. " 本地显示已应用") or "等待角色生成"
    end
    Cosmetic.assetStatusReport = function() return Cosmetic.assetStatus end
    function Cosmetic.getDiagnostics()
        return {version = Cosmetic.version, profile = Cosmetic.profile, variant = Cosmetic.variant, enabled = Cosmetic.enabled, status = Cosmetic.status,
            sourceUnchanged = Cosmetic.sourceUnchanged, applications = Cosmetic.applications, agentColor = Cosmetic.agentColor, secretBlack = Cosmetic.secretBlack, assets = Cosmetic.assetStatus,
            shots = Cosmetic.shots, error = Cosmetic.lastError}
    end
    function Cosmetic.setEnabled(value)
        if Cosmetic.stopped then return end
        if value == true then
            local previous = CityEnv.CityActiveCosmeticOwner
            if previous and previous ~= Cosmetic and type(previous.setEnabled) == "function" then pcall(previous.setEnabled, false) end
            CityEnv.CityActiveCosmeticOwner = Cosmetic
        elseif CityEnv.CityActiveCosmeticOwner == Cosmetic then CityEnv.CityActiveCosmeticOwner = nil end
        Cosmetic.enabled = value == true
        note("toggle", "cosmetic=" .. tostring(Cosmetic.enabled) .. ":" .. Cosmetic.profile)
        if not Cosmetic.enabled then cleanup(); Cosmetic.status = "已关闭"; return end
        local ok, err = pcall(function()
            local function load(name)
                local module = weapons and weapons:FindFirstChild(name)
                assert(module, "显示模块缺失：" .. name)
                local success, result = pcall(require, module)
                assert(success, tostring(result))
                return result
            end
            catalog, registry, effects, poignee = load("ModCatalog"), load("VisualRegistry"), load("Effects"), load("Poignee")
            local profile = profiles[Cosmetic.profile]
            local styleOK, style = pcall(effects.TracerStyle, Cosmetic.profile)
            moonStyle = styleOK and style or nil
            moonSound = catalog.ShotSounds and catalog.ShotSounds[Cosmetic.profile]
            if Cosmetic.profile == "Agent" then resolveAgentAssets()
            else assert(moonStyle and moonSound, "商城套装效果未就绪") end
            if profile.skin then assert(catalog.Skins[profile.skin], "商城枪械涂装未就绪") end
            look.color, look.material, look.noHead = profile.color, Enum.Material.Neon, true
            for _,display in ipairs(Collection:GetTagged("VitrineSunMoon")) do
                local model = display:FindFirstChild(Cosmetic.profile)
                local torso = model and (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso"))
                if torso and torso:IsA("BasePart") then
                    local head = model:FindFirstChild("Head")
                    look.color, look.material = torso.Color, torso.Material
                    look.noHead = not head or head.Transparency >= 1
                    break
                end
            end
            if Cosmetic.profile ~= "Skeleton" and Cosmetic.profile ~= "Agent" then
                assert(Replicated:FindFirstChild("CostumeFX") and Replicated.CostumeFX:FindFirstChild(Cosmetic.profile), "角色特效资源未就绪")
            end
            Cosmetic.lastError = nil
            Cosmetic.refresh()
        end)
        if not ok then handleError(err) end
    end
    function Cosmetic.stop()
        if Cosmetic.stopped then return end
        if CityEnv.CityActiveCosmeticOwner == Cosmetic then CityEnv.CityActiveCosmeticOwner = nil end
        Cosmetic.enabled, Cosmetic.stopped = false, true
        cleanup()
        RunService:UnbindFromRenderStep("UrbanCosmeticsLocal")
    end
    function Cosmetic.select(profile, variant)
        if not profiles[profile] then return end
        local enabled = Cosmetic.enabled
        cleanup()
        Cosmetic.profile, Cosmetic.variant = profile, variant or Cosmetic.variant
        Cosmetic.assetStatus = {}
        note("pack", profile .. ":" .. (profile == "Agent" and Cosmetic.agentColor or Cosmetic.variant))
        if UI.agentColor then UI.agentColor:SetVisibility(profile == "Agent") end
        if UI.agentTheme then UI.agentTheme:SetVisibility(profile == "Agent") end
        if UI.agentTracker then UI.agentTracker:SetVisibility(profile == "Agent") end
        if UI.skeletonColor then
            if profile ~= "Skeleton" then UI.skeletonColor:SetOpen(false) end
            UI.skeletonColor:SetVisibility(profile == "Skeleton")
        end
        Cosmetic.setEnabled(enabled)
    end
    local moonSection = cosmeticPage:Section({Name = "商城套装 / 本地显示", Side = 1})
    moonSection:Dropdown({Name = "套装", Flag = "cityPackV3", Items = {"月亮 MOON", "太阳 SUN", "骷髅 SKELETON", "SECRET AGENT PACK"}, Default = "月亮 MOON", Multi = false,
        Callback = function(v) Cosmetic.select(v == "SECRET AGENT PACK" and "Agent" or v == "太阳 SUN" and "Sun" or v == "骷髅 SKELETON" and "Skeleton" or "Moon") end})
    UI.skeletonColor = moonSection:Dropdown({Name = "骷髅颜色", Flag = "citySkeletonColor", Items = {"Bone", "Moss", "Red", "Black", "Pearl", "Ember", "Gold"}, Default = "Bone", Multi = false,
        Callback = function(v) Cosmetic.select(Cosmetic.profile, v) end})
    UI.skeletonColor:SetVisibility(Cosmetic.profile == "Skeleton")
    UI.agentColor = moonSection:Dropdown({Name = "特工配色", Flag = "cityAgentColorV5", Items = {"Black", "White", "Red", "Brown", "Pinstripe"}, Default = "Black", Multi = false,
        Callback = function(v) Cosmetic.agentColor = v; if Cosmetic.profile == "Agent" then Cosmetic.select("Agent") end end})
    UI.agentColor:SetVisibility(Cosmetic.profile == "Agent")
    UI.agentTheme = moonSection:Toggle({Name = "特工暗色特效", Flag = "cityAgentSecretV6", Default = false,
        Callback = function(v) Cosmetic.secretBlack = v; if Cosmetic.enabled and Cosmetic.profile == "Agent" then Cosmetic.select("Agent") end end})
    UI.agentTracker = moonSection:Toggle({Name = "特工击杀进度（只读）", Flag = "cityAgentTrackerV6", Default = true,
        Callback = function(v) Cosmetic.trackerEnabled = v; if not v then destroyTracker() end end})
    UI.agentTheme:SetVisibility(Cosmetic.profile == "Agent")
    UI.agentTracker:SetVisibility(Cosmetic.profile == "Agent")
    UI.moonToggle = moonSection:Toggle({Name = "开启本地美化", Flag = "cityPackEnabledV3", Default = false, Callback = Cosmetic.setEnabled})
    moonSection:Toggle({Name = "自身击杀本地特效", Flag = "cityLocalKillFX", Default = true, Callback = function(v) Cosmetic.killEffects = v end})
    moonSection:Label({Name = "太阳：SolarWind / 火焰 / 曳光 / 枪声"})
    moonSection:Label({Name = "骷髅：七色外观 / 曳光 / 枪声 / 播报"})
    moonSection:Label({Name = "特工：五配色 / G36 整枪 / 原生曳光 / 档案屏幕"})
    local audioSection = cosmeticPage:Section({Name = "特效与声音", Side = 2})
    audioSection:Toggle({Name = "本地曳光与枪口特效", Flag = "cityLocalShotFXV6", Default = true, Callback = function(v) Cosmetic.shotEffects = v end})
    audioSection:Toggle({Name = "套装声音", Flag = "cityLocalSoundsV6", Default = true, Callback = function(v) Cosmetic.shotSounds = v end})
    audioSection:Toggle({Name = "击杀后展示屏幕（遮挡视野）", Flag = "cityLocalScreenV6", Default = false, Callback = function(v) Cosmetic.screenOnKill = v end})
    local moonInfo = cosmeticPage:Section({Name = "套装预览", Side = 2})
    UI.moonStatus = moonInfo:Label({Name = "状态：已关闭"})
    UI.assetLabel = moonInfo:Label({Name = "资源：选择套装后检查"})
    local function preview(fn)
        local ok,err = pcall(fn)
        if not ok then closePreview();Cosmetic.lastError=tostring(err);Library:Notification(tostring(err),4,Library.Theme.Accent) end
    end
    moonInfo:Button({Name = "预览击杀特效", Callback = function() preview(Cosmetic.previewKill) end})
    moonInfo:Button({Name = "预览击杀屏幕", Callback = function() preview(Cosmetic.previewScreen) end})
    moonInfo:Button({Name = "预览击杀播报", Callback = function() preview(Cosmetic.previewFeed) end})
    moonInfo:Button({Name = "关闭屏幕预览", Callback = closePreview})
    moonInfo:Label({Name = "重生 / 换枪自动应用；关闭恢复外观"})
    moonInfo:Label({Name = "击杀屏幕供本机预览；不改变商城库存"})
    local elapsed = 0
    table.insert(extraConnections, RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        if elapsed < 0.25 then return end
        elapsed = 0
        if Cosmetic.enabled then
            local ok, err = pcall(Cosmetic.refresh)
            if not ok then handleError(err) end
        end
        if UI.moonToggle and UI.moonToggle.Value ~= Cosmetic.enabled then UI.moonToggle:Set(Cosmetic.enabled) end
        UI.moonStatus:SetText("状态：" .. Cosmetic.status)
        if UI.assetLabel then
            local items = {}
            for key, value in pairs(Cosmetic.assetStatus) do items[#items + 1] = key .. "=" .. tostring(value) end
            table.sort(items)
            UI.assetLabel:SetText("资源：" .. (#items > 0 and table.concat(items, " / ") or "按需加载"))
        end
    end))
    local moveParts, moveFrames = {}, {}
    RunService:BindToRenderStep("UrbanCosmeticsLocal", Enum.RenderPriority.Last.Value - 1, function(dt)
        if not Cosmetic.enabled or Cosmetic.stopped then return end
        local ok, err = pcall(function()
            local camera = workspace.CurrentCamera
            if folder and camera and folder.Parent ~= camera then folder.Parent = camera end
            local head = bodySource and bodySource:FindFirstChild("Head")
            local near = camera and head and (camera.CFrame.Position - head.Position).Magnitude < 1.6
            local bodyHidden = near or (clientState and (clientState.Scoped or clientState.Spectating))
            local gunHidden = clientState and clientState.Scoped
            table.clear(moveParts); table.clear(moveFrames)
            for _, link in ipairs(links) do
                if link.source and link.source.Parent and link.copy.Parent then
                    local cf = link.source.CFrame * link.offset
                    if link.spin and link.spin ~= 0 then
                        link.phase = (link.phase or 0) + link.spin * math.min(dt, 0.05)
                        cf = cf * CFrame.Angles(0, link.phase, 0)
                    end
                    moveParts[#moveParts + 1], moveFrames[#moveFrames + 1] = link.copy, cf
                    local alpha = (link.group == "body" and bodyHidden or link.group == "gun" and gunHidden) and 1 or 0
                    if link.copy.LocalTransparencyModifier ~= alpha then link.copy.LocalTransparencyModifier = alpha end
                    if not link.effect then hide(link.source, link.group) end
                end
            end
            if #moveParts > 0 then workspace:BulkMoveTo(moveParts, moveFrames, Enum.BulkMoveMode.FireCFrameChanged) end
            for part, state in pairs(hidden) do if part.Parent then hide(part, state.group) end end
            for _, node in ipairs(effectNodes) do
                if node.object.Parent then node.object.Enabled = node.enabled and not (node.group == "body" and bodyHidden or node.group == "gun" and gunHidden) end
            end
        end)
        if not ok then handleError(err) end
    end)
end
-- Optional derivative: native local Highlight only; red visible, green occluded.
do
    local Fill = {enabled = false, stopped = false, maxDistance = 1500, maxTargets = 16,
        transparency = 0.55, outline = false, teamCheck = false, lastError = nil}
    UI.fill = Fill
    local entries, active = {}, {}
    local ownedFolder, cursor, elapsed, nextRefresh = nil, 1, 0, 0
    local red, green = Color3.fromRGB(255, 55, 65), Color3.fromRGB(45, 225, 120)
    local params = RaycastParams.new()
    params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
    local function clear()
        for player, entry in pairs(entries) do entry.highlight:Destroy(); entries[player] = nil end
        table.clear(active)
        if ownedFolder then ownedFolder:Destroy(); ownedFolder = nil end
        cursor = 1
    end
    local function folder(camera)
        if not ownedFolder or not ownedFolder.Parent then
            ownedFolder = Instance.new("Folder")
            ownedFolder.Name, ownedFolder.Parent = "UrbanCharacterFill", camera
        elseif ownedFolder.Parent ~= camera then ownedFolder.Parent = camera end
        return ownedFolder
    end
    local function refresh(camera)
        local candidates = {}
        local origin = camera.CFrame.Position
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local character = player.Character
                local root = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local teammate = Fill.teamCheck and not LocalPlayer.Neutral and not player.Neutral
                    and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team
                if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 and not teammate then
                    local distance = (root.Position - origin).Magnitude
                    local point = camera:WorldToViewportPoint(root.Position)
                    local view = camera.ViewportSize
                    if distance <= Fill.maxDistance and point.Z > 0 and point.X > -128 and point.X < view.X + 128
                        and point.Y > -128 and point.Y < view.Y + 128 then
                        candidates[#candidates + 1] = {player = player, character = character, root = root, distance = distance}
                    end
                end
            end
        end
        table.sort(candidates, function(a, b) return a.distance < b.distance end)
        local selected = {}
        table.clear(active)
        for index = 1, math.min(Fill.maxTargets, #candidates) do
            local candidate = candidates[index]
            local entry = entries[candidate.player]
            if entry and (entry.character ~= candidate.character or not entry.highlight.Parent) then
                entry.highlight:Destroy(); entries[candidate.player] = nil; entry = nil
            end
            if not entry then
                local highlight = Instance.new("Highlight")
                highlight.Name, highlight.Adornee = "LocalFill", candidate.character
                highlight.DepthMode, highlight.Enabled = Enum.HighlightDepthMode.AlwaysOnTop, false
                highlight.FillTransparency, highlight.OutlineTransparency = Fill.transparency, Fill.outline and 0.2 or 1
                highlight.Parent = folder(camera)
                entry = {highlight = highlight, character = candidate.character, root = candidate.root, visible = nil}
                entries[candidate.player] = entry
            end
            entry.root = candidate.root
            selected[candidate.player] = true
            active[#active + 1] = entry
        end
        for player, entry in pairs(entries) do
            if not selected[player] then entry.highlight:Destroy(); entries[player] = nil end
        end
        if cursor > #active then cursor = 1 end
    end
    local function rayVisible(camera, point, character)
        local direction = point - camera.CFrame.Position
        if direction.Magnitude < 0.01 then return true end
        local hit = workspace:Raycast(camera.CFrame.Position, direction, params)
        return not hit or hit.Instance:IsDescendantOf(character)
    end
    local section = cosmeticPage:Section({Name = "人物填充 / 衍生版", Side = 1})
    UI.fillToggle = section:Toggle({Name = "人物填充", Default = false, Callback = function(value)
        Fill.enabled = value == true
        if Fill.enabled then Fill.lastError = nil end
        nextRefresh = 0
        if not Fill.enabled then clear() end
    end})
    section:Label({Name = "无遮挡：红色  /  被掩体遮挡：绿色"})
    section:Dropdown({Name = "填充强度", Items = {"轻度", "标准", "明显"}, Default = "标准", Multi = false,
        Callback = function(value) Fill.transparency = ({["轻度"] = 0.75, ["标准"] = 0.55, ["明显"] = 0.3})[value] or 0.55 end})
    section:Dropdown({Name = "显示距离", Items = {"800", "1500", "2500"}, Default = "1500", Multi = false,
        Callback = function(value) Fill.maxDistance = tonumber(value) or 1500; nextRefresh = 0 end})
    section:Dropdown({Name = "人数上限（优先近处）", Items = {"8", "16", "24"}, Default = "16", Multi = false,
        Callback = function(value) Fill.maxTargets = tonumber(value) or 16; nextRefresh = 0 end})
    section:Toggle({Name = "忽略队友", Default = false, Callback = function(value) Fill.teamCheck = value; nextRefresh = 0 end})
    section:Toggle({Name = "显示轮廓", Default = false, Callback = function(value) Fill.outline = value end})
    local status = section:Label({Name = "填充：已关闭"})
    local function update(dt)
        if Fill.stopped then return end
        elapsed += dt
        if not Fill.enabled then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        if elapsed < 0.06 then return end
        elapsed = 0
        folder(camera)
        if os.clock() >= nextRefresh then refresh(camera); nextRefresh = os.clock() + 0.35 end
        local exclude = {camera}
        if LocalPlayer.Character then exclude[#exclude + 1] = LocalPlayer.Character end
        for _, name in ipairs({"FX", "ClientHitboxes"}) do
            local object = workspace:FindFirstChild(name)
            if object then exclude[#exclude + 1] = object end
        end
        params.FilterDescendantsInstances = exclude
        -- At most three targets, and six rays, per scheduled update.
        for _ = 1, math.min(3, #active) do
            if cursor > #active then cursor = 1 end
            local entry = active[cursor]
            cursor += 1
            if entry and entry.root.Parent and entry.character.Parent and entry.highlight.Parent then
                local head = entry.character:FindFirstChild("Head")
                local visible = rayVisible(camera, entry.root.Position, entry.character)
                if not visible and head and head:IsA("BasePart") then visible = rayVisible(camera, head.Position, entry.character) end
                local color = visible and red or green
                entry.visible = visible
                local highlight = entry.highlight
                highlight.FillColor, highlight.OutlineColor = color, color
                highlight.FillTransparency, highlight.OutlineTransparency = Fill.transparency, Fill.outline and 0.2 or 1
                highlight.Enabled = true
            end
        end
        local visible, occluded = 0, 0
        for _, entry in ipairs(active) do
            if entry.visible == true then visible += 1 elseif entry.visible == false then occluded += 1 end
        end
        status:SetText(string.format("填充：红 %d / 绿 %d / 等待判断 %d", visible, occluded, #active - visible - occluded))
    end
    extraConnections[#extraConnections + 1] = RunService.Heartbeat:Connect(function(dt)
        local ok, err = pcall(update, dt)
        if not ok then
            Fill.lastError = tostring(err)
            UI.fillToggle:Set(false)
            status:SetText("填充已停止：" .. Fill.lastError)
        elseif not Fill.enabled and not Fill.lastError then status:SetText("填充：已关闭") end
    end)
    function Fill.stop()
        if Fill.stopped then return end
        Fill.stopped, Fill.enabled = true, false
        clear()
    end
end


local tools = cosmeticPage:Section({Name = "管理与本地诊断"})
tools:Button({Name = "保存本地美化诊断", Callback = function()
    assert(type(writefile) == "function", "当前执行器不支持 writefile")
    local filename = "urban-cosmetic-" .. tostring(os.time()) .. ".json"
    local report = {schema = "urban-cosmetics/1", timestamp = os.time(), placeId = game.PlaceId,
        cosmetic = UI.cosmetics and UI.cosmetics.getDiagnostics(), events = UI.events}
    writefile(filename, game:GetService("HttpService"):JSONEncode(report))
    Library:Notification("已保存执行器工作目录：" .. filename)
end})
tools:Label({Name = "重生、换枪、相机切换自动跟随；关闭后恢复原显示。Agent 缺项见资源状态。"})
local stopped = false
function UI.stop()
    if stopped then return end
    stopped, UI.stopped = true, true
    if UI.fill then UI.fill.stop() end
    if UI.cosmetics then pcall(UI.cosmetics.stop) end
    for _, connection in ipairs(extraConnections) do connection:Disconnect() end
    table.clear(extraConnections)
    gui:Destroy()
    if CityEnv.CityUrbanCosmetics == UI then CityEnv.CityUrbanCosmetics = nil end
end
tools:Button({Name = "卸载单美化脚本", Callback = function() task.defer(UI.stop) end})
local minimize = Instance.new("TextButton")
minimize.Text, minimize.Font, minimize.TextSize = "收起", Enum.Font.Gotham, 13
minimize.Size, minimize.Position = UDim2.fromOffset(46, 30), UDim2.new(1, -88, 0, 10)
minimize.BackgroundColor3, minimize.TextColor3, minimize.BorderSizePixel, minimize.Parent = Color3.fromRGB(41, 56, 70), Color3.new(1, 1, 1), 0, panel
local close = minimize:Clone()
close.Text, close.Size, close.Position, close.Parent = "×", UDim2.fromOffset(28, 30), UDim2.new(1, -34, 0, 10), panel
local toggle = minimize:Clone()
toggle.Text, toggle.Size, toggle.Position, toggle.Visible, toggle.Parent = "URBAN", UDim2.fromOffset(72, 40), UDim2.new(0, 12, 0.5, 0), false, gui
listen(minimize.Activated, function() panel.Visible, toggle.Visible = false, true end)
listen(toggle.Activated, function() panel.Visible, toggle.Visible = true, false end)
listen(close.Activated, UI.stop)
local cameraConnection
local function fit()
    local camera = workspace.CurrentCamera
    local view = camera and camera.ViewportSize or Vector2.new(390, 700)
    panel.Size = UDim2.fromOffset(math.min(500, math.max(220, view.X - 24)), math.min(680, math.max(220, view.Y - 28)))
end
local function watchCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then cameraConnection = listen(camera:GetPropertyChangedSignal("ViewportSize"), fit) end
    fit()
end
listen(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
CityEnv.CityUrbanCosmetics = UI
watchCamera()
Library:Notification("选择套装，再打开“开启本地美化”。")
