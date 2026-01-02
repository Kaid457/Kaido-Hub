-- ===== SAILOR PIECE VIP GỘP =====
if getgenv().SP_VIP then return end
getgenv().SP_VIP = true

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local plr = Players.LocalPlayer

-- ===== SETTING =====
_G.AutoFarm = false
_G.MobName = ""
_G.Bring = true
_G.BringDist = 60
_G.MaxBring = 10
_G.AttackDist = 7

-- ===== CHARACTER SAFE =====
local char, hum, root
local function bind(c)
    char = c
    hum = c:WaitForChild("Humanoid")
    root = c:WaitForChild("HumanoidRootPart")
end
bind(plr.Character or plr.CharacterAdded:Wait())
plr.CharacterAdded:Connect(bind)

-- ===== UTIL =====
local function getHRP(m)
    return m:FindFirstChild("HumanoidRootPart")
        or m:FindFirstChild("Root")
        or m.PrimaryPart
end

local function isMob(m)
    if not m:IsA("Model") then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    local r = getHRP(m)
    if not h or not r or h.Health <= 0 then return false end
    local n = m.Name:lower()
    if n:find("npc") or n:find("quest") or n:find("shop") then return false end
    if _G.MobName ~= "" and not n:find(_G.MobName:lower()) then return false end
    return true
end

local function nearestMob()
    local best, dist = nil, math.huge
    for _,v in pairs(workspace:GetDescendants()) do
        if isMob(v) then
            local d = (root.Position - getHRP(v).Position).Magnitude
            if d < dist then
                dist = d
                best = v
            end
        end
    end
    return best
end

-- ===== FARM LOOP =====
task.spawn(function()
    while task.wait(0.15) do
        if not _G.AutoFarm or not hum or hum.Health <= 0 then continue end

        local mob = nearestMob()
        if not mob then continue end
        local hrp = getHRP(mob)

        root.CFrame = hrp.CFrame * CFrame.new(0,0,_G.AttackDist)

        if _G.Bring then
            local c = 0
            for _,v in pairs(workspace:GetDescendants()) do
                if c >= _G.MaxBring then break end
                if isMob(v) then
                    local h = getHRP(v)
                    if (root.Position - h.Position).Magnitude <= _G.BringDist then
                        h.CanCollide = false
                        h.Anchored = false
                        h.CFrame = hrp.CFrame * CFrame.new(math.random(-3,3),0,math.random(-3,3))
                        c += 1
                    end
                end
            end
        end

        VirtualUser:Button1Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
        task.wait(0.03)
        VirtualUser:Button1Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
    end
end)

-- ===== TP NPC =====
function TPNPC(name)
    for _,v in pairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name:lower():find(name:lower()) then
            local h = getHRP(v)
            if h then root.CFrame = h.CFrame * CFrame.new(0,0,3) break end
        end
    end
end
