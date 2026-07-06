if game.PlaceId == 6270290407 then
    local Players   = game:GetService("Players")
    local lp        = Players.LocalPlayer
    local VIM       = game:GetService("VirtualInputManager") -- fix lỗi service name
    local playerGui = lp:WaitForChild("PlayerGui")
    local SLOT      = "1"

    local function fireBtn(btn)
        pcall(function() firebutton(btn, "") end)
        pcall(function()
            for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
        end)
    end

    -- Bước 2: Click slot
    local function clickSlot()
        local ok, slotBtn = pcall(function()
            return playerGui.Menu.Windows.SlotSelector.Slots[SLOT].Container.TextButton
        end)
        if not ok or not slotBtn then return false end
        fireBtn(slotBtn)
        print("✅ Bước 2: Clicked Slot " .. SLOT)
        return true
    end

    -- Bước 1: Tìm MenuButton có Text = "AFK WORLD"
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
                if tb then
                    fireBtn(tb)
                    print("✅ Bước 1: Clicked AFK WORLD")
                    return true
                end
                -- MenuButton chính nó là clickable
                fireBtn(menuBtn)
                print("✅ Bước 1: Clicked AFK WORLD (direct)")
                return true
            end
        end
        return false
    end

    local function runLogin()
        print("🚀 Auto Login | Slot:", SLOT)

        -- Bước 0: Ấn Space
        pcall(function()
            VIM:SendKeyEvent(true,  Enum.KeyCode.Space, false, game)
            task.wait(0.1)
            VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
            print("✅ Bước 0: Ấn Space")
        end)
        task.wait(1)

        -- Bước 1: Click AFK WORLD
        for i = 1, 10 do
            if clickAfkWorld() then break end
            task.wait(0.5)
            print("⏳ Thử lại Bước 1 lần", i)
        end
        task.wait(0.5)

        -- Bước 2: Click slot
        for i = 1, 10 do
            if clickSlot() then break end
            task.wait(0.5)
            print("⏳ Thử lại Bước 2 lần", i)
        end
    end

    task.spawn(function()
        while game.PlaceId == 6270290407 do
            runLogin()
            task.wait(5)
            if game.PlaceId == 6270290407 then
                print("⚠️ Vẫn còn ở Hub → Chạy lại!")
            end
        end
        print("✅ Đã rời Hub!")
    end)
end
