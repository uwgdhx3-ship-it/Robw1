--================ AVATAR COPIER | LOADSTRING READY =================

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- กันรันซ้ำ
pcall(function()
	if game.CoreGui:FindFirstChild("AvatarCopierUI") then
		game.CoreGui.AvatarCopierUI:Destroy()
	end
end)

--================ STATE =================
local savedDescription
local lastTargetDescription

--================ FUNCTIONS =================
local function getHumanoid()
	local char = player.Character or player.CharacterAdded:Wait()
	return char:WaitForChild("Humanoid")
end

local function resolveUserId(input)
	if tonumber(input) then
		return tonumber(input)
	end
	return Players:GetUserIdFromNameAsync(input)
end

local function fetchDescription(userId)
	return Players:GetHumanoidDescriptionFromUserId(userId)
end

local function applyDescription(desc)
	local hum = getHumanoid()
	hum:ApplyDescriptionReset(desc)
end

-- save original
task.spawn(function()
	local hum = getHumanoid()
	savedDescription = hum:GetAppliedDescription()
end)

-- auto reapply on respawn
player.CharacterAdded:Connect(function()
	task.wait(1)
	if lastTargetDescription then
		applyDescription(lastTargetDescription)
	end
end)

--================ UI =================
local gui = Instance.new("ScreenGui")
gui.Name = "AvatarCopierUI"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 380, 0, 260)
frame.Position = UDim2.new(0.5, -190, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,-40,0,40)
title.Position = UDim2.new(0,10,0,5)
title.Text = "AVATAR COPIER"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 16

local close = Instance.new("TextButton", frame)
close.Size = UDim2.new(0,30,0,30)
close.Position = UDim2.new(1,-35,0,8)
close.Text = "X"
close.BackgroundColor3 = Color3.fromRGB(180,50,50)
close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold
Instance.new("UICorner", close)
close.MouseButton1Click:Connect(function()
	gui:Destroy()
end)

local box = Instance.new("TextBox", frame)
box.Size = UDim2.new(1,-40,0,40)
box.Position = UDim2.new(0,20,0,55)
box.PlaceholderText = "Username หรือ UserId"
box.Text = ""
box.BackgroundColor3 = Color3.fromRGB(45,45,45)
box.TextColor3 = Color3.new(1,1,1)
box.Font = Enum.Font.Gotham
Instance.new("UICorner", box)

local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1,-40,0,25)
status.Position = UDim2.new(0,20,0,100)
status.Text = "สถานะ: รอคำสั่ง"
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(200,200,200)
status.Font = Enum.Font.Gotham
status.TextSize = 13

local searchBtn = Instance.new("TextButton", frame)
searchBtn.Size = UDim2.new(1,-40,0,35)
searchBtn.Position = UDim2.new(0,20,0,130)
searchBtn.Text = "SEARCH AVATAR"
searchBtn.BackgroundColor3 = Color3.fromRGB(90,120,200)
searchBtn.TextColor3 = Color3.new(1,1,1)
searchBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", searchBtn)

local applyBtn = Instance.new("TextButton", frame)
applyBtn.Size = UDim2.new(1,-40,0,35)
applyBtn.Position = UDim2.new(0,20,0,175)
applyBtn.Text = "APPLY TO ME"
applyBtn.BackgroundColor3 = Color3.fromRGB(70,160,120)
applyBtn.TextColor3 = Color3.new(1,1,1)
applyBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyBtn)

local resetBtn = Instance.new("TextButton", frame)
resetBtn.Size = UDim2.new(1,-40,0,30)
resetBtn.Position = UDim2.new(0,20,0,215)
resetBtn.Text = "RESET AVATAR"
resetBtn.BackgroundColor3 = Color3.fromRGB(120,120,120)
resetBtn.TextColor3 = Color3.new(1,1,1)
resetBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", resetBtn)

--================ LOGIC =================

searchBtn.MouseButton1Click:Connect(function()
	if box.Text == "" then return end
	status.Text = "กำลังค้นหา..."

	task.spawn(function()
		local userId
		local ok1 = pcall(function()
			userId = resolveUserId(box.Text)
		end)
		if not ok1 or not userId then
			status.Text = "❌ ไม่พบผู้เล่น"
			return
		end

		local desc
		local ok2 = pcall(function()
			desc = fetchDescription(userId)
		end)
		if not ok2 or not desc then
			status.Text = "❌ โหลด Avatar ไม่ได้"
			return
		end

		lastTargetDescription = desc
		status.Text = "✔ พบ Avatar แล้ว"
	end)
end)

applyBtn.MouseButton1Click:Connect(function()
	if not lastTargetDescription then
		status.Text = "⚠️ ยังไม่ได้ Search"
		return
	end
	applyDescription(lastTargetDescription)
	status.Text = "✔ ใส่ Avatar แล้ว"
end)

resetBtn.MouseButton1Click:Connect(function()
	if savedDescription then
		applyDescription(savedDescription)
		status.Text = "↩️ กลับ Avatar เดิม"
	end
end)
