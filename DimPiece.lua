if game:GetService("CoreGui"):FindFirstChild("HubUI") then
    game:GetService("CoreGui").HubUI:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer

local MOBS = {
    {name = "Bandit", label = "Bandit (Lv1+)"},
    {name = "WinterMercenary", label = "WinterMercenary (Lv250+)"},
    {name = "Swordswoman", label = "Swordswoman (Lv750+)"},
    {name = "SoulReaper", label = "SoulReaper (Lv1750+)"},
    {name = "FallenEspada", label = "FallenEspada (Lv2400+)"}
}

local BOSSES = {
    {name = "BanditCaptain", label = "BanditCaptain"},
    {name = "SnowYeti", label = "SnowYeti"},
    {name = "Rayleigh", label = "Rayleigh"},
    {name = "SnakeEmpress", label = "SnakeEmpress"},
    {name = "Ulquioree", label = "Ulquioree"},
    {name = "Mihawk", label = "Mihawk"},
    {name = "Saber", label = "Saber"},
    {name = "FallenEspadaNPC", label = "FallenEspadaNPC"},
    {name = "Ichigo", label = "Ichigo"}
}

local cfg = {
    farmMob = false,
    farmBoss = false,
    autoEquip = true,
    noclip = true,
    mob = MOBS[1],
    boss = BOSSES[1],
    weapon = "None",
    travel = "Tween",
    method = "Behind",
    dist = 4,
    speed = 75
}

local lockedTarget = nil

local C_BG = Color3.fromRGB(20, 20, 24)
local C_PANEL = Color3.fromRGB(28, 28, 34)
local C_ROW = Color3.fromRGB(36, 36, 44)
local C_GREEN = Color3.fromRGB(25, 215, 115)
local C_RED = Color3.fromRGB(220, 60, 60)

local gui = Instance.new("ScreenGui", game:GetService("CoreGui"))
gui.Name = "HubUI"
gui.ResetOnSpawn = false

local pill = Instance.new("TextButton", gui)
pill.Size = UDim2.new(0, 46, 0, 46)
pill.Position = UDim2.new(0.12, 0, 0.15, 0)
pill.BackgroundColor3 = C_BG
pill.Text = "C"
pill.TextColor3 = C_GREEN
pill.Font = Enum.Font.GothamBlack
pill.TextSize = 22
pill.Active = true
pill.Draggable = true
Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

local pillStroke = Instance.new("UIStroke", pill)
pillStroke.Color = C_GREEN
pillStroke.Thickness = 2

local main = Instance.new("Frame", gui)
main.Size = UDim2.new(0, 430, 0, 280)
main.Position = UDim2.new(0.5, -215, 0.5, -140)
main.BackgroundColor3 = C_BG
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

pill.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
    pillStroke.Color = main.Visible and C_GREEN or C_RED
    pill.TextColor3 = main.Visible and C_GREEN or Color3.fromRGB(160, 160, 170)
end)
local side = Instance.new("Frame", main)
side.Size = UDim2.new(0, 115, 1, -16)
side.Position = UDim2.new(0, 8, 0, 8)
side.BackgroundColor3 = C_PANEL
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 8)

local header = Instance.new("TextLabel", side)
header.Size = UDim2.new(1, 0, 0, 32)
header.BackgroundTransparency = 1
header.Text = "CERO HUB"
header.TextColor3 = C_GREEN
header.Font = Enum.Font.GothamBold
header.TextSize = 13

local statusLbl = Instance.new("TextLabel", side)
statusLbl.Size = UDim2.new(1, -10, 0, 62)
statusLbl.Position = UDim2.new(0, 5, 1, -68)
statusLbl.BackgroundColor3 = C_BG
statusLbl.Text = "Status:\nIdle"
statusLbl.TextColor3 = Color3.fromRGB(180, 180, 190)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextWrapped = true
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 6)

local content = Instance.new("Frame", main)
content.Size = UDim2.new(1, -138, 1, -16)
content.Position = UDim2.new(0, 130, 0, 8)
content.BackgroundColor3 = C_PANEL
Instance.new("UICorner", content).CornerRadius = UDim.new(0, 8)

local pages, tabBtns = {}, {}

local function createTab(name, order)
    local page = Instance.new("ScrollingFrame", content)
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.new(0, 6, 0, 6)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new(0, 0, 0, 390)
    page.Visible = (order == 1)
    pages[name] = page

    local btn = Instance.new("TextButton", side)
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.Position = UDim2.new(0, 6, 0, 36 + (order - 1) * 38)
    btn.BackgroundColor3 = (order == 1) and C_ROW or C_PANEL
    btn.Text = name
    btn.TextColor3 = (order == 1) and C_GREEN or Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    tabBtns[name] = btn

    btn.MouseButton1Click:Connect(function()
        for k, p in pairs(pages) do p.Visible = (k == name) end
        for k, b in pairs(tabBtns) do
            b.BackgroundColor3 = (k == name) and C_ROW or C_PANEL
            b.TextColor3 = (k == name) and C_GREEN or Color3.fromRGB(200, 200, 200)
        end
    end)
    return page
end

local function addToggle(parent, y, label, default, callback)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, -6, 0, 36)
    row.Position = UDim2.new(0, 3, 0, y)
    row.BackgroundColor3 = C_ROW
    row.Text = ""
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local txt = Instance.new("TextLabel", row)
    txt.Size = UDim2.new(1, -40, 1, 0)
    txt.Position = UDim2.new(0, 12, 0, 0)
    txt.BackgroundTransparency = 1
    txt.Text = label
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.TextColor3 = Color3.new(1, 1, 1)
    txt.Font = Enum.Font.Gotham
    txt.TextSize = 12

    local dot = Instance.new("Frame", row)
    dot.Size = UDim2.new(0, 12, 0, 12)
    dot.Position = UDim2.new(1, -24, 0.5, -6)
    dot.BackgroundColor3 = default and C_GREEN or C_RED
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    local state = default
    row.MouseButton1Click:Connect(function()
        state = not state
        dot.BackgroundColor3 = state and C_GREEN or C_RED
        callback(state)
    end)
end

local function addDropdown(parent, y, titleText, getItems, defaultText, onSelect, hasRefresh)
    local btnWidth = hasRefresh and UDim2.new(1, -46, 0, 36) or UDim2.new(1, -6, 0, 36)
    local btn = Instance.new("TextButton", parent)
    btn.Size = btnWidth
    btn.Position = UDim2.new(0, 3, 0, y)
    btn.BackgroundColor3 = C_ROW
    btn.Text = "  " .. titleText .. ": " .. defaultText .. "  ▼"
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local list = Instance.new("ScrollingFrame", parent)
    list.Size = UDim2.new(1, -6, 0, 135)
    list.Position = UDim2.new(0, 3, 0, y + 38)
    list.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    list.Visible = false
    list.ZIndex = 10
    list.ScrollBarThickness = 3
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

    local function populate()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        local items = getItems()
        list.CanvasSize = UDim2.new(0, 0, 0, #items * 26)
        for i, item in ipairs(items) do
            local opt = Instance.new("TextButton", list)
            opt.Size = UDim2.new(1, 0, 0, 26)
            opt.Position = UDim2.new(0, 0, 0, (i - 1) * 26)
            opt.BackgroundTransparency = 1
            opt.Text = "  " .. item.label
            opt.TextXAlignment = Enum.TextXAlignment.Left
            opt.TextColor3 = Color3.fromRGB(230, 230, 230)
            opt.Font = Enum.Font.Gotham
            opt.TextSize = 11
            opt.ZIndex = 11
            opt.MouseButton1Click:Connect(function()
                btn.Text = "  " .. titleText .. ": " .. item.label .. "  ▼"
                list.Visible = false
                onSelect(item)
            end)
        end
    end

    if hasRefresh then
        local refBtn = Instance.new("TextButton", parent)
        refBtn.Size = UDim2.new(0, 36, 0, 36)
        refBtn.Position = UDim2.new(1, -39, 0, y)
        refBtn.BackgroundColor3 = C_ROW
        refBtn.Text = "↻"
        refBtn.TextColor3 = C_GREEN
        refBtn.Font = Enum.Font.GothamBold
        refBtn.TextSize = 16
        Instance.new("UICorner", refBtn).CornerRadius = UDim.new(0, 6)

        refBtn.MouseButton1Click:Connect(function()
            local items = getItems()
            if #items > 0 then
                btn.Text = "  " .. titleText .. ": " .. items[1].label .. "  ▼"
                onSelect(items[1])
            end
            if list.Visible then populate() end
        end)
    end

    btn.MouseButton1Click:Connect(function()
        list.Visible = not list.Visible
        if list.Visible then populate() end
    end)
end

local function addSlider(parent, y, labelText, minV, maxV, defaultV, onChange)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -6, 0, 50)
    row.Position = UDim2.new(0, 3, 0, y)
    row.BackgroundColor3 = C_ROW
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.7, 0, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12

    local val = Instance.new("TextLabel", row)
    val.Size = UDim2.new(0, 42, 0, 20)
    val.Position = UDim2.new(1, -52, 0, 4)
    val.BackgroundColor3 = C_BG
    val.Text = tostring(defaultV)
    val.TextColor3 = C_GREEN
    val.Font = Enum.Font.GothamBold
    val.TextSize = 11
    Instance.new("UICorner", val).CornerRadius = UDim.new(0, 4)

    local bg = Instance.new("TextButton", row)
    bg.Size = UDim2.new(1, -24, 0, 8)
    bg.Position = UDim2.new(0, 12, 0, 32)
    bg.BackgroundColor3 = C_BG
    bg.Text = ""
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bg)
    fill.Size = UDim2.new((defaultV - minV) / (maxV - minV), 0, 1, 0)
    fill.BackgroundColor3 = C_GREEN
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function update(input)
        local pct = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        local v = math.floor((minV + pct * (maxV - minV)) * 10) / 10
        val.Text = tostring(v)
        onChange(v)
    end
    bg.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; update(i)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            update(i)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end
local farmTab = createTab("AutoFarm", 1)
local setTab = createTab("Settings", 2)

addToggle(farmTab, 4, "Farm Boss (Priority 1)", false, function(v)
    cfg.farmBoss = v
    lockedTarget = nil
end)

addDropdown(farmTab, 46, "Select Boss", function() return BOSSES end, cfg.boss.label, function(item)
    cfg.boss = item
    lockedTarget = nil
end, false)

addToggle(farmTab, 92, "Farm Mobs (Priority 2)", false, function(v)
    cfg.farmMob = v
    lockedTarget = nil
end)

addDropdown(farmTab, 134, "Select Mob", function() return MOBS end, cfg.mob.label, function(item)
    cfg.mob = item
    lockedTarget = nil
end, false)

addToggle(setTab, 4, "Auto Equip Weapon", true, function(v)
    cfg.autoEquip = v
end)

addDropdown(setTab, 46, "Weapon", function()
    local tools, seen = {}, {}
    for _, container in ipairs({LP.Backpack, LP.Character}) do
        if container then
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and not seen[t.Name] then
                    seen[t.Name] = true
                    table.insert(tools, {name = t.Name, label = t.Name})
                end
            end
        end
    end
    if #tools == 0 then table.insert(tools, {name = "None", label = "No Tools Found"}) end
    return tools
end, "Click or Refresh", function(item)
    cfg.weapon = item.name
end, true)

addDropdown(setTab, 88, "Travel Method", function()
    return {
        {name = "Tween", label = "Tween (Air Flight)"},
        {name = "WalkTo", label = "WalkTo (Ground)"}
    }
end, "Tween (Air Flight)", function(item)
    cfg.travel = item.name
end, false)

addDropdown(setTab, 130, "Hit Position", function()
    return {
        {name = "Behind", label = "Behind"},
        {name = "Above", label = "Above"},
        {name = "Below", label = "Below"}
    }
end, "Behind", function(item)
    cfg.method = item.name
end, false)

addSlider(setTab, 172, "Distance Offset", 1, 15, cfg.dist, function(v)
    cfg.dist = v
end)

addSlider(setTab, 228, "Tween Speed", 25, 200, cfg.speed, function(v)
    cfg.speed = v
end)

addToggle(setTab, 284, "Noclip (Tween Mode)", true, function(v)
    cfg.noclip = v
end)
local function getOffsetCFrame()
    local d = cfg.dist
    if cfg.method == "Above" then
        return CFrame.new(0, d, 0) * CFrame.Angles(math.rad(-90), 0, 0)
    elseif cfg.method == "Below" then
        return CFrame.new(0, -d, 0) * CFrame.Angles(math.rad(90), 0, 0)
    else
        return CFrame.new(0, 0, d)
    end
end

local function isAlive(model)
    if not model or model.Parent ~= workspace then return false end
    local npcFolder = workspace:FindFirstChild("NPC")
    if npcFolder and model:IsDescendantOf(npcFolder) then return false end

    local hum = model:FindFirstChildOfClass("Humanoid")
    local tHrp = model:FindFirstChild("HumanoidRootPart")
    return hum ~= nil and hum.Health > 0 and tHrp ~= nil
end

local function findClosest(targetName)
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end

    local closest, shortest = nil, math.huge
    for _, obj in ipairs(workspace:GetChildren()) do
        if obj.Name == targetName and obj:IsA("Model") and isAlive(obj) then
            local dist = (hrp.Position - obj.HumanoidRootPart.Position).Magnitude
            if dist < shortest then
                shortest = dist
                closest = obj
            end
        end
    end
    return closest
end

local function equipSelectedWeapon(char, hum)
    if not cfg.autoEquip then return end
    if cfg.weapon ~= "None" then
        local tool = char:FindFirstChild(cfg.weapon) or LP.Backpack:FindFirstChild(cfg.weapon)
        if tool and tool.Parent == LP.Backpack then
            hum:EquipTool(tool)
        end
    else
        if not char:FindFirstChildOfClass("Tool") then
            local firstTool = LP.Backpack:FindFirstChildOfClass("Tool")
            if firstTool then
                cfg.weapon = firstTool.Name
                hum:EquipTool(firstTool)
            end
        end
    end
end

RunService.Stepped:Connect(function()
    if (cfg.farmMob or cfg.farmBoss) and cfg.travel == "Tween" and cfg.noclip and LP.Character then
        for _, part in ipairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

task.spawn(function()
    local lastAttack = 0
    local lastJump = 0

    while gui and gui.Parent do
        local ok, err = pcall(function()
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")

            if not cfg.farmBoss and not cfg.farmMob then
                lockedTarget = nil
                statusLbl.Text = "Status:\nIdle"
                return
            end

            if not hrp or not hum then
                statusLbl.Text = "Status:\nRespawning..."
                return
            end

            equipSelectedWeapon(char, hum)

            if cfg.farmBoss then
                local b = findClosest(cfg.boss.name)
                if b then lockedTarget = b end
            end

            if not isAlive(lockedTarget) then
                lockedTarget = nil
                if cfg.farmBoss then lockedTarget = findClosest(cfg.boss.name) end
                if not lockedTarget and cfg.farmMob then lockedTarget = findClosest(cfg.mob.name) end
            end

            if lockedTarget and isAlive(lockedTarget) then
                local tHrp = lockedTarget.HumanoidRootPart
                local goal = tHrp.CFrame * getOffsetCFrame()
                local diff = goal.Position - hrp.Position
                local dist = diff.Magnitude

                statusLbl.Text = "Target:\n" .. lockedTarget.Name .. "\n(" .. math.floor(dist) .. "m)"

                if cfg.travel == "WalkTo" then
                    if dist > 6 then
                        hum:MoveTo(Vector3.new(goal.Position.X, hrp.Position.Y, goal.Position.Z))
                        if hrp.AssemblyLinearVelocity.Magnitude < 2 and tick() - lastJump > 0.7 then
                            lastJump = tick()
                            hum.Jump = true
                        end
                    else
                        hrp.CFrame = goal
                    end
                else
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    if dist > 4 then
                        local step = math.min(dist, cfg.speed * 0.05)
                        hrp.CFrame = CFrame.new(hrp.Position + diff.Unit * step) * goal.Rotation
                    else
                        hrp.CFrame = goal
                    end
                end

                if dist <= 10 and tick() - lastAttack >= 0.12 then
                    lastAttack = tick()
                    local equipped = char:FindFirstChildOfClass("Tool")
                    if equipped then equipped:Activate() end
                end
            else
                statusLbl.Text = "Status:\nWaiting for spawn..."
            end
        end)

        if not ok then
            statusLbl.Text = "Err:\n" .. tostring(err):sub(1, 30)
        end
        task.wait(0.05)
    end
end)
