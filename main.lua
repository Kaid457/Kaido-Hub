-- Sailor Piece Hub | Tora Is Me Style
-- Tabs + Color Toggle + Lite | By ChatGPT

local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local vim = game:GetService("VirtualInputManager")

-- ===== FIX RESPAWN =====
local char, root, hum
local function bindChar(c)
    char = c
    hum = c:WaitForChild("Humanoid",5)
    root = c:WaitForChild("HumanoidRootPart",5)
end
if plr.Character then bindChar(plr.Character) end
plr.CharacterAdded:Connect(bindChar)

-- ===== SETTINGS =====
_G.AutoFarm = false
_G.AntiDie = true
_G.LowHP = 30

-- ===== AUTO FARM =====
local function getMob()
    if not root then return end
    local near,dist=nil,math.huge
    for _,v in pairs(workspace:GetChildren()) do
        if v:FindFirstChild("Humanoid")
        and v:FindFirstChild("HumanoidRootPart")
        and v.Humanoid.Health>0
        and v.Name~=plr.Name then
            local d=(root.Position-v.HumanoidRootPart.Position).Magnitude
            if d<dist then dist=d near=v end
        end
    end
    return near
end

task.spawn(function()
    while task.wait(0.3) do
        if _G.AutoFarm and root then
            local mob=getMob()
            if mob then
                root.CFrame=mob.HumanoidRootPart.CFrame*CFrame.new(0,0,5)
                mouse1click()
                for _,k in pairs({"Z","X","C","V"}) do
                    vim:SendKeyEvent(true,k,false,game)
                    vim:SendKeyEvent(false,k,false,game)
                end
            end
        end
    end
end)

-- ===== ANTI DIE =====
task.spawn(function()
    while task.wait(0.2) do
        if _G.AntiDie and hum and root then
            if (hum.Health/hum.MaxHealth)*100 <= _G.LowHP then
                root.CFrame = root.CFrame * CFrame.new(0,18,-30)
            end
        end
    end
end)

-- ===== FIND ISLAND / NPC =====
local Islands, NPCs = {}, {}

for _,v in pairs(workspace:GetDescendants()) do
    if v:IsA("Model") then
        if v.Name:lower():find("island") then
            local p=v:FindFirstChildWhichIsA("BasePart")
            if p then table.insert(Islands,{Name=v.Name,Part=p}) end
        end
        if v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart")
        and v.Name~=plr.Name then
            table.insert(NPCs,{Name=v.Name,Part=v.HumanoidRootPart})
        end
    end
end

-- ===== UI =====
local gui=Instance.new("ScreenGui",plr.PlayerGui)
gui.Name="ToraHubFinal"
gui.ResetOnSpawn=false

local main=Instance.new("Frame",gui)
main.Size=UDim2.new(0,320,0,400)
main.Position=UDim2.new(0.04,0,0.22,0)
main.BackgroundColor3=Color3.fromRGB(16,16,16)
main.Active=true
main.Draggable=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,14)

local title=Instance.new("TextLabel",main)
title.Size=UDim2.new(1,0,0,40)
title.Text="🐯 Sailor Piece | Tora"
title.TextColor3=Color3.fromRGB(230,230,230)
title.TextScaled=true
title.BackgroundTransparency=1

-- ===== TAB BUTTON =====
local tabMain=Instance.new("TextButton",main)
tabMain.Size=UDim2.new(0.45,0,0,30)
tabMain.Position=UDim2.new(0.03,0,0,45)
tabMain.Text="Main"
tabMain.BackgroundColor3=Color3.fromRGB(45,45,45)
tabMain.TextColor3=Color3.new(1,1,1)
Instance.new("UICorner",tabMain)

local tabTP=Instance.new("TextButton",main)
tabTP.Size=UDim2.new(0.45,0,0,30)
tabTP.Position=UDim2.new(0.52,0,0,45)
tabTP.Text="Teleport"
tabTP.BackgroundColor3=Color3.fromRGB(30,30,30)
tabTP.TextColor3=Color3.new(1,1,1)
Instance.new("UICorner",tabTP)

-- ===== FRAMES =====
local mainTab=Instance.new("Frame",main)
mainTab.Size=UDim2.new(1,0,1,-80)
mainTab.Position=UDim2.new(0,0,0,80)
mainTab.BackgroundTransparency=1

local tpTab=mainTab:Clone()
tpTab.Parent=main
tpTab.Visible=false

-- ===== TOGGLE =====
local function toggle(text,y,flag)
    local b=Instance.new("TextButton",mainTab)
    b.Size=UDim2.new(0.9,0,0,36)
    b.Position=UDim2.new(0.05,0,0,y)
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,10)

    local function refresh()
        b.Text=text.." : "..(_G[flag] and "ON" or "OFF")
        b.BackgroundColor3=_G[flag] and Color3.fromRGB(0,120,0) or Color3.fromRGB(40,40,40)
    end
    refresh()

    b.MouseButton1Click:Connect(function()
        _G[flag]=not _G[flag]
        refresh()
    end)
end

toggle("⚔️ Auto Farm",10,"AutoFarm")
toggle("🛡️ Anti Die",55,"AntiDie")

-- ===== DROPDOWN =====
local function dropdown(parent,name,list,y,cb)
    local open=false
    local b=Instance.new("TextButton",parent)
    b.Size=UDim2.new(0.9,0,0,36)
    b.Position=UDim2.new(0.05,0,0,y)
    b.Text=name.." ▼"
    b.BackgroundColor3=Color3.fromRGB(35,35,35)
    b.TextColor3=Color3.new(1,1,1)
    Instance.new("UICorner",b)

    local box=Instance.new("Frame",parent)
    box.Size=UDim2.new(0.9,0,0,0)
    box.Position=UDim2.new(0.05,0,0,y+36)
    box.BackgroundColor3=Color3.fromRGB(22,22,22)
    box.ClipsDescendants=true
    Instance.new("UICorner",box)

    Instance.new("UIListLayout",box)

    b.MouseButton1Click:Connect(function()
        open=not open
        box.Size=UDim2.new(0.9,0,0,open and math.min(#list*28,140) or 0)
    end)

    for _,it in pairs(list) do
        local x=Instance.new("TextButton",box)
        x.Size=UDim2.new(1,0,0,28)
        x.Text=it.Name
        x.BackgroundColor3=Color3.fromRGB(40,40,40)
        x.TextColor3=Color3.new(1,1,1)
        Instance.new("UICorner",x)
        x.MouseButton1Click:Connect(function()
            cb(it)
        end)
    end
end

dropdown(tpTab,"🏝 TP Island",Islands,10,function(it)
    if root then root.CFrame=it.Part.CFrame*CFrame.new(0,5,0) end
end)

dropdown(tpTab,"🧍 TP NPC",NPCs,160,function(it)
    if root then root.CFrame=it.Part.CFrame*CFrame.new(0,0,3) end
end)

-- ===== TAB SWITCH =====
tabMain.MouseButton1Click:Connect(function()
    mainTab.Visible=true
    tpTab.Visible=false
    tabMain.BackgroundColor3=Color3.fromRGB(45,45,45)
    tabTP.BackgroundColor3=Color3.fromRGB(30,30,30)
end)

tabTP.MouseButton1Click:Connect(function()
    mainTab.Visible=false
    tpTab.Visible=true
    tabMain.BackgroundColor3=Color3.fromRGB(30,30,30)
    tabTP.BackgroundColor3=Color3.fromRGB(45,45,45)
end)
