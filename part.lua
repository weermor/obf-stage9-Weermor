    Maximum = 50,
    Default = noclipSpeed,
    Flag = "NoclipSpeed",
    Callback = function(value)
        noclipSpeed = value
        library:Notification({
            Text = "Noclip Speed set to: " .. value,
            Duration = 3
        })
    end
})

RunService.RenderStepped:Connect(function(delta)
    if not fakeLagEnabled or not noclipEnabled then return end

    local player = Players.LocalPlayer
    local character = player.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    pcall(function()
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part:SetNetworkOwner(player)
            end
        end
    end)

    local humanoid = character:FindFirstChildWhichIsA("Humanoid")
    local cam = workspace.CurrentCamera
    if humanoid and cam then
        root.Anchored = true

        local moveDirection = humanoid.MoveDirection
        if moveDirection.Magnitude > 0 then 
            root.CFrame = CFrame.new(
                root.CFrame.Position + (moveDirection * noclipSpeed * delta)
            ) * cam.CFrame.Rotation
        end
    end
end)

local hitboxEnabled = false
local hitboxSize = 6.5
local hitboxVisible = false
local function adjustHitbox(player, size, visible, enabled)
    if not enabled then
        if player and player.Character then
            local character = player.Character
            local tool = character:FindFirstChildOfClass("Tool")
            if tool then
                local handle = tool:FindFirstChild("Handle")
                if handle then
                    handle.Size = Vector3.new(1, 1, 1)
                    handle.Transparency = 1
                end
            end
        end
        return
    end

    if not player or not player.Character then return end
    local character = player.Character
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return end
    local handle = tool:FindFirstChild("Handle")
    if not handle then return end

    handle.Size = Vector3.new(size, size, size)
    handle.Transparency = visible and 0 or 1
end

PlayerWindow:Toggle({
    Text = "Enable Hitbox",
    Default = false,
    Callback = function(state)
        hitboxEnabled = state
        adjustHitbox(Players.LocalPlayer, hitboxSize, hitboxVisible, hitboxEnabled)
        Players.LocalPlayer:WaitForChild("StarterGui"):SetCore("SendNotification", {
            Title = "Hitbox",
            Text = "Hitbox: " .. (state and "Enabled" or "Disabled"),
            Duration = 3
        })
    end
})

PlayerWindow:Slider({
    Text = "Hitbox Size",
    Minimum = 1,
    Maximum = 100,
    Default = hitboxSize,
    Callback = function(value)
        hitboxSize = value
        if hitboxEnabled then
            adjustHitbox(Players.LocalPlayer, hitboxSize, hitboxVisible, hitboxEnabled)
            Players.LocalPlayer:WaitForChild("StarterGui"):SetCore("SendNotification", {
                Title = "Hitbox",
                Text = "Hitbox size set to: " .. tostring(value),
                Duration = 3
            })
        end
    end
})

PlayerWindow:Toggle({
    Text = "Hitbox Visibility",
    Default = false,
    Callback = function(state)
        hitboxVisible = state
        if hitboxEnabled then
            adjustHitbox(Players.LocalPlayer, hitboxSize, hitboxVisible, hitboxEnabled)
            Players.LocalPlayer:WaitForChild("StarterGui"):SetCore("SendNotification", {
                Title = "Hitbox",
                Text = "Hitbox visibility: " .. (state and "Visible" or "Hidden"),
                Duration = 3
            })
        end
    end
})

Players.LocalPlayer.CharacterAdded:Connect(function(character)
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.wait(0.1)
            adjustHitbox(Players.LocalPlayer, hitboxSize, hitboxVisible, hitboxEnabled)
        end
    end)
end)

if Players.LocalPlayer.Character then
    adjustHitbox(Players.LocalPlayer, hitboxSize, hitboxVisible, hitboxEnabled)
end

MovementWindow:Toggle({
    Text = "Target Strafe",
    Default = false,
    Callback = function(state)
        targetStrafeEnabled = state
    end
})

MovementWindow:Toggle({
    Text = "Smart Strafe",
    Default = false,
    Callback = function(state)
        smartStrafeEnabled = state
    end
})

MovementWindow:Slider({
    Text = "Strafe Speed",
    Minimum = 1,
    Maximum = 50,
    Default = strafeSpeed,
    Callback = function(value)
        strafeSpeed = value
    end
})

MovementWindow:Slider({
    Text = "Strafe Distance",
    Minimum = 1,
    Maximum = 15,
    Default = strafeDistance,
    Callback = function(value)
        strafeDistance = value
    end
})

game:BindToClose(function()
    for _, highlight in pairs(espHighlights) do
        highlight:Destroy()
    end
    if highlight then
        highlight:Destroy()
    end
end)