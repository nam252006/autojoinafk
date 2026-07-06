if not game:IsLoaded() then game.Loaded:Wait() end

if game.PlaceId == 6270290407 then
    local NO_RENDER  = true

    local Players    = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local VIM        = game:GetService("VirtualInputManager")

    local lp = Players.LocalPlayer
    if not lp then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        lp = Players.LocalPlayer
    end

    local playerGui = lp:WaitForChild("PlayerGui")
    local SLOT      = "1"

    -- ================================================================
    -- NO RENDER
    -- ================================================================
    if NO_RENDER then
        RunService:Set3dRenderingEnabled(false)
    end

    -- ================================================================
    -- BLACK SCREEN UI
    -- ================================================================
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name            = "NMA_LoadingScreen"
    screenGui.ResetOnSpawn    = false
    screenGui.DisplayOrder    = 999
    screenGui.IgnoreGuiInset  = true
    pcall(function() screenGui.Parent = game:GetService("CoreGui") end)
    if not screenGui.Parent then screenGui.Parent = playerGui end

    local blackFrame = Instance.new("Frame")
    blackFrame.Size              = UDim2.fromScale(1, 1)
    blackFrame.Position          = UDim2.fromScale(0, 0)
    blackFrame.BackgroundColor3  = Color3.fromRGB(0, 0, 0)
    blackFrame.BorderSizePixel   = 0
    blackFrame.ZIndex            = 10
    blackFrame.Parent            = screenGui

    local label = Instance.new("TextLabel")
    label.Size                   = UDim2.new(1, 0, 0, 40)
    label.Position               = UDim2.new(0, 0, 0.5, -20)
    label.BackgroundTransparency = 1
    label.Text                   = "Loading Game..."
    label.TextColor3             = Color3.fromRGB(255, 255, 255)
    label.TextSize               = 24
    label.Font                   = Enum.Font.GothamBold
    label.ZIndex                 = 11
    label.Parent                 = blackFrame

    local dotConn
    do
        local dots    = 0
        local lastTick = 0
        dotConn = RunService.Heartbeat:Connect(function()
            local now = tick()
            if now - lastTick < 0.5 then return end
            lastTick = now
            dots = (dots + 1) % 4
            label.Text = "Loading Game" .. string.rep(".", dots)
        end)
    end

    local function setStatus(txt)
        label.Text = txt
    end

    local function removeLoadingScreen()
        dotConn:Disconnect()
        if NO_RENDER then
            RunService:Set3dRenderingEnabled(true)
        end
        for i = 1, 10 do
            blackFrame.BackgroundTransparency = i / 10
            label.TextTransparency = i / 10
            task.wait(0.05)
        end
        screenGui:Destroy()
    end

    -- ================================================================
    -- LOGIC
    -- ================================================================
    local function fireBtn(btn)
        pcall(function() firebutton(btn, "") end)
        pcall(function()
            for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
        end)
    end

    local function clickSlot()
        local ok, slotBtn = pcall(function()
            return playerGui.Menu.Windows.SlotSelector.Slots[SLOT].Container.TextButton
        end)
        if not ok or not slotBtn then return false end
        fireBtn(slotBtn)
        return true
    end

    local function clickAfkWorld()
        local ok, container = pcall(function()
            return playerGui.Menu.Buttons.Container
        end)
        if not ok or not container then return false end

        for _, menuBtn in ipairs(container:GetChildren()) do
            local txt = ""
            pcall(function() txt = menuBtn.Text end)
            pcall(function()
                if txt == "" then txt = menuBtn.ContentText end
            end)
            if txt:upper():find("AFK") then
                local tb = menuBtn:FindFirstChildWhichIsA("TextButton")
                         or menuBtn:FindFirstChildOfClass("TextButton")
                if tb then fireBtn(tb) else fireBtn(menuBtn) end
                return true
            end
        end
        return false
    end

    local function runLogin()
        setStatus("Loading Game...")
        task.wait(0.5)

        pcall(function()
            VIM:SendKeyEvent(true,  Enum.KeyCode.Space, false, game)
            task.wait(0.1)
            VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
        end)
        task.wait(1)

        setStatus("Joining AFK World...")
        for i = 1, 10 do
            if clickAfkWorld() then break end
            task.wait(0.5)
        end
        task.wait(0.5)

        setStatus("Joining...")
        for i = 1, 10 do
            if clickSlot() then break end
            task.wait(0.5)
        end
    end

    task.spawn(function()
        while game.PlaceId == 6270290407 do
            runLogin()
            task.wait(5)
        end

        setStatus("Joining...")
        task.wait(1)
        removeLoadingScreen()
    end)
end