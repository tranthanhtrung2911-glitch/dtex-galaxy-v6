-- DTEX GALAXY V6 (PRO FIX + ANIMATION + RESET + UNDERGROUND TEST)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

-- SOUND CLICK
local clickSound = Instance.new("Sound")
clickSound.SoundId = "rbxassetid://12221967"
clickSound.Volume = 0.5
clickSound.Parent = workspace

-- VALUES
local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50

local speed = DEFAULT_SPEED
local jump = DEFAULT_JUMP

local noclip = false
local esp = false
local infJump = false
local underground = false

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "DtexGalaxyV6"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

-- OPEN BUTTON (DRAG FIXED)
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 55, 0, 55)
openBtn.Position = UDim2.new(0, 20, 0.5, -25)
openBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
openBtn.Text = "💩"
openBtn.TextSize = 20
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0,10)

-- FIX DRAG (correct InputChanged service)
local dragging, dragStart, startPos

openBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = i.Position
        startPos = openBtn.Position
        clickSound:Play()
    end
end)

openBtn.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = i.Position - dragStart
        openBtn.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- MAIN FRAME
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 300)
frame.Position = UDim2.new(0.5, -130, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(255,255,255)

-- OPEN ANIMATION
local function openAnim()
    frame.Visible = true
    frame.Size = UDim2.new(0, 0, 0, 0)

    TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0,260,0,300)
    }):Play()
end

local function closeAnim()
    local t = TweenService:Create(frame, TweenInfo.new(0.2), {
        Size = UDim2.new(0,0,0,0)
    })
    t:Play()
    t.Completed:Wait()
    frame.Visible = false
end

openBtn.MouseButton1Click:Connect(function()
    clickSound:Play()
    if frame.Visible then
        closeAnim()
    else
        openAnim()
    end
end)

-- APPLY
local function apply()
    hum.WalkSpeed = speed
    hum.JumpPower = jump
end

-- SPEED / JUMP CONTROL
local function makeAdjust(label, y, getter, setter, step)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0.9,0,0,32)
    f.Position = UDim2.new(0.05,0,0,y)
    f.BackgroundColor3 = Color3.fromRGB(35,35,35)
    f.Parent = frame
    Instance.new("UICorner", f)

    local name = Instance.new("TextLabel")
    name.Size = UDim2.new(0.4,0,1,0)
    name.BackgroundTransparency = 1
    name.Text = label
    name.TextColor3 = Color3.fromRGB(255,255,255)
    name.Font = Enum.Font.Gotham
    name.TextSize = 12
    name.Parent = f

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0,25,0,22)
    minus.Position = UDim2.new(0.45,0,0.2,0)
    minus.Text = "-"
    minus.Parent = f

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0,50,1,0)
    value.Position = UDim2.new(0.6,0,0,0)
    value.BackgroundTransparency = 1
    value.Text = tostring(getter())
    value.TextColor3 = Color3.fromRGB(255,255,255)
    value.Parent = f

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0,25,0,22)
    plus.Position = UDim2.new(0.8,0,0.2,0)
    plus.Text = "+"
    plus.Parent = f

    minus.MouseButton1Click:Connect(function()
        setter(-step)
        value.Text = tostring(getter())
    end)

    plus.MouseButton1Click:Connect(function()
        setter(step)
        value.Text = tostring(getter())
    end)
end

makeAdjust("Speed", 35,
function() return speed end,
function(v)
    speed = math.clamp(speed + v, 8, 30)
    apply()
end, 1)

makeAdjust("Jump", 75,
function() return jump end,
function(v)
    jump = math.clamp(jump + v, 20, 120)
    apply()
end, 5)

-- TOGGLE BUTTON
local function toggle(txt, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9,0,0,30)
    b.Position = UDim2.new(0.05,0,0,y)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Text = txt.." OFF"
    b.Parent = frame
    Instance.new("UICorner", b)

    local state = false

    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = txt.." "..(state and "ON" or "OFF")
        cb(state)
        clickSound:Play()
    end)
end

-- NOCLIP
toggle("Noclip", 115, function(v)
    noclip = v
end)

RunService.Stepped:Connect(function()
    if noclip then
        for _,p in pairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = false
            end
        end
    end
end)

-- UNDERGROUND (visual test only)
toggle("Underground Mode", 150, function(v)
    underground = v

    if char and char:FindFirstChild("HumanoidRootPart") then
        local hrp = char.HumanoidRootPart

        if v then
            hrp.CFrame = hrp.CFrame - Vector3.new(0, 6, 0)
        else
            hrp.CFrame = hrp.CFrame + Vector3.new(0, 6, 0)
        end
    end
end)

-- ESP
toggle("ESP", 185, function(v)
    esp = v

    if v then
        for _,p in pairs(Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character:FindFirstChild("Head") then
                local bb = Instance.new("BillboardGui", p.Character.Head)
                bb.Size = UDim2.new(0,100,0,25)
                bb.AlwaysOnTop = true

                local t = Instance.new("TextLabel", bb)
                t.Size = UDim2.new(1,0,1,0)
                t.BackgroundTransparency = 1
                t.TextColor3 = Color3.fromRGB(0,255,0)
                t.Text = p.Name

                RunService.RenderStepped:Connect(function()
                    if p.Character then
                        t.Text = p.Name
                    end
                end)
            end
        end
    end
end)

-- RESET ALL BUTTON
local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(0.9,0,0,30)
resetBtn.Position = UDim2.new(0.05,0,0,220)
resetBtn.BackgroundColor3 = Color3.fromRGB(200,50,50)
resetBtn.TextColor3 = Color3.fromRGB(255,255,255)
resetBtn.Text = "RESET ALL"
resetBtn.Parent = frame
Instance.new("UICorner", resetBtn)

resetBtn.MouseButton1Click:Connect(function()
    clickSound:Play()

    speed = DEFAULT_SPEED
    jump = DEFAULT_JUMP
    noclip = false
    esp = false
    infJump = false
    underground = false

    apply()

    frame.Visible = false
    frame.Size = UDim2.new(0,260,0,300)
end)

-- INF JUMP
UIS.JumpRequest:Connect(function()
    if infJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

toggle("Infinite Jump", 185, function(v)
    infJump = v
end)

-- RESET CHARACTER FIX
lp.CharacterAdded:Connect(function(c)
    char = c
    hum = c:WaitForChild("Humanoid")
    apply()
end)
