local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local chromaEnabled = true

Lighting.GlobalShadows = false
Lighting.Brightness = 1.2
Lighting.ClockTime = 14 
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

Lighting.Ambient = Color3.fromRGB(80, 80, 85)
Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 75)
Lighting.ColorShift_Bottom = Color3.fromRGB(60, 60, 65)
Lighting.ColorShift_Top = Color3.fromRGB(50, 50, 55)
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0

Lighting.FogStart = 15
Lighting.FogEnd = 120
Lighting.FogColor = Color3.fromRGB(180, 180, 185)

local effects = {"Bloom", "Blur", "SunRays", "ColorCorrection", "DepthOfField"}
for _, effectName in ipairs(effects) do
    local fx = Lighting:FindFirstChild(effectName)
    if fx then fx.Enabled = false end
end

local colorCorrection = Lighting:FindFirstChild("VoidCC") or Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "VoidCC"
colorCorrection.TintColor = Color3.fromRGB(160, 155, 150)
colorCorrection.Brightness = -0.05
colorCorrection.Contrast = -0.15
colorCorrection.Saturation = -0.6
colorCorrection.Enabled = true
colorCorrection.Parent = Lighting

local bloom = Lighting:FindFirstChild("VoidBloom") or Instance.new("BloomEffect")
bloom.Name = "VoidBloom"
bloom.Intensity = 0.15
bloom.Size = 10
bloom.Threshold = 0.9
bloom.Enabled = true
bloom.Parent = Lighting

local function toggleChromaEffects()
    chromaEnabled = not chromaEnabled
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("MeshPart") and (item.Name:lower():find("chroma") or item.Parent.Name:lower():find("chroma")) then
            if not chromaEnabled then
                item.TextureID = "" 
                item.Color = Color3.fromRGB(200, 200, 200)
            end
        elseif item:IsA("Texture") and item.Name:lower():find("chroma") then
            item.Enabled = chromaEnabled
        end
    end
end

if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
    local chromaCommand = Instance.new("TextChatCommand")
    chromaCommand.Name = "ChromaToggleCommand"
    chromaCommand.PrimaryAlias = "/chromatoggle"
    chromaCommand.Parent = TextChatService:FindFirstChild("TextCommands") or TextChatService
    chromaCommand.Triggered:Connect(toggleChromaEffects)
else
    local localPlayer = Players.LocalPlayer
    if localPlayer then
        localPlayer.Chatted:Connect(function(message)
            if message:lower() == "/chromatoggle" then toggleChromaEffects() end
        end)
    end
end

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
local parentGui = (syn and syn.protect_gui and CoreGui) or playerGui

if parentGui then
    if parentGui:FindFirstChild("VoidTrackerGui") then
        parentGui.VoidTrackerGui:Destroy()
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "VoidTrackerGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = parentGui

    local fpsLabel = Instance.new("TextLabel")
    fpsLabel.Name = "FPSLabel"
    fpsLabel.Size = UDim2.new(0, 80, 0, 20)
    fpsLabel.Position = UDim2.new(1, -175, 0, 30)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
    fpsLabel.Font = Enum.Font.RobotoMono
    fpsLabel.TextSize = 13
    fpsLabel.TextStrokeTransparency = 0.1
    fpsLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    fpsLabel.Text = "FPS: --"
    fpsLabel.Parent = screenGui

    local pingLabel = Instance.new("TextLabel")
    pingLabel.Name = "PingLabel"
    pingLabel.Size = UDim2.new(0, 85, 0, 20)
    pingLabel.Position = UDim2.new(1, -95, 0, 30)
    pingLabel.BackgroundTransparency = 1
    pingLabel.TextXAlignment = Enum.TextXAlignment.Right
    pingLabel.Font = Enum.Font.RobotoMono
    pingLabel.TextSize = 13
    pingLabel.TextStrokeTransparency = 0.1
    pingLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    pingLabel.Text = "PING: --"
    pingLabel.Parent = screenGui

    local colorGood = Color3.fromRGB(85, 255, 85)    
    local colorWarn = Color3.fromRGB(255, 215, 0)    
    local colorBad  = Color3.fromRGB(255, 85, 85)    

    local fpsCount = 0
    local nextUpdate = os.clock() + 1

    RunService.RenderStepped:Connect(function()
        fpsCount = fpsCount + 1
        local now = os.clock()
        
        if now >= nextUpdate then
            local ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            
            if fpsCount >= 50 then fpsLabel.TextColor3 = colorGood
            elseif fpsCount >= 30 then fpsLabel.TextColor3 = colorWarn
            else fpsLabel.TextColor3 = colorBad end
            fpsLabel.Text = string.format("FPS: %d", fpsCount)
            
            if ping < 100 then pingLabel.TextColor3 = colorGood
            elseif ping < 230 then pingLabel.TextColor3 = colorWarn
            else pingLabel.TextColor3 = colorBad end
            pingLabel.Text = string.format("PING: %dms", ping)
            
            fpsCount = 0
            nextUpdate = now + 1
        end
    end)
end
