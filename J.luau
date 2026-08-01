--[[
    OMEGADEZZ HUB - ULTRA REMAKE
    Full 1 script
    Lebih stabil, banyak bug diperbaiki:
    - Auto farm duplikat dihapus
    - Variabel undefined diperbaiki
    - UI freeze diperbaiki
    - Typo Night diperbaiki
    - Freeze water dibuat aman
    - External loadstring berbahaya dimatikan
    - Tamaño NaN diganti reset ukuran
    - Banyak pcall supaya tidak mudah crash
]]

--=====================================================
-- SERVICES
--=====================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local GENV = (type(getgenv) == "function" and getgenv()) or _G

--=====================================================
-- SAFE HELPERS
--=====================================================
local function safeNotify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title or "Notification",
            Text = text or "",
            Duration = duration or 5,
        })
    end)
end

local function safeWarn(...)
    pcall(warn, ...)
end

local function getRemote(name)
    local rEvents = ReplicatedStorage:FindFirstChild("rEvents")
    return rEvents and rEvents:FindFirstChild(name)
end

local function safeFireServer(remote, ...)
    if not remote then return end
    local args = {...}
    pcall(function()
        remote:FireServer(unpack(args))
    end)
end

local function safeInvokeServer(remote, ...)
    if not remote then return end
    local args = {...}
    pcall(function()
        remote:InvokeServer(unpack(args))
    end)
end

local function safeFireTouch(partA, partB, mode)
    if type(firetouchinterest) == "function" and partA and partB then
        pcall(function()
            firetouchinterest(partA, partB, mode)
        end)
    end
end

local function getPing()
    local success, ping = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return success and ping or 0
end

local function formatNumberWithCommas(number)
    if type(number) ~= "number" then
        return "0"
    end

    local formatted = tostring(math.floor(number)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return formatted:gsub("^,", "")
end

local function formatAbbreviated(number)
    if type(number) ~= "number" then
        return "0"
    end

    local negative = number < 0
    number = math.abs(number)

    local abbreviations = {"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"}
    local index = 1

    while number >= 1000 and index < #abbreviations do
        number = number / 1000
        index = index + 1
    end

    return (negative and "-" or "") .. string.format("%.2f", number) .. abbreviations[index]
end

local function formatDisplay(value)
    if type(value) ~= "number" then
        return "[ ? ]"
    end

    return "[ " .. formatNumberWithCommas(value) .. " | " .. formatAbbreviated(value) .. " ]"
end

local function formatNumberShort(number)
    if type(number) ~= "number" then
        return "0"
    end

    local isNegative = number < 0
    number = math.abs(number)

    if number >= 1e15 then
        return (isNegative and "-" or "") .. string.format("%.2fQa", number / 1e15)
    elseif number >= 1e12 then
        return (isNegative and "-" or "") .. string.format("%.2fT", number / 1e12)
    elseif number >= 1e9 then
        return (isNegative and "-" or "") .. string.format("%.2fB", number / 1e9)
    elseif number >= 1e6 then
        return (isNegative and "-" or "") .. string.format("%.2fM", number / 1e6)
    elseif number >= 1e3 then
        return (isNegative and "-" or "") .. string.format("%.2fK", number / 1e3)
    else
        return (isNegative and "-" or "") .. string.format("%.2f", number)
    end
end

local function getMuscleEvent()
    return LocalPlayer:FindFirstChild("muscleEvent")
end

local function fireRep(count)
    local muscleEvent = getMuscleEvent()
    if not muscleEvent then return end

    for _ = 1, count do
        safeFireServer(muscleEvent, "rep")
    end
end

local function getLeaderstats()
    return LocalPlayer:FindFirstChild("leaderstats")
end

local function getStrength()
    local leaderstats = getLeaderstats()
    local strength = leaderstats and leaderstats:FindFirstChild("Strength")
    return strength and strength.Value or 0
end

local function getRebirths()
    local leaderstats = getLeaderstats()
    local rebirths = leaderstats and leaderstats:FindFirstChild("Rebirths")
    return rebirths and rebirths.Value or 0
end

local function getDurability()
    local durability = LocalPlayer:FindFirstChild("Durability")
    return durability and durability.Value or 0
end

local function getHRP()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function teleportToCFrame(cf)
    local hrp = getHRP()
    if not hrp then return end

    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        hrp.CFrame = cf
    end)
end

local function eatProteinEgg()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local eatEvent = getRemote("eatEvent")

    if not (backpack and eatEvent) then return end

    for _, item in pairs(backpack:GetChildren()) do
        if item.Name == "Protein Egg" or item.Name == "ProteinEgg" then
            safeFireServer(eatEvent, "eat", item)
            break
        end
    end
end

local function hitRock5M()
    local rock = workspace:FindFirstChild("Rock5M")
    local hitEvent = getRemote("hitEvent")
    local hrp = getHRP()

    if rock and hitEvent and hrp then
        pcall(function()
            hrp.CFrame = rock.CFrame * CFrame.new(0, 0, -5)
        end)

        safeFireServer(hitEvent, "hit", rock)
    end
end

local function unequipAllPets()
    local petsFolder = LocalPlayer:FindFirstChild("petsFolder")
    if not petsFolder then return end

    local equipPetEvent = getRemote("equipPetEvent")
    if not equipPetEvent then return end

    for _, folder in pairs(petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in pairs(folder:GetChildren()) do
                safeFireServer(equipPetEvent, "unequipPet", pet)
            end
        end
    end

    task.wait(0.1)
end

local function equipPetByName(name, maxCount)
    local petsFolder = LocalPlayer:FindFirstChild("petsFolder")
    if not petsFolder then return 0 end

    local equipPetEvent = getRemote("equipPetEvent")
    if not equipPetEvent then return 0 end

    local equipped = 0

    for _, folder in pairs(petsFolder:GetChildren()) do
        if folder:IsA("Folder") then
            for _, pet in pairs(folder:GetChildren()) do
                if pet.Name == name then
                    safeFireServer(equipPetEvent, "equipPet", pet)
                    equipped = equipped + 1

                    if maxCount and equipped >= maxCount then
                        return equipped
                    end
                end
            end
        end
    end

    return equipped
end

local function getGoldenRebirthCount()
    local ultimates = LocalPlayer:FindFirstChild("ultimatesFolder")
    if ultimates and ultimates:FindFirstChild("Golden Rebirth") then
        return ultimates["Golden Rebirth"].Value or 0
    end

    return 0
end

local function getStrengthRequiredForRebirth()
    local rebirths = getRebirths()
    local baseStrength = 10000 + (5000 * rebirths)

    local golden = getGoldenRebirthCount()
    if golden >= 1 and golden <= 5 then
        baseStrength = baseStrength * (1 - golden * 0.1)
    end

    return math.floor(baseStrength)
end

local function extractBaseName(text)
    if not text or text == "" then
        return ""
    end

    local name = text:match("^(.-)%s*%(")
    if name and name ~= "" then
        return name
    end

    return text
end

--=====================================================
-- ANTI AFK
--=====================================================
pcall(function()
    LocalPlayer.Idled:Connect(function()
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam then
                VirtualUser:Button2Down(Vector2.zero, cam.CFrame)
                task.wait(1)
                VirtualUser:Button2Up(Vector2.zero, cam.CFrame)
                safeWarn("Anti-AFK: Prevented kick")
            end
        end)
    end)
end)

--=====================================================
-- LOAD LIBRARY
--=====================================================
local library
do
    local success, result = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/OMEGADEZZ/libreria-hz/refs/heads/main/libreria", true))()
    end)

    if success then
        library = result
    else
        error("Library gagal dimuat: " .. tostring(result))
    end
end

local window = library:AddWindow("OMEGADEZZ HUB | ULTRA REMAKE", {
    main_color = Color3.fromRGB(255, 119, 0),
    min_size = Vector2.new(720, 800),
    can_resize = true,
})

--=====================================================
-- TAB: FARM OP
--=====================================================
local AutoFarm = window:AddTab("FARM OP")

--=====================================================
-- AUTO FARM OP - SINGLE SYSTEM
--=====================================================
GENV.OmegadezzAutoFarmMode = GENV.OmegadezzAutoFarmMode or "OFF"

local autoFarmSelectedMode = "HIGH_PING"

local AUTO_FARM_MODES = {
    HIGH_PING = {
        reps = 10,
        maxPing = 450,
        resumePing = 250,
        eggInterval = 1800,
        rockInterval = 5,
    },
    LOW_PING = {
        reps = 40,
        maxPing = 150,
        resumePing = 100,
        eggInterval = 1800,
        rockInterval = 5,
    },
}

local farmModeDropdown = AutoFarm:AddDropdown("Mode Ping Auto Farm", function(value)
    autoFarmSelectedMode = value

    if GENV.OmegadezzAutoFarmMode ~= "OFF" then
        GENV.OmegadezzAutoFarmMode = value
    end

    safeWarn("[Auto Farm] Mode dipilih:", value)
end)

farmModeDropdown:Add("HIGH_PING")
farmModeDropdown:Add("LOW_PING")

AutoFarm:AddSwitch("Auto Farm OP", function(state)
    if state then
        GENV.OmegadezzAutoFarmMode = autoFarmSelectedMode
    else
        GENV.OmegadezzAutoFarmMode = "OFF"
    end

    safeWarn("[Auto Farm] Estado:", GENV.OmegadezzAutoFarmMode)
end)

task.spawn(function()
    local lastEgg = os.clock()
    local lastRock = os.clock()
    local paused = false

    while true do
        local mode = GENV.OmegadezzAutoFarmMode
        local cfg = AUTO_FARM_MODES[mode]

        if cfg then
            local ping = getPing()

            if ping > cfg.maxPing then
                if not paused then
                    safeWarn("[Auto Farm] Ping alto:", math.floor(ping), "ms. Pausing...")
                    paused = true
                end
            elseif ping <= cfg.resumePing then
                if paused then
                    safeWarn("[Auto Farm] Ping bajo:", math.floor(ping), "ms. Resuming...")
                    paused = false
                end
            end

            if not paused then
                fireRep(cfg.reps)

                if os.clock() - lastEgg >= cfg.eggInterval then
                    eatProteinEgg()
                    lastEgg = os.clock()
                end

                if os.clock() - lastRock >= cfg.rockInterval then
                    hitRock5M()
                    lastRock = os.clock()
                end
            end
        else
            paused = false
        end

        task.wait(0.05)
    end
end)

--=====================================================
-- AUTO COMER HUEVO
--=====================================================
local autoEatEnabled = false

task.spawn(function()
    while true do
        if autoEatEnabled then
            eatProteinEgg()
            task.wait(1800)
        else
            task.wait(1)
        end
    end
end)

AutoFarm:AddSwitch("Auto Comer Huevo de Proteína cada 30 Minutos", function(state)
    autoEatEnabled = state
end)

--=====================================================
-- AUTO GIRAR RULETA
--=====================================================
GENV.OmegadezzAutoSpinWheel = false
local autoSpinRunning = false

AutoFarm:AddSwitch("Auto Girar Ruleta", function(state)
    GENV.OmegadezzAutoSpinWheel = state

    if state and not autoSpinRunning then
        autoSpinRunning = true

        task.spawn(function()
            while GENV.OmegadezzAutoSpinWheel do
                pcall(function()
                    local wheelRemote = getRemote("openFortuneWheelRemote")
                    local chances = ReplicatedStorage:FindFirstChild("fortuneWheelChances")

                    if wheelRemote and chances and chances:FindFirstChild("Fortune Wheel") then
                        wheelRemote:InvokeServer("openFortuneWheel", chances["Fortune Wheel"])
                    end
                end)

                task.wait(0.5)
            end

            autoSpinRunning = false
        end)
    end
end)

--=====================================================
-- OCULTAR ICONOS
--=====================================================
AutoFarm:AddSwitch("Ocultar todos los Iconos", function(bool)
    pcall(function()
        for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
            if obj:IsA("Frame") then
                pcall(function()
                    obj.Visible = not bool
                end)
            end
        end
    end)
end)

--=====================================================
-- ANTI LAG
--=====================================================
AutoFarm:AddButton("Anti Lag", function()
    pcall(function()
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                pcall(function()
                    v.Enabled = false
                end)
            end
        end

        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0

        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)

        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then
                pcall(function()
                    v.Transparency = 1
                end)
            elseif v:IsA("BasePart") and not v:IsA("MeshPart") then
                pcall(function()
                    v.Material = Enum.Material.SmoothPlastic
                    v.Reflectance = 0
                end)
            end
        end

        for _, v in pairs(Lighting:GetChildren()) do
            if
                v:IsA("BlurEffect")
                or v:IsA("SunRaysEffect")
                or v:IsA("ColorCorrectionEffect")
                or v:IsA("BloomEffect")
                or v:IsA("DepthOfFieldEffect")
            then
                pcall(function()
                    v.Enabled = false
                end)
            end
        end

        safeNotify("Anti Lag", "Full optimization applied!")
    end)
end)

--=====================================================
-- FULL OPTIMIZATION AMAN
--=====================================================
AutoFarm:AddButton("Full Optimization", function()
    pcall(function()
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") then
                pcall(function()
                    obj:Destroy()
                end)
            end
        end

        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
                pcall(function()
                    obj:Destroy()
                end)
            end
        end

        for _, v in pairs(Lighting:GetChildren()) do
            if v:IsA("Sky") then
                pcall(function()
                    v:Destroy()
                end)
            end
        end

        local darkSky = Instance.new("Sky")
        darkSky.Name = "DarkSky"
        darkSky.SkyboxBk = "rbxassetid://0"
        darkSky.SkyboxDn = "rbxassetid://0"
        darkSky.SkyboxFt = "rbxassetid://0"
        darkSky.SkyboxLf = "rbxassetid://0"
        darkSky.SkyboxRt = "rbxassetid://0"
        darkSky.SkyboxUp = "rbxassetid://0"
        darkSky.Parent = Lighting

        Lighting.Brightness = 0
        Lighting.ClockTime = 0
        Lighting.OutdoorAmbient = Color3.new(0, 0, 0)
        Lighting.Ambient = Color3.new(0, 0, 0)
        Lighting.FogColor = Color3.new(0, 0, 0)
        Lighting.FogEnd = 100

        safeNotify("Full Optimization", "Optimisasi visual diterapkan.")
    end)
end)

--=====================================================
-- EQUIP SWIFT SAMURAI
--=====================================================
AutoFarm:AddButton("Equip Swift Samurai", function()
    unequipAllPets()
    local count = equipPetByName("Swift Samurai", 8)
    safeNotify("Swift Samurai", "Equipados: " .. tostring(count))
end)

--=====================================================
-- JUNGLE BUTTONS
--=====================================================
AutoFarm:AddButton("Jungle Squat", function()
    teleportToCFrame(CFrame.new(-8371.4336, 6.7981, 2858.8853))
    task.wait(0.2)

    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end)
end)

AutoFarm:AddButton("Jungle Lift", function()
    teleportToCFrame(CFrame.new(-8652.8672, 29.2667, 2089.2617))
    task.wait(0.2)

    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end)
end)

--=====================================================
-- FAST REBIRTH FOLDER
--=====================================================
AutoFarm:AddLabel("Rebirths Gained").TextSize = 23

local fastStrengthFolder = AutoFarm:AddFolder("Funcion de Rebirth Rapido")

local footerTimeLabel = fastStrengthFolder:AddLabel("0d 0h 0m 0s")
footerTimeLabel.TextSize = 18

local footerRebirthsLabel = fastStrengthFolder:AddLabel("Rebirths: 0")
footerRebirthsLabel.TextSize = 18

local footerRebirthsGainedLabel = fastStrengthFolder:AddLabel("Rebirths Ganados: 0")
footerRebirthsGainedLabel.TextSize = 18

local fastRebirthStartTime = os.clock()
local fastRebirthInitial = getRebirths()

task.spawn(function()
    while true do
        local elapsed = os.clock() - fastRebirthStartTime

        local days = math.floor(elapsed / 86400)
        local hours = math.floor((elapsed % 86400) / 3600)
        local minutes = math.floor((elapsed % 3600) / 60)
        local seconds = math.floor(elapsed % 60)

        footerTimeLabel.Text = string.format("%dd %dh %dm %ds", days, hours, minutes, seconds)

        local current = getRebirths()
        local gained = current - fastRebirthInitial

        footerRebirthsLabel.Text = "Rebirths: " .. tostring(current)
        footerRebirthsGainedLabel.Text = "Rebirths Ganados: " .. tostring(gained)

        task.wait(1)
    end
end)

GENV.OmegadezzFastRebirth = false
local fastRebirthRunning = false

local FarmPet = "Swift Samurai"
local RebirthPet = "Tribal Overlord"

fastStrengthFolder:AddSwitch("Rebirth Rapidos", function(state)
    GENV.OmegadezzFastRebirth = state

    if state and not fastRebirthRunning then
        fastRebirthRunning = true
        safeWarn("⚡ AutoFarming ACTIVADO")

        task.spawn(function()
            while GENV.OmegadezzFastRebirth do
                local requiredStrength = getStrengthRequiredForRebirth()
                safeWarn("Necesario para renacer:", requiredStrength)

                unequipAllPets()
                equipPetByName(FarmPet)

                while GENV.OmegadezzFastRebirth and getStrength() < requiredStrength do
                    fireRep(10)
                    task.wait(0.05)
                end

                if not GENV.OmegadezzFastRebirth then
                    break
                end

                unequipAllPets()
                equipPetByName(RebirthPet)

                local oldRebirths = getRebirths()
                local attempts = 0
                local rebirthRemote = getRemote("rebirthRemote")

                repeat
                    safeInvokeServer(rebirthRemote, "rebirthRequest")
                    attempts = attempts + 1
                    task.wait(0.2)
                until getRebirths() > oldRebirths or not GENV.OmegadezzFastRebirth or attempts > 50

                safeWarn("Renacimiento hecho. Reiniciando ciclo.")
            end

            fastRebirthRunning = false
            safeWarn("🛑 AutoFarming DETENIDO")
        end)
    else
        safeWarn("🛑 AutoFarming DESACTIVADO")
    end
end)

--=====================================================
-- REBIRTH SIN PAQUETES
--=====================================================
local rebirthFolder = AutoFarm:AddFolder("Rebirth Sin Paquetes")

local targetRebirthAmount = nil
local farmingTarget = false
local repSpeed = 10

rebirthFolder:AddTextBox("Número objetivo de renacimientos", function(value)
    local amount = tonumber(value)
    local currentRebirths = getRebirths()

    if amount and amount >= currentRebirths then
        targetRebirthAmount = amount
    end
end, {clear = false})

local targetRebirthToggle = rebirthFolder:AddSwitch("Iniciar", function(enabled)
    farmingTarget = enabled

    if enabled then
        task.spawn(function()
            while farmingTarget do
                local currentRebirths = getRebirths()
                local requiredStrength = 10000 + (5000 * currentRebirths)

                if targetRebirthAmount and currentRebirths >= targetRebirthAmount then
                    pcall(function()
                        targetRebirthToggle:Set(false)
                    end)

                    farmingTarget = false
                    break
                end

                if getStrength() >= requiredStrength then
                    safeInvokeServer(getRemote("rebirthRemote"), "rebirthRequest")
                    task.wait(0.7)
                else
                    fireRep(repSpeed)
                end

                task.wait(0.1)
            end
        end)
    end
end)

--=====================================================
-- AUTO TELEPORT MUSCLE KING
--=====================================================
GENV.OmegadezzAutoTeleportKing = false
local autoTeleportKingRunning = false

rebirthFolder:AddSwitch("Auto Teletransportarse al Muscle King", function(enabled)
    GENV.OmegadezzAutoTeleportKing = enabled

    if enabled and not autoTeleportKingRunning then
        autoTeleportKingRunning = true

        task.spawn(function()
            local targetCFrame = CFrame.new(-8750.1318359375, 124.37654876708984, -5861.2666015625)

            while GENV.OmegadezzAutoTeleportKing do
                teleportToCFrame(targetCFrame)
                task.wait(0.2)
            end

            autoTeleportKingRunning = false
        end)
    end
end)

--=====================================================
-- AUTO SIZE 2
--=====================================================
GENV.OmegadezzAutoSize2 = false
local autoSize2Running = false

rebirthFolder:AddSwitch("Auto Colocar Tamaño 2", function(enabled)
    GENV.OmegadezzAutoSize2 = enabled

    if enabled and not autoSize2Running then
        autoSize2Running = true

        task.spawn(function()
            local sizeRemote = getRemote("changeSpeedSizeRemote")

            while GENV.OmegadezzAutoSize2 do
                safeInvokeServer(sizeRemote, "changeSize", 2)
                task.wait(1)
            end

            autoSize2Running = false
        end)
    end
end)

--=====================================================
-- EJERCICIOS AUTOMATICOS
--=====================================================
local autoEquipToolsFolder = AutoFarm:AddFolder("Ejercicios Automaticos")

autoEquipToolsFolder:AddButton("Gamepass AutoLift", function()
    pcall(function()
        local gamepassFolder = ReplicatedStorage:FindFirstChild("gamepassIds")
        local ownedGamepasses = LocalPlayer:FindFirstChild("ownedGamepasses")

        if gamepassFolder and ownedGamepasses then
            for _, gamepass in pairs(gamepassFolder:GetChildren()) do
                local value = Instance.new("IntValue")
                value.Name = gamepass.Name
                value.Value = gamepass.Value
                value.Parent = ownedGamepasses
            end

            safeNotify("Gamepass", "AutoLift gamepass values created.")
        end
    end)
end)

local function createAutoToolSwitch(toolName, globalVar)
    autoEquipToolsFolder:AddSwitch("Auto " .. toolName, function(value)
        GENV[globalVar] = value

        if value then
            task.spawn(function()
                while GENV[globalVar] do
                    local backpack = LocalPlayer:FindFirstChild("Backpack")
                    local character = LocalPlayer.Character
                    local humanoid = character and character:FindFirstChild("Humanoid")

                    local tool = (backpack and backpack:FindFirstChild(toolName)) or (character and character:FindFirstChild(toolName))

                    if tool and humanoid and tool.Parent ~= character then
                        pcall(function()
                            humanoid:EquipTool(tool)
                        end)
                    end

                    safeFireServer(getMuscleEvent(), "rep")
                    task.wait(0.1)
                end
            end)
        else
            local character = LocalPlayer.Character
            local equipped = character and character:FindFirstChild(toolName)
            local backpack = LocalPlayer:FindFirstChild("Backpack")

            if equipped and backpack then
                pcall(function()
                    equipped.Parent = backpack
                end)
            end
        end
    end)
end

createAutoToolSwitch("Weight", "OmegadezzAutoWeight")
createAutoToolSwitch("Pushups", "OmegadezzAutoPushups")
createAutoToolSwitch("Handstands", "OmegadezzAutoHandstands")
createAutoToolSwitch("Situps", "OmegadezzAutoSitups")

--=====================================================
-- AUTO PUNCH
--=====================================================
GENV.OmegadezzFastHitActive = false
local autoPunchRunning = false

autoEquipToolsFolder:AddSwitch("Auto Punch", function(value)
    GENV.OmegadezzFastHitActive = value

    if value and not autoPunchRunning then
        autoPunchRunning = true

        task.spawn(function()
            while GENV.OmegadezzFastHitActive do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and character then
                    pcall(function()
                        punch.Parent = character
                    end)

                    if punch:FindFirstChild("attackTime") then
                        pcall(function()
                            punch.attackTime.Value = 0
                        end)
                    end
                end

                task.wait(0.1)
            end

            autoPunchRunning = false
        end)

        task.spawn(function()
            while GENV.OmegadezzFastHitActive do
                local muscleEvent = getMuscleEvent()
                safeFireServer(muscleEvent, "punch", "rightHand")
                safeFireServer(muscleEvent, "punch", "leftHand")

                local character = LocalPlayer.Character
                local punchTool = character and character:FindFirstChild("Punch")

                if punchTool then
                    pcall(function()
                        punchTool:Activate()
                    end)
                end

                task.wait(0.05)
            end
        end)
    else
        local character = LocalPlayer.Character
        local equipped = character and character:FindFirstChild("Punch")
        local backpack = LocalPlayer:FindFirstChild("Backpack")

        if equipped and backpack then
            pcall(function()
                equipped.Parent = backpack
            end)
        end
    end
end)

--=====================================================
-- FAST TOOLS
--=====================================================
autoEquipToolsFolder:AddSwitch("Fast Tools", function(value)
    local toolSettings = {
        {"Punch", "attackTime", value and 0 or 0.35},
        {"Ground Slam", "attackTime", value and 0 or 6},
        {"Stomp", "attackTime", value and 0 or 7},
        {"Handstands", "repTime", value and 0 or 1},
        {"Pushups", "repTime", value and 0 or 1},
        {"Weight", "repTime", value and 0 or 1},
        {"Situps", "repTime", value and 0 or 1},
    }

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local character = LocalPlayer.Character

    for _, toolInfo in ipairs(toolSettings) do
        local toolName = toolInfo[1]
        local valueName = toolInfo[2]
        local newValue = toolInfo[3]

        if backpack then
            local tool = backpack:FindFirstChild(toolName)
            if tool and tool:FindFirstChild(valueName) then
                pcall(function()
                    tool[valueName].Value = newValue
                end)
            end
        end

        if character then
            local equippedTool = character:FindFirstChild(toolName)
            if equippedTool and equippedTool:FindFirstChild(valueName) then
                pcall(function()
                    equippedTool[valueName].Value = newValue
                end)
            end
        end
    end
end)

--=====================================================
-- TAB: STATS
--=====================================================
local estadisticas = window:AddTab("STATS")

local SelectPlayerName = ""

local PlayerDrop = estadisticas:AddDropdown("Seleccionar Jugador", function(value)
    SelectPlayerName = value:match("| (.+)") or value
end)

local function refreshStatsPlayerDropdown()
    pcall(function()
        PlayerDrop:Clear()
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        pcall(function()
            PlayerDrop:Add(plr.DisplayName .. " | " .. plr.Name)
        end)
    end
end

refreshStatsPlayerDropdown()

Players.PlayerAdded:Connect(function()
    task.wait(0.25)
    refreshStatsPlayerDropdown()
end)

Players.PlayerRemoving:Connect(function()
    task.wait(0.25)
    refreshStatsPlayerDropdown()
end)

local Update = estadisticas:AddLabel("")
local Update1 = estadisticas:AddLabel("")
local Update2 = estadisticas:AddLabel("")
local Update3 = estadisticas:AddLabel("")
local Update4 = estadisticas:AddLabel("")
local Update5 = estadisticas:AddLabel("")
local Update6 = estadisticas:AddLabel("")
local Update9 = estadisticas:AddLabel("")
local Update10 = estadisticas:AddLabel("")
local Update11 = estadisticas:AddLabel("")
local Update12 = estadisticas:AddLabel("")
local Update13 = estadisticas:AddLabel("")

task.spawn(function()
    while task.wait(0.25) do
        if SelectPlayerName ~= "" then
            local player = Players:FindFirstChild(SelectPlayerName)

            if player then
                if player:FindFirstChild("Gems") then
                    Update1.Text = "Gemas: " .. formatDisplay(player.Gems.Value)
                end

                if player:FindFirstChild("Agility") then
                    Update3.Text = "Agilidad: " .. formatDisplay(player.Agility.Value)
                end

                if player:FindFirstChild("Durability") then
                    Update4.Text = "Durabilidad: " .. formatDisplay(player.Durability.Value)
                end

                if player:FindFirstChild("muscleKingTime") then
                    Update6.Text = "Tiempo en Muscle King: " .. formatDisplay(player.muscleKingTime.Value)
                end

                if player:FindFirstChild("customSize") then
                    Update10.Text = "Tamaño Personalizado: " .. formatDisplay(player.customSize.Value)
                end

                if player:FindFirstChild("customSpeed") then
                    Update11.Text = "Velocidad personalizada: " .. formatDisplay(player.customSpeed.Value)
                end

                if player:FindFirstChild("evilKarma") then
                    Update12.Text = "Karma Malvada: " .. formatDisplay(player.evilKarma.Value)
                end

                if player:FindFirstChild("goodKarma") then
                    Update13.Text = "Karma Buena: " .. formatDisplay(player.goodKarma.Value)
                end

                local leaderstats = player:FindFirstChild("leaderstats")

                if leaderstats then
                    if leaderstats:FindFirstChild("Strength") then
                        Update.Text = "Fuerza: " .. formatDisplay(leaderstats.Strength.Value)
                    end

                    if leaderstats:FindFirstChild("Rebirths") then
                        Update2.Text = "Renacimientos: " .. formatDisplay(leaderstats.Rebirths.Value)
                    end

                    if leaderstats:FindFirstChild("Kills") then
                        Update5.Text = "Kills: " .. formatDisplay(leaderstats.Kills.Value)
                    end
                end

                if player:FindFirstChild("currentMap") then
                    Update9.Text = "Mapa actual: " .. tostring(player.currentMap.Value)
                else
                    Update9.Text = "Mapa actual: Sin datos"
                end
            end
        end
    end
end)

--=====================================================
-- ADVANCED STATS
--=====================================================
estadisticas:AddLabel("————————————————————————————")
estadisticas:AddLabel("Estadísticas Avanzadas:").TextSize = 24

local enemyHealthLabel = estadisticas:AddLabel("Enemy Health: N/A")
enemyHealthLabel.TextSize = 20
enemyHealthLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

local playerDamageLabel = estadisticas:AddLabel("Your Damage: N/A")
playerDamageLabel.TextSize = 20
playerDamageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

local hitsToKillLabel = estadisticas:AddLabel("Hits to Kill: N/A")
hitsToKillLabel.TextSize = 20
hitsToKillLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

local function calculateEnemyHealth(targetPlayer)
    if not targetPlayer then
        return 0
    end

    local baseDura = 0

    local durabilityStat = targetPlayer:FindFirstChild("Durability")

    if not durabilityStat then
        local ls = targetPlayer:FindFirstChild("leaderstats")
        if ls then
            durabilityStat = ls:FindFirstChild("Durability")
        end
    end

    if durabilityStat and type(durabilityStat.Value) == "number" then
        baseDura = durabilityStat.Value
    end

    local totalMultiplier = 1

    local ultFolder = targetPlayer:FindFirstChild("ultimatesFolder")
    if ultFolder then
        local infernalHealth = ultFolder:FindFirstChild("Infernal Health")
        if infernalHealth then
            local upgrades = infernalHealth.Value or 0
            totalMultiplier = totalMultiplier + (0.15 * upgrades)
        end
    end

    local backpack = targetPlayer:FindFirstChild("Backpack")
    if backpack then
        local equippedPets = backpack:FindFirstChild("EquippedPets") or backpack:FindFirstChild("equippedPets")

        if equippedPets then
            for _, pet in ipairs(equippedPets:GetChildren()) do
                local petName = pet.Name:lower()

                if petName:find("mighty") and petName:find("monster") then
                    totalMultiplier = totalMultiplier + 0.5
                    break
                end
            end
        end
    end

    return baseDura * totalMultiplier
end

local function calculateLocalPlayerDamage()
    local leaderstats = getLeaderstats()
    local strengthStat = leaderstats and leaderstats:FindFirstChild("Strength")

    if not strengthStat or type(strengthStat.Value) ~= "number" then
        return 0
    end

    local baseDamage = strengthStat.Value * 0.0667
    local totalMultiplier = 1

    local ultFolder = LocalPlayer:FindFirstChild("ultimatesFolder")
    if ultFolder then
        local demonDamage = ultFolder:FindFirstChild("Demon Damage")
        if demonDamage then
            local upgrades = demonDamage.Value or 0
            totalMultiplier = totalMultiplier + math.min(0.1 * upgrades, 0.5)
        end
    end

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        local equippedPets = backpack:FindFirstChild("EquippedPets") or backpack:FindFirstChild("equippedPets")

        if equippedPets then
            for _, pet in ipairs(equippedPets:GetChildren()) do
                local petName = pet.Name:lower()

                if petName:find("wild") and petName:find("wizard") then
                    totalMultiplier = totalMultiplier + 0.5
                    break
                end
            end
        end
    end

    return baseDamage * totalMultiplier
end

local function calculateHitsToKill(health, damage)
    if damage <= 0 then
        return "∞"
    end

    local hits = math.ceil(health / damage)

    if hits > 50 then
        return "∞"
    elseif hits < 1 then
        return 1
    else
        return hits
    end
end

local function updateAdvancedStats(targetPlayer)
    if not targetPlayer then
        enemyHealthLabel.Text = "Vida del Enemigo: N/A"
        playerDamageLabel.Text = "Mi Daño: N/A"
        hitsToKillLabel.Text = "Golpes para Matar: N/A"
        return
    end

    local enemyHealth = calculateEnemyHealth(targetPlayer)
    local playerDamage = calculateLocalPlayerDamage()
    local hitsToKill = calculateHitsToKill(enemyHealth, playerDamage)

    enemyHealthLabel.Text = "Vida del Enemigo: " .. formatDisplay(enemyHealth)
    playerDamageLabel.Text = "Mi Daño: " .. formatDisplay(playerDamage)
    hitsToKillLabel.Text = "Golpes para matarlo: " .. tostring(hitsToKill)
end

task.spawn(function()
    while true do
        local selectedPlayer = Players:FindFirstChild(SelectPlayerName)

        if selectedPlayer then
            updateAdvancedStats(selectedPlayer)
        else
            updateAdvancedStats(nil)
        end

        task.wait(0.2)
    end
end)

--=====================================================
-- TAB: KILL
--=====================================================
local Killer = window:AddTab("KILL")

local playerWhitelist = {}
local targetPlayerNames = {}

local autoGoodKarma = false
local autoBadKarma = false
local autoKill = false
local killTarget = false
local spying = false

local autoEquipPunch = false
local autoPunchNoAnim = false

local goodKarmaRunning = false
local badKarmaRunning = false
local autoKillRunning = false
local killTargetRunning = false
local autoEquipPunchRunning = false
local autoPunchNoAnimRunning = false

local titleLabel = Killer:AddLabel("Seleccione PET de daño o durabilidad")
titleLabel.TextSize = 18
titleLabel.Font = Enum.Font.Merriweather
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

--=====================================================
-- PET DROPDOWN
--=====================================================
local petDropdown = Killer:AddDropdown("Seleccionar Pet", function(text)
    unequipAllPets()
    task.wait(0.2)

    local petName = text
    local equipped = equipPetByName(petName, 8)

    safeNotify("Pet", "Equipados: " .. tostring(equipped) .. " " .. petName)
end)

petDropdown:Add("Wild Wizard")
petDropdown:Add("Mighty Monster")

--=====================================================
-- AUTO KARMA BUENO
--=====================================================
Killer:AddSwitch("Auto Karma Bueno", function(bool)
    autoGoodKarma = bool

    if bool and not goodKarmaRunning then
        goodKarmaRunning = true

        task.spawn(function()
            while autoGoodKarma do
                local playerChar = LocalPlayer.Character
                local rightHand = playerChar and playerChar:FindFirstChild("RightHand")
                local leftHand = playerChar and playerChar:FindFirstChild("LeftHand")

                if playerChar and rightHand and leftHand then
                    for _, target in ipairs(Players:GetPlayers()) do
                        if target ~= LocalPlayer then
                            local evilKarma = target:FindFirstChild("evilKarma")
                            local goodKarma = target:FindFirstChild("goodKarma")

                            if
                                evilKarma
                                and goodKarma
                                and evilKarma:IsA("IntValue")
                                and goodKarma:IsA("IntValue")
                                and evilKarma.Value > goodKarma.Value
                            then
                                local rootPart = target.Character and target.Character:FindFirstChild("HumanoidRootPart")

                                if rootPart then
                                    safeFireTouch(rightHand, rootPart, 1)
                                    safeFireTouch(leftHand, rootPart, 1)
                                    safeFireTouch(rightHand, rootPart, 0)
                                    safeFireTouch(leftHand, rootPart, 0)
                                end
                            end
                        end
                    end
                end

                task.wait(0.1)
            end

            goodKarmaRunning = false
        end)
    end
end)

--=====================================================
-- AUTO KARMA MALVADO
--=====================================================
Killer:AddSwitch("Auto Karma Malvado", function(bool)
    autoBadKarma = bool

    if bool and not badKarmaRunning then
        badKarmaRunning = true

        task.spawn(function()
            while autoBadKarma do
                local playerChar = LocalPlayer.Character
                local rightHand = playerChar and playerChar:FindFirstChild("RightHand")
                local leftHand = playerChar and playerChar:FindFirstChild("LeftHand")

                if playerChar and rightHand and leftHand then
                    for _, target in ipairs(Players:GetPlayers()) do
                        if target ~= LocalPlayer then
                            local evilKarma = target:FindFirstChild("evilKarma")
                            local goodKarma = target:FindFirstChild("goodKarma")

                            if
                                evilKarma
                                and goodKarma
                                and evilKarma:IsA("IntValue")
                                and goodKarma:IsA("IntValue")
                                and goodKarma.Value > evilKarma.Value
                            then
                                local rootPart = target.Character and target.Character:FindFirstChild("HumanoidRootPart")

                                if rootPart then
                                    safeFireTouch(rightHand, rootPart, 1)
                                    safeFireTouch(leftHand, rootPart, 1)
                                    safeFireTouch(rightHand, rootPart, 0)
                                    safeFireTouch(leftHand, rootPart, 0)
                                end
                            end
                        end
                    end
                end

                task.wait(0.1)
            end

            badKarmaRunning = false
        end)
    end
end)

--=====================================================
-- FRIEND WHITELIST
--=====================================================
local friendWhitelistActive = false
local friendWhitelistConnection = nil

Killer:AddSwitch("Auto Lista Blanca de Amigos", function(state)
    friendWhitelistActive = state

    if state then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and LocalPlayer:IsFriendsWith(player.UserId) then
                playerWhitelist[player.Name] = true
            end
        end

        if not friendWhitelistConnection then
            friendWhitelistConnection = Players.PlayerAdded:Connect(function(player)
                if friendWhitelistActive and player ~= LocalPlayer and LocalPlayer:IsFriendsWith(player.UserId) then
                    playerWhitelist[player.Name] = true
                end
            end)
        end
    else
        if friendWhitelistConnection then
            pcall(function()
                friendWhitelistConnection:Disconnect()
            end)
            friendWhitelistConnection = nil
        end

        for name in pairs(playerWhitelist) do
            local friend = Players:FindFirstChild(name)
            if friend and LocalPlayer:IsFriendsWith(friend.UserId) then
                playerWhitelist[name] = nil
            end
        end
    end
end)

Killer:AddTextBox("Lista Blanca", function(text)
    local target = Players:FindFirstChild(text)
    if target then
        playerWhitelist[target.Name] = true
    end
end)

Killer:AddTextBox("Lista no Blanca", function(text)
    local target = Players:FindFirstChild(text)
    if target then
        playerWhitelist[target.Name] = nil
    end
end)

--=====================================================
-- AUTO KILL
--=====================================================
Killer:AddSwitch("Auto Kill", function(bool)
    autoKill = bool

    if bool and not autoKillRunning then
        autoKillRunning = true

        task.spawn(function()
            while autoKill do
                local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                local rightHand = character:FindFirstChild("RightHand")
                local leftHand = character:FindFirstChild("LeftHand")

                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and not character:FindFirstChild("Punch") then
                    pcall(function()
                        punch.Parent = character
                    end)
                end

                if rightHand and leftHand then
                    for _, target in ipairs(Players:GetPlayers()) do
                        if target ~= LocalPlayer and not playerWhitelist[target.Name] then
                            local targetChar = target.Character
                            local rootPart = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

                            if rootPart then
                                safeFireTouch(rightHand, rootPart, 1)
                                safeFireTouch(leftHand, rootPart, 1)
                                safeFireTouch(rightHand, rootPart, 0)
                                safeFireTouch(leftHand, rootPart, 0)
                            end
                        end
                    end
                end

                task.wait(0.1)
            end

            autoKillRunning = false
        end)
    end
end)

--=====================================================
-- TARGET KILL DROPDOWN
--=====================================================
local targetDropdownItems = {}
local selectedTarget = nil

local targetDropdown = Killer:AddDropdown("Seleccionar Objetivo", function(displayName)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.DisplayName == displayName then
            if not table.find(targetPlayerNames, player.Name) then
                table.insert(targetPlayerNames, player.Name)
            end

            selectedTarget = player.Name
            break
        end
    end
end)

Killer:AddButton("Remover Objetivo Seleccionado", function()
    if selectedTarget then
        for i, v in ipairs(targetPlayerNames) do
            if v == selectedTarget then
                table.remove(targetPlayerNames, i)
                break
            end
        end

        selectedTarget = nil
    end
end)

local function refreshTargetDropdown()
    pcall(function()
        targetDropdown:Clear()
    end)

    targetDropdownItems = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            pcall(function()
                targetDropdown:Add(player.DisplayName)
            end)

            targetDropdownItems[player.Name] = player.DisplayName
        end
    end
end

refreshTargetDropdown()

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        task.wait(0.25)
        refreshTargetDropdown()
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if targetDropdownItems[player.Name] then
        targetDropdownItems[player.Name] = nil

        for i = #targetPlayerNames, 1, -1 do
            if targetPlayerNames[i] == player.Name then
                table.remove(targetPlayerNames, i)
            end
        end

        task.wait(0.25)
        refreshTargetDropdown()
    end
end)

Killer:AddSwitch("Iniciar Kill al Objetivo", function(state)
    killTarget = state

    if state and not killTargetRunning then
        killTargetRunning = true

        task.spawn(function()
            while killTarget do
                local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and not character:FindFirstChild("Punch") then
                    pcall(function()
                        punch.Parent = character
                    end)
                end

                local rightHand = character:FindFirstChild("RightHand")
                local leftHand = character:FindFirstChild("LeftHand")

                if rightHand and leftHand then
                    for _, name in ipairs(targetPlayerNames) do
                        local target = Players:FindFirstChild(name)

                        if target and target ~= LocalPlayer and target.Character then
                            local rootPart = target.Character:FindFirstChild("HumanoidRootPart")
                            local humanoid = target.Character:FindFirstChild("Humanoid")

                            if rootPart and humanoid and humanoid.Health > 0 then
                                safeFireTouch(rightHand, rootPart, 1)
                                safeFireTouch(leftHand, rootPart, 1)
                                safeFireTouch(rightHand, rootPart, 0)
                                safeFireTouch(leftHand, rootPart, 0)
                            end
                        end
                    end
                end

                task.wait(0.1)
            end

            killTargetRunning = false
        end)
    end
end)

--=====================================================
-- SPY
--=====================================================
local spyTargetDropdownItems = {}
local targetPlayerName = nil

local spyTargetDropdown = Killer:AddDropdown("Seleccionar para Espectear objetivo", function(displayName)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.DisplayName == displayName then
            targetPlayerName = player.Name
            break
        end
    end
end)

local function refreshSpyDropdown()
    pcall(function()
        spyTargetDropdown:Clear()
    end)

    spyTargetDropdownItems = {}

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            pcall(function()
                spyTargetDropdown:Add(player.DisplayName)
            end)

            spyTargetDropdownItems[player.Name] = player.DisplayName
        end
    end
end

refreshSpyDropdown()

Players.PlayerAdded:Connect(function()
    task.wait(0.25)
    refreshSpyDropdown()
end)

Players.PlayerRemoving:Connect(function(player)
    if spyTargetDropdownItems[player.Name] then
        spyTargetDropdownItems[player.Name] = nil
        task.wait(0.25)
        refreshSpyDropdown()
    end
end)

Killer:AddSwitch("Espectear Jugador", function(bool)
    spying = bool

    if not spying then
        pcall(function()
            local cam = workspace.CurrentCamera
            cam.CameraSubject = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") or LocalPlayer
        end)

        return
    end

    task.spawn(function()
        while spying do
            local target = Players:FindFirstChild(targetPlayerName)

            if target and target ~= LocalPlayer then
                local humanoid = target.Character and target.Character:FindFirstChild("Humanoid")

                if humanoid then
                    pcall(function()
                        workspace.CurrentCamera.CameraSubject = humanoid
                    end)
                end
            end

            task.wait(0.1)
        end
    end)
end)

--=====================================================
-- REMOVE PUNCH ANIMATION FIX
--=====================================================
local blockedAnimations = {
    ["rbxassetid://3638729053"] = true,
    ["rbxassetid://3638767427"] = true,
}

local punchAnimConnections = {}

local function isBlockedTrack(track)
    if not track or not track.Animation then
        return false
    end

    local animId = track.Animation.AnimationId
    local animName = track.Name:lower()

    return blockedAnimations[animId]
        or animName:find("punch")
        or animName:find("attack")
        or animName:find("right")
end

local function stopBlockedTracks(humanoid)
    if not humanoid then return end

    for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do
        if isBlockedTrack(track) then
            pcall(function()
                track:Stop(0)
            end)
        end
    end
end

local function disconnectPunchAnim()
    for _, conn in pairs(punchAnimConnections) do
        pcall(function()
            conn:Disconnect()
        end)
    end

    punchAnimConnections = {}
end

local function processToolForPunch(tool)
    if not tool or not tool:IsA("Tool") then return end
    if tool:GetAttribute("ActivatedOverrideFixed") then return end

    tool:SetAttribute("ActivatedOverrideFixed", true)

    table.insert(punchAnimConnections, tool.Activated:Connect(function()
        task.wait(0.05)

        local char = LocalPlayer.Character
        if char then
            stopBlockedTracks(char:FindFirstChild("Humanoid"))
        end
    end))
end

Killer:AddButton("Remover Animacion de Puños (FIX)", function()
    disconnectPunchAnim()

    local char = LocalPlayer.Character

    if char then
        local humanoid = char:FindFirstChild("Humanoid")

        if humanoid then
            stopBlockedTracks(humanoid)

            table.insert(punchAnimConnections, humanoid.AnimationPlayed:Connect(function(track)
                if isBlockedTrack(track) then
                    pcall(function()
                        track:Stop(0)
                    end)
                end
            end))
        end

        for _, tool in pairs(char:GetChildren()) do
            processToolForPunch(tool)
        end

        table.insert(punchAnimConnections, char.ChildAdded:Connect(processToolForPunch))
    end

    local backpack = LocalPlayer:FindFirstChild("Backpack")

    if backpack then
        for _, tool in pairs(backpack:GetChildren()) do
            processToolForPunch(tool)
        end

        table.insert(punchAnimConnections, backpack.ChildAdded:Connect(processToolForPunch))
    end

    table.insert(punchAnimConnections, LocalPlayer.CharacterAdded:Connect(function(newChar)
        task.wait(0.5)

        local humanoid = newChar:FindFirstChild("Humanoid")

        if humanoid then
            stopBlockedTracks(humanoid)

            table.insert(punchAnimConnections, humanoid.AnimationPlayed:Connect(function(track)
                if isBlockedTrack(track) then
                    pcall(function()
                        track:Stop(0)
                    end)
                end
            end))
        end

        table.insert(punchAnimConnections, newChar.ChildAdded:Connect(processToolForPunch))
    end))

    local lastCheck = 0

    table.insert(punchAnimConnections, RunService.Heartbeat:Connect(function(dt)
        lastCheck = lastCheck + dt

        if lastCheck >= 0.25 then
            lastCheck = 0

            local c = LocalPlayer.Character
            if c then
                stopBlockedTracks(c:FindFirstChild("Humanoid"))
            end
        end
    end))

    safeNotify("Punch Anim", "Animasi punch diblokir.")
end)

Killer:AddButton("Reactivar Animacion de Puño (FIX)", function()
    disconnectPunchAnim()
    safeNotify("Punch Anim", "Animasi punch dikembalikan.")
end)

--=====================================================
-- AUTO EQUIP PUNCH
--=====================================================
Killer:AddSwitch("Auto Equipar Puños", function(state)
    autoEquipPunch = state

    if state and not autoEquipPunchRunning then
        autoEquipPunchRunning = true

        task.spawn(function()
            while autoEquipPunch do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and character then
                    pcall(function()
                        punch.Parent = character
                    end)
                end

                task.wait(0.1)
            end

            autoEquipPunchRunning = false
        end)
    end
end)

--=====================================================
-- AUTO PUNCH NO ANIM
--=====================================================
Killer:AddSwitch("Golpe automático [sin animación]", function(state)
    autoPunchNoAnim = state

    if state and not autoPunchNoAnimRunning then
        autoPunchNoAnimRunning = true

        task.spawn(function()
            while autoPunchNoAnim do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character

                local punch = (backpack and backpack:FindFirstChild("Punch")) or (character and character:FindFirstChild("Punch"))

                if punch then
                    if punch.Parent ~= character then
                        pcall(function()
                            punch.Parent = character
                        end)
                    end

                    local muscleEvent = getMuscleEvent()
                    safeFireServer(muscleEvent, "punch", "rightHand")
                    safeFireServer(muscleEvent, "punch", "leftHand")
                else
                    autoPunchNoAnim = false
                end

                task.wait(0.05)
            end

            autoPunchNoAnimRunning = false
        end)
    end
end)

--=====================================================
-- AUTO PUÑOS
--=====================================================
GENV.OmegadezzAutoPunchActive = false
local autoFistsRunning = false

Killer:AddSwitch("Auto Puños", function(state)
    GENV.OmegadezzAutoPunchActive = state

    if state and not autoFistsRunning then
        autoFistsRunning = true

        task.spawn(function()
            while GENV.OmegadezzAutoPunchActive do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and character then
                    pcall(function()
                        punch.Parent = character
                    end)

                    if punch:FindFirstChild("attackTime") then
                        pcall(function()
                            punch.attackTime.Value = 0
                        end)
                    end
                end

                task.wait(0.1)
            end

            autoFistsRunning = false
        end)

        task.spawn(function()
            while GENV.OmegadezzAutoPunchActive do
                local character = LocalPlayer.Character
                local punch = character and character:FindFirstChild("Punch")

                if punch then
                    pcall(function()
                        punch:Activate()
                    end)
                end

                task.wait(0.1)
            end
        end)
    else
        local character = LocalPlayer.Character
        local punch = character and character:FindFirstChild("Punch")
        local backpack = LocalPlayer:FindFirstChild("Backpack")

        if punch and backpack then
            pcall(function()
                punch.Parent = backpack
            end)
        end
    end
end)

--=====================================================
-- PUÑOS RAPIDOS
--=====================================================
GENV.OmegadezzFastPunchActive = false
local fastPunchRunning = false

Killer:AddSwitch("Puños Rapidos", function(state)
    GENV.OmegadezzFastPunchActive = state

    if state and not fastPunchRunning then
        fastPunchRunning = true

        task.spawn(function()
            while GENV.OmegadezzFastPunchActive do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character
                local punch = backpack and backpack:FindFirstChild("Punch")

                if punch and character then
                    pcall(function()
                        punch.Parent = character
                    end)

                    if punch:FindFirstChild("attackTime") then
                        pcall(function()
                            punch.attackTime.Value = 0
                        end)
                    end
                end

                task.wait(0.05)
            end

            fastPunchRunning = false
        end)

        task.spawn(function()
            while GENV.OmegadezzFastPunchActive do
                local character = LocalPlayer.Character
                local punch = character and character:FindFirstChild("Punch")

                if punch then
                    pcall(function()
                        punch:Activate()
                    end)
                end

                task.wait(0.05)
            end
        end)
    else
        local character = LocalPlayer.Character
        local punch = character and character:FindFirstChild("Punch")
        local backpack = LocalPlayer:FindFirstChild("Backpack")

        if punch and backpack then
            pcall(function()
                punch.Parent = backpack
            end)
        end
    end
end)

--=====================================================
-- MODO DIOS
--=====================================================
local godModeToggle = false
local godModeRunning = false

Killer:AddSwitch("Modo Dios", function(state)
    godModeToggle = state

    if state and not godModeRunning then
        godModeRunning = true

        task.spawn(function()
            while godModeToggle do
                safeFireServer(getRemote("brawlEvent"), "joinBrawl")
                task.wait(0.2)
            end

            godModeRunning = false
        end)
    end
end)

--=====================================================
-- FOLLOW SYSTEM
--=====================================================
local following = false
local followTarget = nil

local function followPlayer(targetPlayer)
    local myChar = LocalPlayer.Character
    local targetChar = targetPlayer.Character

    if not (myChar and targetChar) then return end

    local myHRP = myChar:FindFirstChild("HumanoidRootPart")
    local targetHRP = targetChar:FindFirstChild("HumanoidRootPart")

    if myHRP and targetHRP then
        local followPos = targetHRP.Position - (targetHRP.CFrame.LookVector * 3)

        pcall(function()
            myHRP.CFrame = CFrame.new(followPos, targetHRP.Position)
        end)
    end
end

local followDropdown = Killer:AddDropdown("Teletransportarse al Jugador", function(selectedDisplayName)
    if selectedDisplayName and selectedDisplayName ~= "" then
        local target = nil

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.DisplayName == selectedDisplayName then
                target = plr
                break
            end
        end

        if target then
            followTarget = target.Name
            following = true
            followPlayer(target)
            safeNotify("Follow", "Following: " .. target.Name)
        end
    end
end)

local function refreshFollowDropdown()
    pcall(function()
        followDropdown:Clear()
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(function()
                followDropdown:Add(plr.DisplayName)
            end)
        end
    end
end

refreshFollowDropdown()

Players.PlayerAdded:Connect(function()
    task.wait(0.25)
    refreshFollowDropdown()
end)

Players.PlayerRemoving:Connect(function(player)
    if followTarget == player.Name then
        followTarget = nil
        following = false
    end

    task.wait(0.25)
    refreshFollowDropdown()
end)

Killer:AddButton("Dejar de Seguir", function()
    following = false
    followTarget = nil
    safeNotify("Follow", "Stopped following")
end)

task.spawn(function()
    while task.wait(0.1) do
        if following and followTarget then
            local target = Players:FindFirstChild(followTarget)

            if target then
                followPlayer(target)
            else
                following = false
                followTarget = nil
            end
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)

    if following and followTarget then
        local target = Players:FindFirstChild(followTarget)

        if target then
            followPlayer(target)
        end
    end
end)

--=====================================================
-- AUTO PISOTON
--=====================================================
local godDamageActive = false
local autoStompRunning = false

Killer:AddSwitch("Auto Pisoton", function(state)
    godDamageActive = state

    if state and not autoStompRunning then
        autoStompRunning = true

        task.spawn(function()
            while godDamageActive do
                local backpack = LocalPlayer:FindFirstChild("Backpack")
                local character = LocalPlayer.Character

                local groundSlam = (backpack and backpack:FindFirstChild("Ground Slam")) or (character and character:FindFirstChild("Ground Slam"))

                if groundSlam then
                    if groundSlam.Parent == backpack and character then
                        pcall(function()
                            groundSlam.Parent = character
                        end)
                    end

                    if groundSlam:FindFirstChild("attackTime") then
                        pcall(function()
                            groundSlam.attackTime.Value = 0
                        end)
                    end

                    safeFireServer(getMuscleEvent(), "slam")

                    pcall(function()
                        groundSlam:Activate()
                    end)
                end

                task.wait(0.1)
            end

            autoStompRunning = false
        end)
    end
end)

--=====================================================
-- CONGELAR EL AGUA AMAN
--=====================================================
Killer:AddButton("Congelar el Agua (FIX)", function()
    if workspace:FindFirstChild("OmegadezzWaterFloor") then
        safeNotify("Water Floor", "Sudah aktif.")
        return
    end

    local part = Instance.new("Part")
    part.Name = "OmegadezzWaterFloor"
    part.Size = Vector3.new(100000, 1, 100000)
    part.CFrame = CFrame.new(0, -9.5, 0)
    part.Anchored = true
    part.CanCollide = true
    part.Transparency = 1
    part.Material = Enum.Material.Ice
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = workspace

    safeNotify("Water Floor", "Lantai air dibuat.")
end)

--=====================================================
-- RESET TAMAÑO
--=====================================================
Killer:AddButton("Reset Tamaño", function()
    safeInvokeServer(getRemote("changeSpeedSizeRemote"), "changeSize", 1)
    safeNotify("Tamaño", "Ukuran direset ke 1.")
end)

--=====================================================
-- GOLPE MUERTO DISABLED
--=====================================================
Killer:AddButton("Activar Golpe Muerto (DISABLED)", function()
    safeNotify("Info", "Fitur eksternal dimatikan untuk keamanan.")
end)

--=====================================================
-- TIME DROPDOWN
--=====================================================
local timeOptions = {
    "Morning",
    "Noon",
    "Afternoon",
    "Sunset",
    "Night",
    "Midnight",
    "Dawn",
    "Early Morning",
}

local timeDropdown = Killer:AddDropdown("Cambiar de Hora", function(selection)
    Lighting.Brightness = 2
    Lighting.FogEnd = 100000
    Lighting.Ambient = Color3.fromRGB(127, 127, 127)

    if selection == "Morning" then
        Lighting.ClockTime = 6
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(200, 200, 255)
    elseif selection == "Noon" then
        Lighting.ClockTime = 12
        Lighting.Brightness = 3
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
    elseif selection == "Afternoon" then
        Lighting.ClockTime = 16
        Lighting.Brightness = 2.5
        Lighting.Ambient = Color3.fromRGB(255, 220, 180)
    elseif selection == "Sunset" then
        Lighting.ClockTime = 18
        Lighting.Brightness = 2
        Lighting.Ambient = Color3.fromRGB(255, 150, 100)
        Lighting.FogEnd = 500
    elseif selection == "Night" then
        Lighting.ClockTime = 20
        Lighting.Brightness = 1.5
        Lighting.Ambient = Color3.fromRGB(100, 100, 150)
        Lighting.FogEnd = 800
    elseif selection == "Midnight" then
        Lighting.ClockTime = 0
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(50, 50, 100)
        Lighting.FogEnd = 400
    elseif selection == "Dawn" then
        Lighting.ClockTime = 4
        Lighting.Brightness = 1.8
        Lighting.Ambient = Color3.fromRGB(180, 180, 220)
    elseif selection == "Early Morning" then
        Lighting.ClockTime = 2
        Lighting.Brightness = 1.2
        Lighting.Ambient = Color3.fromRGB(100, 120, 180)
    end
end)

for _, option in ipairs(timeOptions) do
    timeDropdown:Add(option)
end

--=====================================================
-- TAB: TELEPORT
--=====================================================
local teleport = window:AddTab("TELEPORT")

local function addTeleportButton(name, cf)
    teleport:AddButton(name, function()
        teleportToCFrame(cf)

        safeNotify("Teletransporte", "Teleported to " .. name, 3)
    end)
end

addTeleportButton("Spawn", CFrame.new(2, 8, 115))
addTeleportButton("Secret Area", CFrame.new(1947, 2, 6191))
addTeleportButton("Tiny Island", CFrame.new(-34, 7, 1903))
addTeleportButton("Frozen Island", CFrame.new(-2600.00244, 3.67686558, -403.884369))
addTeleportButton("Mythical Island", CFrame.new(2255, 7, 1071))
addTeleportButton("Hell Island", CFrame.new(-6768, 7, -1287))
addTeleportButton("Legend Island", CFrame.new(4604, 991, -3887))
addTeleportButton("Muscle King Island", CFrame.new(-8646, 17, -5738))
addTeleportButton("Jungle Island", CFrame.new(-8659, 6, 2384))
addTeleportButton("Brawl Lava", CFrame.new(4471, 119, -8836))
addTeleportButton("Brawl Desert", CFrame.new(960, 17, -7398))
addTeleportButton("Brawl Regular", CFrame.new(-1849, 20, -6335))

--=====================================================
-- TAB: CALCULATOR
--=====================================================
local Calculadora = window:AddTab("CALCULATOR", Color3.fromRGB(200, 100, 100))

local baseStrength = 0
local resultadoLabelsDamage = {}

local FolderDamage = Calculadora:AddFolder("Calculadora de Daño con Paquete")

FolderDamage:AddTextBox("Base de Fuerza (ej: 1.27Qa, T, B)", function(text)
    local unidades = {
        ["T"] = 1e12,
        ["Q"] = 1e15,
        ["B"] = 1e9,
    }

    text = text:upper()

    for u, m in pairs(unidades) do
        if text:find(u) then
            local num = tonumber(text:match("(%d+%.?%d*)"))

            if num then
                baseStrength = num * m
                return
            end
        end
    end

    baseStrength = tonumber(text:match("(%d+%.?%d*)")) or 0
end)

local mensajeLabelDamage = FolderDamage:AddLabel("")

for i = 1, 8 do
    resultadoLabelsDamage[i] = FolderDamage:AddLabel(string.format("%d pack(s): -", i))
end

FolderDamage:AddButton("Calcular Daño", function()
    if baseStrength <= 0 then
        mensajeLabelDamage.Text = "Enter a valid value."

        for i = 1, 8 do
            resultadoLabelsDamage[i].Text = string.format("%d pack(s): -", i)
        end

        return
    end

    mensajeLabelDamage.Text = ""

    local danoAjustado = baseStrength * 0.10
    local incremento = 0.335

    for pack = 1, 8 do
        local mult = 1 + (pack * incremento)
        local valor = danoAjustado * mult

        local disp

        if valor >= 1e15 then
            disp = string.format("%.3f Qa", valor / 1e15)
        elseif valor >= 1e12 then
            disp = string.format("%.2f T", valor / 1e12)
        elseif valor >= 1e9 then
            disp = string.format("%.2f B", valor / 1e9)
        else
            disp = tostring(math.floor(valor))
        end

        resultadoLabelsDamage[pack].Text = string.format("%d pack(s): %s", pack, disp)
    end
end)

local baseDurabilidad = 0
local resultadoLabelsDurabilidad = {}

local FolderDurabilidad = Calculadora:AddFolder("Calculadora de Durabilidad con Paquete")

FolderDurabilidad:AddTextBox("Base de Durabilidad (ej: 1.27Qa, T, B)", function(text)
    local unidades = {
        ["T"] = 1e12,
        ["Q"] = 1e15,
        ["B"] = 1e9,
    }

    text = text:upper()

    for u, m in pairs(unidades) do
        if text:find(u) then
            local num = tonumber(text:match("(%d+%.?%d*)"))

            if num then
                baseDurabilidad = num * m
                return
            end
        end
    end

    baseDurabilidad = tonumber(text:match("(%d+%.?%d*)")) or 0
end)

local mensajeLabelDurabilidad = FolderDurabilidad:AddLabel("")

for i = 1, 8 do
    resultadoLabelsDurabilidad[i] = FolderDurabilidad:AddLabel(string.format("%d pack(s): -", i))
end

FolderDurabilidad:AddButton("Calcular Durabilidad", function()
    if baseDurabilidad <= 0 then
        mensajeLabelDurabilidad.Text = "Enter a valid value."

        for i = 1, 8 do
            resultadoLabelsDurabilidad[i].Text = string.format("%d pack(s): -", i)
        end

        return
    end

    mensajeLabelDurabilidad.Text = ""

    local incremento = 0.335
    local adicional = 1.5

    for pack = 1, 8 do
        local mult = 1 + (pack * incremento)
        local valor = baseDurabilidad * mult * adicional

        local disp

        if valor >= 1e15 then
            disp = string.format("%.3f Qa", valor / 1e15)
        elseif valor >= 1e12 then
            disp = string.format("%.2f T", valor / 1e12)
        elseif valor >= 1e9 then
            disp = string.format("%.2f B", valor / 1e9)
        else
            disp = tostring(math.floor(valor))
        end

        resultadoLabelsDurabilidad[pack].Text = string.format("%d pack(s): %s", pack, disp)
    end
end)

--=====================================================
-- TAB: CALCULATE STATS
--=====================================================
local features = window:AddTab("CALCULATE STATS")
features:Show()

local leaderstats = LocalPlayer:WaitForChild("leaderstats", 10)
local strengthStat = leaderstats and leaderstats:WaitForChild("Strength", 10)
local durabilityStat = LocalPlayer:WaitForChild("Durability", 10)

local stopwatchLabel = features:AddLabel("Tiempo de Repetición Rápido: 0d 0h 0m 0s")
stopwatchLabel.TextSize = 20

local projectedStrengthLabel = features:AddLabel("Tasa de Fuerza: 0 /Hora | 0 /Dia | 0 /Semana | 0 /Mes")
projectedStrengthLabel.TextSize = 20

local projectedDurabilityLabel = features:AddLabel("Taza de Durabilidad: 0 /Hora | 0 /Dia | 0 /Semana | 0 /Mes")
projectedDurabilityLabel.TextSize = 20

features:AddLabel("").TextSize = 10

local statsLabel = features:AddLabel("Estadisticas:")
statsLabel.TextSize = 24

local strengthLabel = features:AddLabel("Fuerza: 0 | Ganada: 0")
strengthLabel.TextSize = 20

local durabilityLabel = features:AddLabel("Durabilidad: 0 | Ganada: 0")
durabilityLabel.TextSize = 20

local calculateStartTime = os.clock()
local initialStrength = strengthStat and strengthStat.Value or 0
local initialDurability = durabilityStat and durabilityStat.Value or 0

local strengthHistory = {}
local durabilityHistory = {}
local calculationInterval = 10

task.spawn(function()
    local lastCalcTime = os.clock()

    while true do
        local currentTime = os.clock()

        local currentStrength = strengthStat and strengthStat.Value or 0
        local currentDurability = durabilityStat and durabilityStat.Value or 0

        local elapsedTime = currentTime - calculateStartTime

        local days = math.floor(elapsedTime / 86400)
        local hours = math.floor((elapsedTime % 86400) / 3600)
        local minutes = math.floor((elapsedTime % 3600) / 60)
        local seconds = math.floor(elapsedTime % 60)

        stopwatchLabel.Text = string.format("Fast Rep Time: %dd %dh %dm %ds", days, hours, minutes, seconds)

        local sessionStrengthDelta = currentStrength - initialStrength
        local sessionDurabilityDelta = currentDurability - initialDurability

        strengthLabel.Text = "Strength: " .. formatNumberShort(currentStrength) .. " | Gained: " .. formatNumberShort(sessionStrengthDelta)
        durabilityLabel.Text = "Durability: " .. formatNumberShort(currentDurability) .. " | Gained: " .. formatNumberShort(sessionDurabilityDelta)

        table.insert(strengthHistory, {time = currentTime, value = currentStrength})
        table.insert(durabilityHistory, {time = currentTime, value = currentDurability})

        while #strengthHistory > 0 and currentTime - strengthHistory[1].time > calculationInterval do
            table.remove(strengthHistory, 1)
        end

        while #durabilityHistory > 0 and currentTime - durabilityHistory[1].time > calculationInterval do
            table.remove(durabilityHistory, 1)
        end

        if currentTime - lastCalcTime >= calculationInterval then
            lastCalcTime = currentTime

            if #strengthHistory >= 2 then
                local strengthDelta = strengthHistory[#strengthHistory].value - strengthHistory[1].value
                local strengthPerSecond = strengthDelta / calculationInterval

                local strengthPerHour = math.floor(strengthPerSecond * 3600)
                local strengthPerDay = math.floor(strengthPerSecond * 86400)
                local strengthPerWeek = math.floor(strengthPerSecond * 604800)
                local strengthPerMonth = math.floor(strengthPerSecond * 2592000)

                projectedStrengthLabel.Text = "Strength Rate: "
                    .. formatNumberShort(strengthPerHour) .. "/Hour | "
                    .. formatNumberShort(strengthPerDay) .. "/Day | "
                    .. formatNumberShort(strengthPerWeek) .. "/Week | "
                    .. formatNumberShort(strengthPerMonth) .. "/Month"
            end

            if #durabilityHistory >= 2 then
                local durabilityDelta = durabilityHistory[#durabilityHistory].value - durabilityHistory[1].value
                local durabilityPerSecond = durabilityDelta / calculationInterval

                local durabilityPerHour = math.floor(durabilityPerSecond * 3600)
                local durabilityPerDay = math.floor(durabilityPerSecond * 86400)
                local durabilityPerWeek = math.floor(durabilityPerSecond * 604800)
                local durabilityPerMonth = math.floor(durabilityPerSecond * 2592000)

                projectedDurabilityLabel.Text = "Durability Rate: "
                    .. formatNumberShort(durabilityPerHour) .. "/Hour | "
                    .. formatNumberShort(durabilityPerDay) .. "/Day | "
                    .. formatNumberShort(durabilityPerWeek) .. "/Week | "
                    .. formatNumberShort(durabilityPerMonth) .. "/Month"
            end
        end

        task.wait(0.05)
    end
end)

--=====================================================
-- TAB: TIENDAS
--=====================================================
local pets = window:AddTab("TIENDAS")
pets:Show()

local crystalData = {
    ["Blue Crystal"] = {
        {name = "Blue Birdie", rarity = "Basic"},
        {name = "Orange Hedgehog", rarity = "Basic"},
        {name = "Blue Aura", rarity = "Basic"},
        {name = "Red Kitty", rarity = "Basic"},
        {name = "Dark Vampy", rarity = "Advanced"},
        {name = "Blue Bunny", rarity = "Basic"},
        {name = "Red Aura", rarity = "Basic"},
        {name = "Green Aura", rarity = "Basic"},
        {name = "Purple Aura", rarity = "Basic"},
        {name = "Yellow Aura", rarity = "Basic"},
    },
    ["Green Crystal"] = {
        {name = "Silver Dog", rarity = "Basic"},
        {name = "Green Aura", rarity = "Advanced"},
        {name = "Dark Golem", rarity = "Advanced"},
        {name = "Green Butterfly", rarity = "Advanced"},
        {name = "Crimson Falcon", rarity = "Rare"},
        {name = "Red Aura", rarity = "Basic"},
        {name = "Blue Aura", rarity = "Basic"},
        {name = "Purple Aura", rarity = "Basic"},
        {name = "Yellow Aura", rarity = "Basic"},
    },
    ["Frost Crystal"] = {
        {name = "Yellow Butterfly", rarity = "Advanced"},
        {name = "Purple Dragon", rarity = "Rare"},
        {name = "Blue Pheonix", rarity = "Epic"},
        {name = "Orange Pegasus", rarity = "Rare"},
        {name = "Lightning", rarity = "Rare"},
        {name = "Electro", rarity = "Advanced"},
    },
    ["Mythical Crystal"] = {
        {name = "Purple Falcon", rarity = "Rare"},
        {name = "Red Dragon", rarity = "Rare"},
        {name = "Blue Firecaster", rarity = "Epic"},
        {name = "Golden Pheonix", rarity = "Epic"},
        {name = "Power Lightning", rarity = "Rare"},
        {name = "Dark Lightning", rarity = "Epic"},
    },
    ["Inferno Crystal"] = {
        {name = "Red Firecaster", rarity = "Epic"},
        {name = "Infernal Dragon", rarity = "Unique"},
        {name = "White Pegasus", rarity = "Rare"},
        {name = "Golden Pheonix", rarity = "Epic"},
        {name = "Inferno", rarity = "Epic"},
        {name = "Dark Storm", rarity = "Unique"},
    },
    ["Legends Crystal"] = {
        {name = "Ultra Birdie", rarity = "Unique"},
        {name = "Magic Butterfly", rarity = "Unique"},
        {name = "Green Firecaster", rarity = "Epic"},
        {name = "White Pheonix", rarity = "Epic"},
        {name = "Supernova", rarity = "Epic"},
        {name = "Purple Nova", rarity = "Unique"},
    },
    ["Muscle Elite Crystal"] = {
        {name = "Frostwave Legends Penguin", rarity = "Rare"},
        {name = "Phantom Genesis Dragon", rarity = "Rare"},
        {name = "Dark Legends Manticore", rarity = "Epic"},
        {name = "Ultimate Supernova Pegasus", rarity = "Epic"},
        {name = "Aether Spirit Bunny", rarity = "Unique"},
        {name = "Cybernetic Showdown Dragon", rarity = "Unique"},
    },
    ["Galaxy Oracle Crystal"] = {
        {name = "Eternal Strike Leviathan", rarity = "Rare"},
        {name = "Lightning Strike Phantom", rarity = "Epic"},
        {name = "Darkstar Hunter", rarity = "Unique"},
        {name = "Muscle King", rarity = "Unique"},
        {name = "Azure Tundra", rarity = "Epic"},
        {name = "Ultra Inferno", rarity = "Rare"},
    },
    ["Jungle Crystal"] = {
        {name = "Entropic Blast", rarity = "Unique"},
        {name = "Muscle Sensei", rarity = "Unique"},
        {name = "Grand Supernova", rarity = "Epic"},
        {name = "Neon Guardian", rarity = "Unique"},
        {name = "Eternal Megastrike", rarity = "Unique"},
        {name = "Golden Viking", rarity = "Epic"},
        {name = "Astral Electro", rarity = "Epic"},
        {name = "Dark Electro", rarity = "Epic"},
        {name = "Enchanted Mirage", rarity = "Epic"},
        {name = "Ultra Mirage", rarity = "Unique"},
        {name = "Unstable Mirage", rarity = "Unique"},
    },
}

local function getAllPetsAndAuras()
    local allPets = {}
    local allAuras = {}

    for crystalName, petList in pairs(crystalData) do
        for _, pet in ipairs(petList) do
            if string.find(pet.name, "Aura") then
                if not allAuras[pet.name] then
                    allAuras[pet.name] = {name = pet.name, rarity = pet.rarity, crystal = crystalName}
                end
            else
                if not allPets[pet.name] then
                    allPets[pet.name] = {name = pet.name, rarity = pet.rarity, crystal = crystalName}
                end
            end
        end
    end

    return allPets, allAuras
end

local function findCrystalForItem(itemName)
    for crystalName, petList in pairs(crystalData) do
        for _, pet in ipairs(petList) do
            if pet.name == itemName then
                return crystalName
            end
        end
    end

    return nil
end

local selectedPet = ""
local selectedAura = ""

local allPets, allAuras = getAllPetsAndAuras()

pets:AddLabel("Comprar PET y AURAS")

local petDropdownShop = pets:AddDropdown("Seleccionar PET", function(text)
    selectedPet = text
    local crystal = findCrystalForItem(extractBaseName(text))
    safeWarn("Pet selected:", text, "Crystal:", crystal or "Unknown")
end)

petDropdownShop:Add("Blue Birdie (Basic)")
petDropdownShop:Add("Orange Hedgehog (Basic)")
petDropdownShop:Add("Red Kitty (Basic)")
petDropdownShop:Add("Blue Bunny (Basic)")
petDropdownShop:Add("Silver Dog (Basic)")
petDropdownShop:Add("Dark Vampy (Advanced)")
petDropdownShop:Add("Dark Golem (Advanced)")
petDropdownShop:Add("Green Butterfly (Advanced)")
petDropdownShop:Add("Yellow Butterfly (Advanced)")
petDropdownShop:Add("Crimson Falcon (Rare)")
petDropdownShop:Add("Purple Dragon (Rare)")
petDropdownShop:Add("Orange Pegasus (Rare)")
petDropdownShop:Add("Purple Falcon (Rare)")
petDropdownShop:Add("Red Dragon (Rare)")
petDropdownShop:Add("White Pegasus (Rare)")
petDropdownShop:Add("Frostwave Legends Penguin (Rare)")
petDropdownShop:Add("Phantom Genesis Dragon (Rare)")
petDropdownShop:Add("Eternal Strike Leviathan (Rare)")
petDropdownShop:Add("Blue Pheonix (Epic)")
petDropdownShop:Add("Blue Firecaster (Epic)")
petDropdownShop:Add("Golden Pheonix (Epic)")
petDropdownShop:Add("Red Firecaster (Epic)")
petDropdownShop:Add("Green Firecaster (Epic)")
petDropdownShop:Add("White Pheonix (Epic)")
petDropdownShop:Add("Dark Legends Manticore (Epic)")
petDropdownShop:Add("Ultimate Supernova Pegasus (Epic)")
petDropdownShop:Add("Lightning Strike Phantom (Epic)")
petDropdownShop:Add("Golden Viking (Epic)")
petDropdownShop:Add("Infernal Dragon (Unique)")
petDropdownShop:Add("Ultra Birdie (Unique)")
petDropdownShop:Add("Magic Butterfly (Unique)")
petDropdownShop:Add("Aether Spirit Bunny (Unique)")
petDropdownShop:Add("Cybernetic Showdown Dragon (Unique)")
petDropdownShop:Add("Darkstar Hunter (Unique)")
petDropdownShop:Add("Muscle Sensei (Unique)")
petDropdownShop:Add("Neon Guardian (Unique)")

local auraDropdownShop = pets:AddDropdown("Seleccionar AURA", function(text)
    selectedAura = text
    local crystal = findCrystalForItem(extractBaseName(text))
    safeWarn("Aura selected:", text, "Crystal:", crystal or "Unknown")
end)

auraDropdownShop:Add("Blue Aura (Basic)")
auraDropdownShop:Add("Green Aura (Basic)")
auraDropdownShop:Add("Purple Aura (Basic)")
auraDropdownShop:Add("Red Aura (Basic)")
auraDropdownShop:Add("Yellow Aura (Basic)")
auraDropdownShop:Add("Ultra Inferno (Rare)")
auraDropdownShop:Add("Azure Tundra (Epic)")
auraDropdownShop:Add("Grand Supernova (Epic)")
auraDropdownShop:Add("Muscle King (Unique)")
auraDropdownShop:Add("Entropic Blast (Unique)")
auraDropdownShop:Add("Eternal Megastrike (Unique)")

pets:AddLabel("Sistema para Comprar")

GENV.OmegadezzAutoBuyPet = false
local autoBuyPetRunning = false

pets:AddSwitch("Auto Comprar PETS", function(bool)
    GENV.OmegadezzAutoBuyPet = bool

    if bool and not autoBuyPetRunning then
        if selectedPet == "" then
            safeNotify("Pet Shop", "Pilih pet dulu.")
            return
        end

        local petName = extractBaseName(selectedPet)
        local crystal = findCrystalForItem(petName)

        if not crystal then
            safeNotify("Pet Shop", "Crystal tidak ditemukan: " .. petName)
            return
        end

        autoBuyPetRunning = true

        task.spawn(function()
            while GENV.OmegadezzAutoBuyPet and selectedPet ~= "" do
                local cPetShopFolder = ReplicatedStorage:FindFirstChild("cPetShopFolder")
                local cPetShopRemote = ReplicatedStorage:FindFirstChild("cPetShopRemote")

                if cPetShopFolder and cPetShopRemote then
                    local petToBuy = cPetShopFolder:FindFirstChild(petName)

                    if petToBuy then
                        safeInvokeServer(cPetShopRemote, petToBuy)
                        safeWarn("Bought pet:", petName)
                    end
                end

                task.wait(0.25)
            end

            autoBuyPetRunning = false
        end)
    end
end)

GENV.OmegadezzAutoBuyAura = false
local autoBuyAuraRunning = false

pets:AddSwitch("Auto Comprar AURA", function(bool)
    GENV.OmegadezzAutoBuyAura = bool

    if bool and not autoBuyAuraRunning then
        if selectedAura == "" then
            safeNotify("Aura Shop", "Pilih aura dulu.")
            return
        end

        local auraName = extractBaseName(selectedAura)
        local crystal = findCrystalForItem(auraName)

        if not crystal then
            safeNotify("Aura Shop", "Crystal tidak ditemukan: " .. auraName)
            return
        end

        autoBuyAuraRunning = true

        task.spawn(function()
            while GENV.OmegadezzAutoBuyAura and selectedAura ~= "" do
                local cPetShopFolder = ReplicatedStorage:FindFirstChild("cPetShopFolder")
                local cPetShopRemote = ReplicatedStorage:FindFirstChild("cPetShopRemote")

                if cPetShopFolder and cPetShopRemote then
                    local auraToBuy = cPetShopFolder:FindFirstChild(auraName)

                    if auraToBuy then
                        safeInvokeServer(cPetShopRemote, auraToBuy)
                        safeWarn("Bought aura:", auraName)
                    end
                end

                task.wait(0.25)
            end

            autoBuyAuraRunning = false
        end)
    end
end)

pets:AddLabel("Comprar ultimates")

local ultimateOptions = {
    "+1 Daily Spin",
    "+1 Pet Slot",
    "+10 Item Capacity",
    "+5% Rep Speed",
    "Demon Damage",
    "Galaxy Gains",
    "Golden Rebirth",
    "Jungle Swift",
    "Muscle Mind",
    "x2 Chest Rewards",
    "x2 Quest Rewards",
}

local selectedUltimate = ""

local ultimateDropdown = pets:AddDropdown("Seleccionar ultimate", function(text)
    selectedUltimate = text
    safeWarn("Ultimate selected:", text)
end)

for _, ultimate in ipairs(ultimateOptions) do
    ultimateDropdown:Add(ultimate)
end

GENV.OmegadezzAutoUpgradeUltimate = false
local autoUpgradeUltimateRunning = false

pets:AddSwitch("Auto Comprar Ultimates", function(bool)
    GENV.OmegadezzAutoUpgradeUltimate = bool

    if bool and not autoUpgradeUltimateRunning then
        if selectedUltimate == "" then
            safeNotify("Ultimates", "Pilih ultimate dulu.")
            return
        end

        autoUpgradeUltimateRunning = true

        task.spawn(function()
            while GENV.OmegadezzAutoUpgradeUltimate and selectedUltimate ~= "" do
                safeInvokeServer(getRemote("ultimatesRemote"), "upgradeUltimate", selectedUltimate)
                task.wait(1)
            end

            autoUpgradeUltimateRunning = false
        end)
    end
end)

--=====================================================
-- TAB: ROCK
--=====================================================
local farmTab = window:AddTab("ROCK")
farmTab:AddLabel("Auto Farm Rock (Perbaikan)")

local rockOptions = {
    {"Isla Pequeña - 0 Durabilidad", 0},
    {"Gran Roca - 100 Durabilidad", 100},
    {"Roca Dorada - 5k Durabilidad", 5000},
    {"Frost Gym - 150k Durabilidad", 150000},
    {"Mythical Gym - 400k Durabilidad", 400000},
    {"Eternal Gym - 750k Durabilidad", 750000},
    {"Legend Gym - 1M Durabilidad", 1000000},
    {"Muscle King - 5M Durabilidad", 5000000},
    {"Ancient Jungle - 10M Durabilidad", 10000000},
}

local selectedRockDurability = 0
local rockFarmEnabled = false
local rockFarmRunning = false

local rockDropdown = farmTab:AddDropdown("Pilih Rock", function(text)
    for _, opt in ipairs(rockOptions) do
        if opt[1] == text then
            selectedRockDurability = opt[2]
            break
        end
    end
end)

for _, opt in ipairs(rockOptions) do
    rockDropdown:Add(opt[1])
end

local function equipPunchTool()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChild("Humanoid")

    if backpack and humanoid then
        local punch = backpack:FindFirstChild("Punch")

        if punch then
            pcall(function()
                humanoid:EquipTool(punch)
            end)
        end
    end
end

local function touchRock(rock)
    local character = LocalPlayer.Character
    local rightHand = character and character:FindFirstChild("RightHand")
    local leftHand = character and character:FindFirstChild("LeftHand")

    if rock and rightHand and leftHand then
        safeFireTouch(rock, rightHand, 0)
        safeFireTouch(rock, leftHand, 0)
        task.wait()
        safeFireTouch(rock, rightHand, 1)
        safeFireTouch(rock, leftHand, 1)
    end

    local muscleEvent = getMuscleEvent()
    safeFireServer(muscleEvent, "punch", "rightHand")
    safeFireServer(muscleEvent, "punch", "leftHand")
end

farmTab:AddSwitch("Mulai Auto Farm Rock", function(state)
    rockFarmEnabled = state

    if state and not rockFarmRunning then
        rockFarmRunning = true

        task.spawn(function()
            while rockFarmEnabled do
                local machinesFolder = workspace:FindFirstChild("machinesFolder")
                local character = LocalPlayer.Character

                if machinesFolder and character and getDurability() >= selectedRockDurability then
                    equipPunchTool()

                    for _, v in pairs(machinesFolder:GetDescendants()) do
                        if v.Name == "neededDurability" and v.Value == selectedRockDurability then
                            local parent = v.Parent
                            local rock = parent and parent:FindFirstChild("Rock")

                            if rock then
                                touchRock(rock)
                            end
                        end
                    end
                end

                task.wait(0.15)
            end

            rockFarmRunning = false
        end)
    end
end)

--=====================================================
-- TAB: GIFT
--=====================================================
local Gift = window:AddTab("GIFT")

Gift:AddLabel("Regalar Huevo Proteina:").TextSize = 22

local proteinEggLabel = Gift:AddLabel("Huevos de Proteina: 0")
proteinEggLabel.TextSize = 20

local selectedEggPlayer = nil
local eggCount = 0

local eggDropdown = Gift:AddDropdown("Elije Jugador para Regalar Huevos", function(selectedDisplayName)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.DisplayName == selectedDisplayName then
            selectedEggPlayer = plr
            break
        end
    end
end)

local function refreshGiftDropdowns()
    pcall(function()
        eggDropdown:Clear()
    end)

    pcall(function()
        shakeDropdown:Clear()
    end)

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(function()
                eggDropdown:Add(plr.DisplayName)
            end)

            pcall(function()
                shakeDropdown:Add(plr.DisplayName)
            end)
        end
    end
end

Gift:AddTextBox("Cantidad de Huevos", function(text)
    eggCount = tonumber(text) or 0
end)

Gift:AddButton("Regalar Huevos", function()
    if selectedEggPlayer and eggCount > 0 then
        for _ = 1, eggCount do
            local consumablesFolder = LocalPlayer:FindFirstChild("consumablesFolder")
            local egg = consumablesFolder and consumablesFolder:FindFirstChild("Protein Egg")

            if egg then
                safeInvokeServer(getRemote("giftRemote"), "giftRequest", selectedEggPlayer, egg)
                task.wait(0.1)
            end
        end
    end
end)

Gift:AddLabel("Regala Batidos Tropicales:").TextSize = 22

local tropicalShakeLabel = Gift:AddLabel("Batidos Tropical: 0")
tropicalShakeLabel.TextSize = 18

local selectedShakePlayer = nil
local shakeCount = 0

local shakeDropdown = Gift:AddDropdown("Elije Jugador para Regalar Batidos", function(selectedDisplayName)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.DisplayName == selectedDisplayName then
            selectedShakePlayer = plr
            break
        end
    end
end)

refreshGiftDropdowns()

Players.PlayerAdded:Connect(function()
    task.wait(0.25)
    refreshGiftDropdowns()
end)

Players.PlayerRemoving:Connect(function()
    task.wait(0.25)
    refreshGiftDropdowns()
end)

Gift:AddTextBox("Regalo de Batidos Tropicales", function(text)
    shakeCount = tonumber(text) or 0
end)

Gift:AddButton("Regalar Batidos Tropical", function()
    if selectedShakePlayer and shakeCount > 0 then
        for _ = 1, shakeCount do
            local consumablesFolder = LocalPlayer:FindFirstChild("consumablesFolder")
            local shake = consumablesFolder and consumablesFolder:FindFirstChild("Tropical Shake")

            if shake then
                safeInvokeServer(getRemote("giftRemote"), "giftRequest", selectedShakePlayer, shake)
                task.wait(0.1)
            end
        end
    end
end)

local function updateItemCount()
    local proteinEggCount = 0
    local tropicalShakeCount = 0

    local function countFolder(folder)
        if not folder then return end

        for _, item in ipairs(folder:GetChildren()) do
            if item.Name == "Protein Egg" or item.Name == "ProteinEgg" then
                proteinEggCount = proteinEggCount + 1
            elseif item.Name == "Tropical Shake" or item.Name == "Piñas" then
                tropicalShakeCount = tropicalShakeCount + 1
            end
        end
    end

    countFolder(LocalPlayer:FindFirstChild("Backpack"))
    countFolder(LocalPlayer:FindFirstChild("consumablesFolder"))

    proteinEggLabel.Text = "Protein Eggs: " .. tostring(proteinEggCount)
    tropicalShakeLabel.Text = "Tropical Shakes: " .. tostring(tropicalShakeCount)
end

task.spawn(function()
    while true do
        updateItemCount()
        task.wait(0.25)
    end
end)

--=====================================================
-- TAB: CREDITOS
--=====================================================
local Credits = window:AddTab("CREDITOS")

Credits:AddLabel("OMEGADEZZ Paid / Script OP")
Credits:AddLabel("Script Creado por:")
Credits:AddLabel("HonnyDezz / Colaborador Arlexuin")
Credits:AddLabel("Remake: Full stable version")
Credits:AddLabel("Discord : https://discord.gg/TQchfR6wse")

safeNotify("OMEGADEZZ HUB", "Script remake loaded.", 6)
