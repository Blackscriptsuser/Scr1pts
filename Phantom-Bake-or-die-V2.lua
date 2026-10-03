--//========================================================
--// PHANTOM BAKE OR DIE V2
--// PHANTOM SERVICES
--//========================================================

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

--//========================================================
--// WINDOW
--//========================================================

local Window = Rayfield:CreateWindow({
    Name = "PHANTOM BAKE OR DIE V2",
    LoadingTitle = "PHANTOM SERVICES",
    LoadingSubtitle = "Bake or Die V2",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "PhantomBakeOrDie",
        FileName = "BakeOrDieV2"
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

--//========================================================
--// TABS
--//========================================================

local PrincipalTab = Window:CreateTab("Principal")
local PlayerTab = Window:CreateTab("Player")
local TeleportTab = Window:CreateTab("Teleporte")
local ItemsTab = Window:CreateTab("Items")
local VisualTab = Window:CreateTab("Visual")

--//========================================================
--// SETTINGS
--//========================================================

local Settings = {
    Noclip = false,
    InfiniteJump = false,
    Fly = false,
    ZeroGravity = false,

    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 50,

    MonsterESP = false,
    PlayerESP = false,
    ItemESP = false,
    UltraWeaponCrate = false,

    ShowNames = true,
    ShowDistance = true,
    ShowHighlight = true
}

--// Saved Positions
local SavedPosition1 = nil
local SavedPosition2 = nil

--// Fly
local FlyVelocity = nil
local FlyGyro = nil

--// ESP
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "PhantomBakeOrDieESP"
ESPFolder.Parent = game:GetService("CoreGui")

--// Neon Colors
local MONSTER_COLOR = Color3.fromRGB(255, 0, 0)
local PLAYER_COLOR = Color3.fromRGB(180, 0, 255)
local ITEM_COLOR = Color3.fromRGB(0, 255, 100)
local BODY_COLOR = Color3.fromRGB(255, 165, 0)
local CRATE_COLOR = Color3.fromRGB(0, 170, 255)

--//========================================================
--// UTILITIES
--//========================================================

local function GetCharacter()
    return LocalPlayer.Character
end

local function GetRoot(character)
    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
end

local function GetHumanoid(character)
    if not character then
        return nil
    end

    return character:FindFirstChildOfClass("Humanoid")
end

--//========================================================
--// ESP CORE
--//========================================================

local function ClearESP()
    for _, object in ipairs(ESPFolder:GetChildren()) do
        object:Destroy()
    end
end

local function CreateESP(target, color, displayName, prefix)
    if not target then
        return
    end

    local part = target

    if target:IsA("Model") then
        part =
            target:FindFirstChild("HumanoidRootPart")
            or target:FindFirstChild("Head")
            or target.PrimaryPart
            or target:FindFirstChildWhichIsA("BasePart")
    end

    if not part then
        return
    end

    local group = Instance.new("Folder")
    group.Name = (prefix or "ESP") .. "_" .. target.Name
    group.Parent = ESPFolder

    -- Highlight
    if Settings.ShowHighlight then
        local highlight = Instance.new("Highlight")

        highlight.Name = "Highlight"
        highlight.Adornee =
            target:IsA("Model") and target or part

        highlight.FillColor = color
        highlight.OutlineColor = color

        highlight.FillTransparency = 0.2
        highlight.OutlineTransparency = 0

        highlight.DepthMode =
            Enum.HighlightDepthMode.AlwaysOnTop

        highlight.Parent = group
    end

    -- Nome / Distância
    if Settings.ShowNames or Settings.ShowDistance then

        local billboard = Instance.new("BillboardGui")

        billboard.Name = "Info"
        billboard.Adornee = part
        billboard.Size = UDim2.fromOffset(220, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = group

        local label = Instance.new("TextLabel")

        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1

        label.TextColor3 = color
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.new(0, 0, 0)

        label.Font = Enum.Font.GothamBold
        label.TextSize = 14

        local playerRoot =
            GetRoot(GetCharacter())

        local distanceText = ""

        if playerRoot then
            distanceText =
                math.floor(
                    (playerRoot.Position - part.Position).Magnitude
                ) .. " studs"
        end

        if Settings.ShowNames and Settings.ShowDistance then
            label.Text =
                displayName .. "\n" .. distanceText

        elseif Settings.ShowNames then
            label.Text = displayName

        elseif Settings.ShowDistance then
            label.Text = distanceText
        end

        label.Parent = billboard
    end
end

--//========================================================
--// ULTRA WEAPON CRATE
--//========================================================

local function FindUltraWeaponCrates()

    local crates = {}

    for _, object in ipairs(workspace:GetDescendants()) do

        if object.Name == "UltraWeaponCrate" then
            table.insert(crates, object)
        end

    end

    return crates
end

local function GetCratePart(crate)

    if crate:IsA("BasePart") then
        return crate
    end

    if crate:IsA("Model") then

        return
            crate.PrimaryPart
            or crate:FindFirstChild("HumanoidRootPart")
            or crate:FindFirstChildWhichIsA("BasePart")
    end

    return nil
end

local function CreateCrateESP(crate)

    local part = GetCratePart(crate)

    if not part then
        return
    end

    local group = Instance.new("Folder")

    group.Name =
        "UltraWeaponCrateESP_" ..
        tostring(math.random(1, 999999))

    group.Parent = ESPFolder

    -- Highlight Azul Neon
    if Settings.ShowHighlight then

        local highlight = Instance.new("Highlight")

        highlight.Name = "UltraWeaponCrateHighlight"

        highlight.Adornee =
            crate:IsA("Model") and crate or part

        highlight.FillColor = CRATE_COLOR
        highlight.OutlineColor = CRATE_COLOR

        highlight.FillTransparency = 0.15
        highlight.OutlineTransparency = 0

        highlight.DepthMode =
            Enum.HighlightDepthMode.AlwaysOnTop

        highlight.Parent = group
    end

    -- Texto
    if Settings.ShowNames or Settings.ShowDistance then

        local billboard = Instance.new("BillboardGui")

        billboard.Name = "UltraWeaponCrateInfo"
        billboard.Adornee = part
        billboard.Size = UDim2.fromOffset(240, 50)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = group

        local label = Instance.new("TextLabel")

        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1

        label.TextColor3 = CRATE_COLOR
        label.TextStrokeTransparency = 0
        label.TextStrokeColor3 = Color3.new(0, 0, 0)

        label.Font = Enum.Font.GothamBold
        label.TextSize = 14

        local root =
            GetRoot(GetCharacter())

        local distance = 0

        if root then
            distance =
                math.floor(
                    (root.Position - part.Position).Magnitude
                )
        end

        if Settings.ShowNames and Settings.ShowDistance then

            label.Text =
                "UltraWeaponCrate\n"
                .. distance
                .. " studs"

        elseif Settings.ShowNames then

            label.Text = "UltraWeaponCrate"

        elseif Settings.ShowDistance then

            label.Text =
                distance .. " studs"
        end

        label.Parent = billboard
    end
end

local function UpdateUltraWeaponCrate()

    if not Settings.UltraWeaponCrate then
        return
    end

    local crates = FindUltraWeaponCrates()

    local character = GetCharacter()
    local root = GetRoot(character)

    if not root then
        return
    end

    local nearestCrate = nil
    local nearestPart = nil
    local nearestDistance = math.huge

    for _, crate in ipairs(crates) do

        local part = GetCratePart(crate)

        if part then

            CreateCrateESP(crate)

            local distance =
                (root.Position - part.Position).Magnitude

            if distance < nearestDistance then

                nearestDistance = distance
                nearestCrate = crate
                nearestPart = part

            end
        end
    end

    -- TP para a crate mais próxima
    if nearestPart then

        root.CFrame =
            nearestPart.CFrame +
            Vector3.new(0, 3, 0)

    end
end

--//========================================================
--// UPDATE ESP
--//========================================================

local function UpdateESP()

    ClearESP()

    local character = GetCharacter()
    local playerRoot = GetRoot(character)

    if not playerRoot then
        return
    end

    -- MONSTERS
    if Settings.MonsterESP then

        local monsters =
            workspace:FindFirstChild("Monsters")

        if monsters then

            for _, monster in ipairs(monsters:GetChildren()) do

                if monster:IsA("Model") then

                    CreateESP(
                        monster,
                        MONSTER_COLOR,
                        "Monster: " .. monster.Name,
                        "MonsterESP"
                    )

                end
            end
        end
    end

    -- PLAYERS
    if Settings.PlayerESP then

        for _, player in ipairs(Players:GetPlayers()) do

            if player ~= LocalPlayer
                and player.Character then

                CreateESP(
                    player.Character,
                    PLAYER_COLOR,
                    "Player: " .. player.Name,
                    "PlayerESP"
                )

            end
        end
    end

    -- ITEMS
    if Settings.ItemESP then

        local interactables =
            workspace:FindFirstChild("Interactables")

        if interactables then

            for _, item in ipairs(interactables:GetChildren()) do

                if item:IsA("Model") then

                    local root =
                        item:FindFirstChild("HumanoidRootPart")
                        or item.PrimaryPart

                    local hasPrice =
                        item:FindFirstChild("ProductPriceTag")
                        ~= nil

                    if root then

                        if item:FindFirstChild("HumanoidRootPart") then

                            CreateESP(
                                item,
                                BODY_COLOR,
                                "Body: " .. item.Name,
                                "BodyESP"
                            )

                        elseif not hasPrice then

                            CreateESP(
                                item,
                                ITEM_COLOR,
                                "Item: " .. item.Name,
                                "ItemESP"
                            )

                        end
                    end
                end
            end
        end
    end

    -- ULTRA WEAPON CRATE
    if Settings.UltraWeaponCrate then
        UpdateUltraWeaponCrate()
    end
end

--//========================================================
--// PRINCIPAL
--//========================================================

PrincipalTab:CreateSection("Movimentação")

PrincipalTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,

    Callback = function(value)
        Settings.Noclip = value
    end
})

PrincipalTab:CreateButton({
    Name = "Click TP",

    Callback = function()

        local tool = Instance.new("Tool")

        tool.Name = "Phantom Click TP"
        tool.RequiresHandle = false
        tool.CanBeDropped = false

        tool.Activated:Connect(function()

            local mouse =
                LocalPlayer:GetMouse()

            local character =
                GetCharacter()

            if mouse
                and mouse.Hit
                and character then

                character:MoveTo(
                    mouse.Hit.Position
                )

            end
        end)

        tool.Parent =
            LocalPlayer.Backpack

        Rayfield:Notify({
            Title = "PHANTOM",
            Content = "Click TP adicionado.",
            Duration = 3
        })
    end
})

--//========================================================
--// PLAYER
--//========================================================

PlayerTab:CreateSection("Movimento")

PlayerTab:CreateSlider({
    Name = "Velocidade",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Suffix = " Speed",

    Callback = function(value)

        Settings.WalkSpeed = value

        local humanoid =
            GetHumanoid(GetCharacter())

        if humanoid then
            humanoid.WalkSpeed = value
        end
    end
})

PlayerTab:CreateSlider({
    Name = "Força do Pulo",
    Range = {50, 200},
    Increment = 1,
    CurrentValue = 50,
    Suffix = " Power",

    Callback = function(value)

        Settings.JumpPower = value

        local humanoid =
            GetHumanoid(GetCharacter())

        if humanoid then
            humanoid.JumpPower = value
        end
    end
})

PlayerTab:CreateToggle({
    Name = "Pulo Infinito",
    CurrentValue = false,

    Callback = function(value)
        Settings.InfiniteJump = value
    end
})

PlayerTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,

    Callback = function(value)

        Settings.Fly = value

        local character =
            GetCharacter()

        local root =
            GetRoot(character)

        if not root then
            return
        end

        if value then

            FlyVelocity =
                Instance.new("BodyVelocity")

            FlyVelocity.Name =
                "PhantomFlyVelocity"

            FlyVelocity.MaxForce =
                Vector3.new(
                    math.huge,
                    math.huge,
                    math.huge
                )

            FlyVelocity.Velocity =
                Vector3.zero

            FlyVelocity.Parent = root

            FlyGyro =
                Instance.new("BodyGyro")

            FlyGyro.Name =
                "PhantomFlyGyro"

            FlyGyro.MaxTorque =
                Vector3.new(
                    math.huge,
                    math.huge,
                    math.huge
                )

            FlyGyro.P = 90000
            FlyGyro.CFrame = root.CFrame

            FlyGyro.Parent = root

        else

            if FlyVelocity then
                FlyVelocity:Destroy()
                FlyVelocity = nil
            end

            if FlyGyro then
                FlyGyro:Destroy()
                FlyGyro = nil
            end
        end
    end
})

PlayerTab:CreateSlider({
    Name = "Velocidade do Fly",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Suffix = " Speed",

    Callback = function(value)
        Settings.FlySpeed = value
    end
})

PlayerTab:CreateToggle({
    Name = "Gravidade Zero",
    CurrentValue = false,

    Callback = function(value)

        Settings.ZeroGravity = value

        if value then
            workspace.Gravity = 0
        else
            workspace.Gravity = 196.2
        end
    end
})

--//========================================================
--// TELEPORTE
--//========================================================

TeleportTab:CreateSection("Posições")

TeleportTab:CreateButton({
    Name = "Salvar Posição 1",

    Callback = function()

        local root =
            GetRoot(GetCharacter())

        if root then

            SavedPosition1 =
                root.CFrame

            Rayfield:Notify({
                Title = "PHANTOM",
                Content = "Posição 1 salva.",
                Duration = 2
            })

        end
    end
})

TeleportTab:CreateButton({
    Name = "Teleportar para Posição 1",

    Callback = function()

        local root =
            GetRoot(GetCharacter())

        if root and SavedPosition1 then
            root.CFrame =
                SavedPosition1
        end
    end
})

TeleportTab:CreateButton({
    Name = "Salvar Posição 2",

    Callback = function()

        local root =
            GetRoot(GetCharacter())

        if root then

            SavedPosition2 =
                root.CFrame

            Rayfield:Notify({
                Title = "PHANTOM",
                Content = "Posição 2 salva.",
                Duration = 2
            })

        end
    end
})

TeleportTab:CreateButton({
    Name = "Teleportar para Posição 2",

    Callback = function()

        local root =
            GetRoot(GetCharacter())

        if root and SavedPosition2 then
            root.CFrame =
                SavedPosition2
        end
    end
})

TeleportTab:CreateSection("Teleportar para Player")

local PlayerName = ""

TeleportTab:CreateInput({
    Name = "Nome do Player",
    PlaceholderText = "Digite o nome ou parte dele",
    RemoveTextAfterFocusLost = false,

    Callback = function(text)
        PlayerName = text
    end
})

TeleportTab:CreateButton({
    Name = "Ir para Player",

    Callback = function()

        if PlayerName == "" then
            return
        end

        local target = nil

        for _, player in ipairs(Players:GetPlayers()) do

            if player ~= LocalPlayer then

                if string.find(
                    string.lower(player.Name),
                    string.lower(PlayerName),
                    1,
                    true
                ) then

                    target = player
                    break
                end
            end
        end

        if target and target.Character then

            local targetRoot =
                GetRoot(target.Character)

            local root =
                GetRoot(GetCharacter())

            if targetRoot and root then

                root.CFrame =
                    targetRoot.CFrame
            end
        end
    end
})

--//========================================================
--// ITEMS
--//========================================================

ItemsTab:CreateSection("Gerenciamento de Items")

ItemsTab:CreateButton({
    Name = "Bring All Items",

    Callback = function()

        local character =
            GetCharacter()

        local root =
            GetRoot(character)

        if not root then
            return
        end

        local interactables =
            workspace:FindFirstChild("Interactables")

        if not interactables then
            return
        end

        for _, item in ipairs(
            interactables:GetChildren()
        ) do

            if item:IsA("Model") then

                local primary =
                    item.PrimaryPart
                    or item:FindFirstChild(
                        "HumanoidRootPart"
                    )

                local hasPrice =
                    item:FindFirstChild(
                        "ProductPriceTag"
                    ) ~= nil

                if primary and not hasPrice then

                    primary.CFrame =
                        root.CFrame

                    task.wait(0.05)
                end
            end
        end

        Rayfield:Notify({
            Title = "PHANTOM",
            Content = "Todos os itens foram trazidos.",
            Duration = 3
        })
    end
})

--//========================================================
--// VISUAL
--//========================================================

VisualTab:CreateSection("ESP")

VisualTab:CreateToggle({
    Name = "Monster ESP • Vermelho Neon",
    CurrentValue = false,

    Callback = function(value)

        Settings.MonsterESP = value
        UpdateESP()

    end
})

VisualTab:CreateToggle({
    Name = "Player ESP • Roxo Neon",
    CurrentValue = false,

    Callback = function(value)

        Settings.PlayerESP = value
        UpdateESP()

    end
})

VisualTab:CreateToggle({
    Name = "Item ESP",
    CurrentValue = false,

    Callback = function(value)

        Settings.ItemESP = value
        UpdateESP()

    end
})

--//========================================================
--// ULTRA WEAPON CRATE
--//========================================================

VisualTab:CreateSection("Ultra Weapon Crate")

VisualTab:CreateToggle({
    Name = "UltraWeaponCrate • ESP + TP",
    CurrentValue = false,

    Callback = function(value)

        Settings.UltraWeaponCrate = value

        UpdateESP()

        if value then

            Rayfield:Notify({
                Title = "PHANTOM",
                Content =
                    "UltraWeaponCrate ESP + TP ativado.",
                Duration = 3
            })

        else

            ClearESP()

            -- Recria os outros ESPs que continuam ativos
            task.wait()

            UpdateESP()

            Rayfield:Notify({
                Title = "PHANTOM",
                Content =
                    "UltraWeaponCrate ESP + TP desativado.",
                Duration = 3
            })
        end
    end
})

--//========================================================
--// ESP SETTINGS
--//========================================================

VisualTab:CreateSection("Configuração do ESP")

VisualTab:CreateToggle({
    Name = "Mostrar Nomes",
    CurrentValue = true,

    Callback = function(value)

        Settings.ShowNames = value
        UpdateESP()

    end
})

VisualTab:CreateToggle({
    Name = "Mostrar Distância",
    CurrentValue = true,

    Callback = function(value)

        Settings.ShowDistance = value
        UpdateESP()

    end
})

VisualTab:CreateToggle({
    Name = "Mostrar Highlight",
    CurrentValue = true,

    Callback = function(value)

        Settings.ShowHighlight = value
        UpdateESP()

    end
})

VisualTab:CreateButton({
    Name = "Atualizar ESP",

    Callback = function()
        UpdateESP()
    end
})

VisualTab:CreateButton({
    Name = "Limpar ESP",

    Callback = function()
        ClearESP()
    end
})

--//========================================================
--// NOCLIP
--//========================================================

RunService.Stepped:Connect(function()

    if Settings.Noclip then

        local character =
            GetCharacter()

        if character then

            for _, part in ipairs(
                character:GetDescendants()
            ) do

                if part:IsA("BasePart") then
                    part.CanCollide = false
                end

            end
        end
    end
end)

--//========================================================
--// FLY
--//========================================================

RunService.RenderStepped:Connect(function()

    if Settings.Fly
        and FlyVelocity
        and FlyGyro then

        local camera =
            workspace.CurrentCamera

        FlyVelocity.Velocity =
            camera.CFrame.LookVector *
            Settings.FlySpeed

        FlyGyro.CFrame =
            camera.CFrame
    end
end)

--//========================================================
--// INFINITE JUMP
--//========================================================

UIS.JumpRequest:Connect(function()

    if Settings.InfiniteJump then

        local humanoid =
            GetHumanoid(GetCharacter())

        if humanoid then

            humanoid:ChangeState(
                Enum.HumanoidStateType.Jumping
            )

        end
    end
end)

--//========================================================
--// CHARACTER RESPAWN
--//========================================================

LocalPlayer.CharacterAdded:Connect(function(character)

    task.wait(1)

    local humanoid =
        GetHumanoid(character)

    if humanoid then

        humanoid.WalkSpeed =
            Settings.WalkSpeed

        humanoid.JumpPower =
            Settings.JumpPower
    end

    if Settings.Fly then

        local root =
            GetRoot(character)

        if root then

            FlyVelocity =
                Instance.new("BodyVelocity")

            FlyVelocity.MaxForce =
                Vector3.new(
                    math.huge,
                    math.huge,
                    math.huge
                )

            FlyVelocity.Velocity =
                Vector3.zero

            FlyVelocity.Parent =
                root

            FlyGyro =
                Instance.new("BodyGyro")

            FlyGyro.MaxTorque =
                Vector3.new(
                    math.huge,
                    math.huge,
                    math.huge
                )

            FlyGyro.CFrame =
                root.CFrame

            FlyGyro.Parent =
                root
        end
    end

    task.wait(1)

    UpdateESP()
end)

--//========================================================
--// ESP LOOP
--//========================================================

task.spawn(function()

    while task.wait(1) do

        if
            Settings.MonsterESP
            or Settings.PlayerESP
            or Settings.ItemESP
            or Settings.UltraWeaponCrate
        then

            UpdateESP()

        end
    end
end)

--//========================================================
--// NOTIFICATION
--//========================================================

Rayfield:Notify({
    Title = "PHANTOM BAKE OR DIE V2",
    Content = "Hub carregado com sucesso!",
    Duration = 5
})
