-- BGX FISH IT
-- Executor : Delta (Mobile)
-- Author   : BGX

if not game:IsLoaded() then game.Loaded:Wait() end

--================ CONFIG =================
getgenv().CFG = {
    AutoFish = true,
    Blatant = false,
    InstantHook = false,

    AntiKick = true,
    AntiAFK = true,
    SafeMode = true,

    AutoDetectEventWeather = true,
    EventWeatherList = {"Storm","Blood","BloodMoon","Eclipse"},
    EventActive = false,

    BuyWeatherEnabled = false,
    BuyWeatherName = "Clear",
    BuyWeatherMaxCost = 50000,

    BuyBaitEnabled = false,
    BuyBaitName = "Basic Bait",
    BuyBaitAmount = 5,
    BuyBaitMaxCost = 50000,

    BuyRodEnabled = false,
    BuyRodName = "Common Rod",
    BuyRodMaxPrice = 500000,

    AutoQuest = true,

    CastDelay = 0.25
}

--================ SERVICES =================
local Players = game:GetService("Players")
local RS      = game:GetService("ReplicatedStorage")
local VU      = game:GetService("VirtualUser")

local LP      = Players.LocalPlayer
local Camera  = workspace.CurrentCamera

--================ ANTI KICK =================
if CFG.AntiKick then
    pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt,false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self,...)
            if getnamecallmethod()=="Kick" then
                return
            end
            return old(self,...)
        end)
        setreadonly(mt,true)
    end)
end

--================ ANTI AFK =================
if CFG.AntiAFK then
    LP.Idled:Connect(function()
        VU:Button2Down(Vector2.new(),Camera.CFrame)
        task.wait(1)
        VU:Button2Up(Vector2.new(),Camera.CFrame)
    end)
end

--================ UTILS =================
local function getChar()
    return LP.Character or LP.CharacterAdded:Wait()
end

local function getInv()
    return LP:FindFirstChild("Inventory") or LP:FindFirstChild("Backpack")
end

local function getMoney()
    for _,v in ipairs(LP:GetDescendants()) do
        if v:IsA("NumberValue") and v.Name:lower():find("money") then
            return v.Value
        end
    end
    return 0
end

local function getWeather()
    return workspace:FindFirstChild("Weather", true)
end

local function TP(cf)
    local hrp = getChar():WaitForChild("HumanoidRootPart")
    hrp.CFrame = cf
end

--================ PRICE FALLBACK =================
local PRICE = {
    ["Basic Bait"]=500,["Premium Bait"]=1000,["Golden Bait"]=5000,["Mythic Bait"]=15000,
    ["Common Rod"]=5000,["Uncommon Rod"]=10000,["Rare Rod"]=25000,
    ["Epic Rod"]=75000,["Legendary Rod"]=200000,["Mythic Rod"]=500000,
    ["Clear"]=1000,["Rain"]=5000,["Storm"]=15000
}
local function getItemPrice(n) return PRICE[n] end

--================ MASTER LIST =================
local ALL_WEATHER = {"Clear","Rain","Storm"}
local ALL_RODS    = {"Common Rod","Uncommon Rod","Rare Rod","Epic Rod","Legendary Rod","Mythic Rod"}
local ALL_BAITS   = {"Basic Bait","Premium Bait","Golden Bait","Mythic Bait"}

--================ MAP TELEPORT MANUAL =================
local MAP_TP = {
    ["Main Island"]     = CFrame.new(0,20,0),
    ["Snow Island"]     = CFrame.new(850,40,-1200),
    ["Volcano"]         = CFrame.new(-1400,60,900),
    ["Deep Sea"]        = CFrame.new(2100,-40,1800),
    ["Ghost Realm"]     = CFrame.new(1200,35,-900),
    ["Element Shrine"]  = CFrame.new(-420,40,670),
    ["Diamond Cave"]    = CFrame.new(980,55,1250),
}

--================ SMART QUEST DATA =================
local QUEST_ORDER = {
    {Rod="Ghostfin Rod",  CFrame=CFrame.new(1200,35,-900),  Notified=false},
    {Rod="Element Rod",   CFrame=CFrame.new(-420,40,670),   Notified=false},
    {Rod="Diamond Rod",   CFrame=CFrame.new(980,55,1250),   Notified=false}
}

--================ [REST SCRIPT SAMA SEPERTI SEBELUMNYA] =================
-- Semua logic AutoQuest, Buy Rod/Bait/Weather, Core Cast, AntiKick, AntiAFK tetap sama
--================ ORION UI =================
local OrionLib=loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Orion/main/source"))()

local Window=OrionLib:MakeWindow({
    Name="BGX FISH IT",
    HidePremium=true,
    SaveConfig=false
})

-- Main
local Main=Window:MakeTab({Name="Main"})
Main:AddToggle({Name="Auto Fish",Default=true,Callback=function(v)CFG.AutoFish=v end})
Main:AddToggle({Name="Instant Hook",Default=false,Callback=function(v)CFG.InstantHook=v end})

-- Shop
local Shop=Window:MakeTab({Name="Shop"})
Shop:AddToggle({Name="Buy Rod",Default=false,Callback=function(v)CFG.BuyRodEnabled=v end})
Shop:AddToggle({Name="Buy Bait",Default=false,Callback=function(v)CFG.BuyBaitEnabled=v end})
Shop:AddToggle({Name="Buy Weather",Default=false,Callback=function(v)CFG.BuyWeatherEnabled=v end})

-- Quest
local Quest=Window:MakeTab({Name="Quest"})
Quest:AddToggle({Name="Auto Quest",Default=true,Callback=function(v)CFG.AutoQuest=v end})

-- Tp
local TeleportTab=Window:MakeTab({Name="Teleport"})
for mapName,cf in pairs(MAP_TP) do
    TeleportTab:AddButton({
        Name="TP → "..mapName,
        Callback=function()
            TP(cf)
        end
    })
end

OrionLib:Init()
