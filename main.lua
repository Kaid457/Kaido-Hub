-- ========= SETTING =========
_G.AutoFarm = true
_G.MobName = "Bandit"
_G.Bring = true
_G.BringDist = 50      -- 1 → 150
_G.AttackDist = 8

-- ========= PLAYER =========
local plr = game.Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")

plr.CharacterAdded:Connect(function(c)
    char = c
    root = c:WaitForChild("HumanoidRootPart")
end)

-- ========= UI =========
local gui = Instance.new("ScreenGui",game.CoreGui)
gui.Name = "SimpleFarmUI"

local MainFrame = Instance.new("Frame",gui)
MainFrame.Size = UDim2.new(0,220,0,260)
MainFrame.Position = UDim2.new(0.5,-110,0.5,-130)
MainFrame.BackgroundColor3 = Color3.fromRGB(25,25,25)
MainFrame.Active = true
MainFrame.Draggable = true

local function mkBtn(txt,y,cb)
    local b = Instance.new("TextButton",MainFrame)
    b.Size = UDim2.new(1,-20,0,30)
    b.Position = UDim2.new(0,10,0,y)
    b.Text = txt
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.new(1,1,1)
    b.MouseButton1Click:Connect(cb)
end

local function mkBox(ph,y,cb)
    local t = Instance.new("TextBox",MainFrame)
    t.Size = UDim2.new(1,-20,0,30)
    t.Position = UDim2.new(0,10,0,y)
    t.PlaceholderText = ph
    t.Text = ""
    t.BackgroundColor3 = Color3.fromRGB(40,40,40)
    t.TextColor3 = Color3.new(1,1,1)
    t.FocusLost:Connect(function() cb(t.Text) end)
end

local function mkSlider(text,y,min,max,val,cb)
    local l = Instance.new("TextLabel",MainFrame)
    l.Size = UDim2.new(1,-20,0,20)
    l.Position = UDim2.new(0,10,0,y)
    l.Text = text..": "..val
    l.TextColor3 = Color3.new(1,1,1)
    l.BackgroundTransparency = 1

    local s = Instance.new("TextButton",MainFrame)
    s.Size = UDim2.new(1,-20,0,20)
    s.Position = UDim2.new(0,10,0,y+20)
    s.Text = "◀ ▶"
    s.BackgroundColor3 = Color3.fromRGB(40,40,40)
    s.TextColor3 = Color3.new(1,1,1)

    s.MouseButton1Click:Connect(function()
        val = val + 5
        if val > max then val = min end
        l.Text = text..": "..val
        cb(val)
    end)
end

mkBtn("Auto Farm",10,function() _G.AutoFarm = not _G.AutoFarm end)
mkBtn("Bring Mob",50,function() _G.Bring = not _G.Bring end)
mkBox("Mob Name (Bandit)",90,function(t) if t~="" then _G.MobName=t end end)
mkSlider("Bring Dist",130,1,150,_G.BringDist,function(v) _G.BringDist=v end)
mkSlider("Attack Dist",180,4,15,_G.AttackDist,function(v) _G.AttackDist=v end)

-- ========= MENU TOGGLE =========
local UIS = game:GetService("UserInputService")
local menuOpen = true

UIS.InputBegan:Connect(function(i,gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightControl then
        menuOpen = not menuOpen
        MainFrame.Visible = menuOpen
    end
end)

-- ========= MOB CHECK =========
local function ok(v)
    if not v:IsA("Model") then return false end
    if not v:FindFirstChild("HumanoidRootPart") then return false end
    if not v:FindFirstChild("Humanoid") then return false end
    if v.Humanoid.Health <= 0 then return false end

    local n = v.Name:lower()
    if n:find("npc") or n:find("quest") or n:find("shop") then return false end
    if _G.MobName ~= "" and not n:find(_G.MobName:lower()) then return false end
    return true
end

local function getMob()
    local near,dist = nil,math.huge
    for _,v in pairs(workspace:GetChildren()) do
        if ok(v) then
            local d = (root.Position - v.HumanoidRootPart.Position).Magnitude
            if d < dist then dist=d; near=v end
        end
    end
    return near
end

-- ========= FARM LOOP =========
task.spawn(function()
    local vu = game:GetService("VirtualUser")
    while task.wait(0.15) do
        if not _G.AutoFarm or not root then continue end
        local m = getMob()
        if not m then continue end

        root.CFrame = m.HumanoidRootPart.CFrame * CFrame.new(0,0,_G.AttackDist)

        if _G.Bring then
            for _,v in pairs(workspace:GetChildren()) do
                if ok(v) then
                    local hrp = v.HumanoidRootPart
                    if (root.Position - hrp.Position).Magnitude <= _G.BringDist then
                        hrp.CanCollide = false
                        hrp.CFrame = m.HumanoidRootPart.CFrame * CFrame.new(math.random(-3,3),0,math.random(-3,3))
                    end
                end
            end
        end

        vu:Button1Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
        task.wait(0.05)
        vu:Button1Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
    end
end)
