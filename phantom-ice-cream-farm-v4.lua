--// PHANTOM SERVICES V4
--// Apenas Aba Farm
--// Rayfield padrão

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

--==================================================
-- CONFIGURAÇÕES
--==================================================

local FarmEnabled = false
local AutoSell = false
local AutoRebirth = false

local SellAmount = 50

-- Distância entre as linhas da varredura
local SweepSpacing = 8

-- Delay entre movimentos
local MoveDelay = 0.15

--==================================================
-- POSIÇÕES
--==================================================

local PointA =
    CFrame.new(46.5375, 2.7500, -38.9443)
    * CFrame.Angles(-0.0000, -0.4980, -0.0000)

local PointB =
    CFrame.new(-45.8069, 2.7500, 52.4815)
    * CFrame.Angles(0.0000, -1.9704, -0.0000)

local SellCFrame =
    CFrame.new(-43.9454, 2.5000, -1947.3640)
    * CFrame.Angles(-0.0000, -2.7644, -0.0000)

--==================================================
-- JANELA
--==================================================

local Window = Rayfield:CreateWindow({
    Name = "PHANTOM SERVICES V4",
    LoadingTitle = "PHANTOM SERVICES",
    LoadingSubtitle = "Farm System",
    ConfigurationSaving = {
        Enabled = false
    },
    Discord = {
        Enabled = false
    },
    KeySystem = false
})

local FarmTab = Window:CreateTab(
    "Farm",
    4483362458
)

--==================================================
-- CHARACTER
--==================================================

local function GetRoot()

    local Character =
        LocalPlayer.Character

    if not Character then
        return nil
    end

    return Character:FindFirstChild(
        "HumanoidRootPart"
    )
end

local function Teleport(CFrameValue)

    local Root = GetRoot()

    if Root then
        Root.CFrame = CFrameValue
    end
end

--==================================================
-- ICE CREAM VALUE
--==================================================

local function GetIceCreamAmount()

    local IceCream =
        LocalPlayer:FindFirstChild(
            "Ice Cream"
        )

    if not IceCream then
        return 0
    end

    -- IntValue
    if IceCream:IsA("IntValue") then
        return IceCream.Value
    end

    -- NumberValue
    if IceCream:IsA("NumberValue") then
        return IceCream.Value
    end

    -- FloatValue, caso o jogo use
    pcall(function()

        if IceCream:IsA("FloatValue") then
            return IceCream.Value
        end

    end)

    return 0
end

--==================================================
-- POTIONS
--==================================================

local function GetPotions()

    local Potions =
        workspace:FindFirstChild(
            "Potions"
        )

    if not Potions then
        return {}
    end

    local Result = {}

    for _, Object in ipairs(
        Potions:GetChildren()
    ) do

        if Object:IsA("BasePart") then

            table.insert(
                Result,
                Object
            )

        elseif Object:IsA("Model") then

            local Part =
                Object.PrimaryPart
                or Object:FindFirstChildWhichIsA(
                    "BasePart"
                )

            if Part then

                table.insert(
                    Result,
                    Part
                )
            end
        end
    end

    return Result
end

--==================================================
-- BOTÕES
--==================================================

local function FindButton(Name)

    -- Primeiro procura diretamente no Player
    local Button =
        LocalPlayer:FindFirstChild(
            Name,
            true
        )

    if Button then
        return Button
    end

    -- Depois procura no PlayerGui
    local PlayerGui =
        LocalPlayer:FindFirstChild(
            "PlayerGui"
        )

    if PlayerGui then

        Button =
            PlayerGui:FindFirstChild(
                Name,
                true
            )

        if Button then
            return Button
        end
    end

    return nil
end

local function ActivateButton(Button)

    if not Button then
        return false
    end

    -- TextButton / ImageButton
    if Button:IsA("TextButton")
        or Button:IsA("ImageButton") then

        -- Tenta Activate
        local Success =
            pcall(function()
                Button:Activate()
            end)

        if Success then
            return true
        end

        -- Tenta MouseButton1Click
        Success =
            pcall(function()

                firesignal(
                    Button.MouseButton1Click
                )

            end)

        if Success then
            return true
        end
    end

    -- ClickDetector
    local ClickDetector =
        Button:FindFirstChildWhichIsA(
            "ClickDetector",
            true
        )

    if ClickDetector then

        local Success =
            pcall(function()

                fireclickdetector(
                    ClickDetector
                )

            end)

        if Success then
            return true
        end
    end

    return false
end

--==================================================
-- AUTO SELL
--==================================================

local Selling = false

local function Sell()

    if Selling then
        return
    end

    Selling = true

    -- Vai para o vendedor
    Teleport(SellCFrame)

    task.wait(0.4)

    local AcceptBtn =
        FindButton("AcceptBtn")

    if AcceptBtn then

        ActivateButton(
            AcceptBtn
        )

        task.wait(0.4)

    end

    Selling = false
end

--==================================================
-- AUTO REBIRTH
--==================================================

local Rebirthing = false

local function Rebirth()

    if Rebirthing then
        return
    end

    Rebirthing = true

    local RebirthBtn =
        FindButton("RebirthBtn")

    if RebirthBtn then

        ActivateButton(
            RebirthBtn
        )

    end

    task.wait(1)

    Rebirthing = false
end

--==================================================
-- PEGAR POÇÕES
--==================================================

local function CollectPotions()

    local Potions =
        GetPotions()

    if #Potions == 0 then
        return
    end

    for _, Potion in ipairs(Potions) do

        if not FarmEnabled then
            return
        end

        if Potion
            and Potion.Parent then

            Teleport(
                Potion.CFrame
            )

            task.wait(
                MoveDelay
            )
        end
    end
end

--==================================================
-- GRADE DE FARM
--==================================================

local function GenerateSweepPoints()

    local A =
        PointA.Position

    local B =
        PointB.Position

    local MinX =
        math.min(
            A.X,
            B.X
        )

    local MaxX =
        math.max(
            A.X,
            B.X
        )

    local MinZ =
        math.min(
            A.Z,
            B.Z
        )

    local MaxZ =
        math.max(
            A.Z,
            B.Z
        )

    local Y = A.Y

    local Points = {}

    local Row = 0

    local Z = MinZ

    while Z <= MaxZ do

        Row += 1

        local RowPoints = {}

        local X = MinX

        while X <= MaxX do

            table.insert(
                RowPoints,
                Vector3.new(
                    X,
                    Y,
                    Z
                )
            )

            X += SweepSpacing
        end

        -- Zigue-zague
        if Row % 2 == 0 then

            for i = #RowPoints, 1, -1 do

                table.insert(
                    Points,
                    RowPoints[i]
                )

            end

        else

            for i = 1, #RowPoints do

                table.insert(
                    Points,
                    RowPoints[i]
                )

            end
        end

        Z += SweepSpacing
    end

    return Points
end

--==================================================
-- FARM
--==================================================

local FarmRunning = false

local function StartFarm()

    if FarmRunning then
        return
    end

    FarmRunning = true

    task.spawn(function()

        while FarmEnabled do

            --======================================
            -- PROCURA POÇÕES
            --======================================

            CollectPotions()

            if not FarmEnabled then
                break
            end

            --======================================
            -- AUTO SELL
            --======================================

            if AutoSell then

                local Amount =
                    GetIceCreamAmount()

                if Amount >= SellAmount then

                    Sell()

                end
            end

            if not FarmEnabled then
                break
            end

            --======================================
            -- AUTO REBIRTH
            --======================================

            if AutoRebirth then

                Rebirth()

            end

            if not FarmEnabled then
                break
            end

            --======================================
            -- VARREDURA
            --======================================

            local Points =
                GenerateSweepPoints()

            for _, Position in ipairs(
                Points
            ) do

                if not FarmEnabled then
                    break
                end

                -- Procura novamente as poções
                CollectPotions()

                if not FarmEnabled then
                    break
                end

                -- Verifica Auto Sell
                if AutoSell then

                    local Amount =
                        GetIceCreamAmount()

                    if Amount >= SellAmount then

                        Sell()

                    end
                end

                if not FarmEnabled then
                    break
                end

                -- Próximo ponto
                Teleport(
                    CFrame.new(
                        Position
                    )
                )

                task.wait(
                    MoveDelay
                )
            end

            task.wait(0.1)
        end

        FarmRunning = false
    end)
end

--==================================================
-- INTERFACE
--==================================================

FarmTab:CreateSection(
    "Farm"
)

FarmTab:CreateToggle({
    Name = "Farm Potions",
    CurrentValue = false,
    Flag = "FarmPotions",

    Callback = function(Value)

        FarmEnabled = Value

        if Value then

            StartFarm()

            Rayfield:Notify({
                Title = "PHANTOM",
                Content = "Farm ativado.",
                Duration = 2
            })

        else

            Rayfield:Notify({
                Title = "PHANTOM",
                Content = "Farm desativado.",
                Duration = 2
            })
        end
    end
})

--==================================================
-- AUTO SELL
--==================================================

FarmTab:CreateSection(
    "Auto Sell"
)

FarmTab:CreateInput({
    Name = "Vender quando chegar em",
    CurrentValue = "50",
    PlaceholderText = "Quantidade de Ice Cream",
    RemoveTextAfterFocusLost = false,

    Callback = function(Text)

        local Number =
            tonumber(Text)

        if Number then

            SellAmount =
                math.max(
                    1,
                    math.floor(Number)
                )

        end
    end
})

FarmTab:CreateToggle({
    Name = "Auto Sell",
    CurrentValue = false,
    Flag = "AutoSell",

    Callback = function(Value)

        AutoSell = Value

    end
})

--==================================================
-- AUTO REBIRTH
--==================================================

FarmTab:CreateSection(
    "Rebirth"
)

FarmTab:CreateToggle({
    Name = "Auto Rebirth",
    CurrentValue = false,
    Flag = "AutoRebirth",

    Callback = function(Value)

        AutoRebirth = Value

    end
})

--==================================================
-- VARREDURA
--==================================================

FarmTab:CreateSection(
    "Varredura"
)

FarmTab:CreateSlider({
    Name = "Espaçamento",
    Range = {3, 20},
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 8,

    Callback = function(Value)

        SweepSpacing = Value

    end
})

FarmTab:CreateSlider({
    Name = "Delay",
    Range = {0.05, 1},
    Increment = 0.05,
    Suffix = "s",
    CurrentValue = 0.15,

    Callback = function(Value)

        MoveDelay = Value

    end
})

--==================================================
-- STATUS
--==================================================

FarmTab:CreateSection(
    "Status"
)

local Status =
    FarmTab:CreateLabel(
        "Farm: OFF | Ice Cream: 0"
    )

task.spawn(function()

    while task.wait(0.5) do

        local Amount =
            GetIceCreamAmount()

        if FarmEnabled then

            Status:Set(
                "Farm: ON | Ice Cream: "
                .. tostring(Amount)
            )

        else

            Status:Set(
                "Farm: OFF | Ice Cream: "
                .. tostring(Amount)
            )

        end
    end
end)

--==================================================
-- TESTES
--==================================================

FarmTab:CreateSection(
    "Teleporte"
)

FarmTab:CreateButton({
    Name = "Ir para Área de Farm",

    Callback = function()

        Teleport(PointA)

    end
})

FarmTab:CreateButton({
    Name = "Ir para Área de Venda",

    Callback = function()

        Teleport(SellCFrame)

    end
})

--==================================================
-- NOTIFICAÇÃO
--==================================================

Rayfield:Notify({
    Title = "PHANTOM SERVICES V4",
    Content = "Aba Farm carregada.",
    Duration = 3
})
