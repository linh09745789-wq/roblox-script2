--// Angel.LOL (Fixed Dragging & Target Label)

local plrs = game:GetService("Players")
local run = game:GetService("RunService")
local uis = game:GetService("UserInputService")

local lp = plrs.LocalPlayer
local gui = lp:WaitForChild("PlayerGui")
local cam = workspace.CurrentCamera

local locked = false
local tgt = nil
local targetList = {"", "", "", "", ""}
local savedKey = "ANGEL_UI_POS"

-- Logic màu sắc
local function hsv(h,s,v)
	local i = math.floor(h*6)
	local f = h*6 - i
	local p = v*(1-s)
	local q = v*(1-f*s)
	local t = v*(1-(1-f)*s)
	i = i%6
	if i==0 then return Color3.new(v,t,p)
	elseif i==1 then return Color3.new(q,v,p)
	elseif i==2 then return Color3.new(p,v,t)
	elseif i==3 then return Color3.new(p,q,v)
	elseif i==4 then return Color3.new(t,p,v)
	else return Color3.new(v,p,q) end
end

local function alive(p)
	if not p or not p.Character then return false end
	local h = p.Character:FindFirstChildOfClass("Humanoid")
	return h and h.Health > 0
end

local function findMatch(input)
	if input == "" then return nil end
	for _, p in pairs(plrs:GetPlayers()) do
		if p ~= lp and string.find(string.lower(p.Name), input) then return p end
	end
	return nil
end

local function getTarget()
	for i = 1, 5 do
		local filter = targetList[i]
		if filter ~= "" then
			local p = findMatch(filter)
			if p and alive(p) then return p end
		end
	end
	return nil
end

local function makeUI()
	local scr = Instance.new("ScreenGui", gui)
	scr.Name = "ANGEL_UI"
	scr.ResetOnSpawn = false

	local mainFrame = Instance.new("Frame", scr)
	mainFrame.Size = UDim2.new(0, 210, 0, 60)
	mainFrame.BackgroundTransparency = 1
	local save = getshared and getshared(savedKey)
	mainFrame.Position = (save and typeof(save) == "UDim2") and save or UDim2.new(0, 15, 0, 15)

	-- THANH KÉO (Drag Bar)
	local dragBar = Instance.new("Frame", mainFrame)
	dragBar.Size = UDim2.new(1, 0, 0, 20)
	dragBar.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	dragBar.BorderSizePixel = 0
	local dragLabel = Instance.new("TextLabel", dragBar)
	dragLabel.Size = UDim2.new(1,0,1,0)
	dragLabel.Text = "MOVE HERE"
	dragLabel.TextColor3 = Color3.new(1,1,1)
	dragLabel.BackgroundTransparency = 1
	dragLabel.Font = Enum.Font.Code
	dragLabel.TextSize = 10

	local dragging, dragStart, startPos
	dragBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)

	uis.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	uis.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			if setshared then setshared(savedKey, mainFrame.Position) end
		end
	end)

	-- Các nút chức năng
	local btnContainer = Instance.new("Frame", mainFrame)
	btnContainer.Size = UDim2.new(1, 0, 0, 40)
	btnContainer.Position = UDim2.new(0, 0, 0, 20)
	btnContainer.BackgroundTransparency = 1

	local btn = Instance.new("TextButton", btnContainer)
	btn.Size = UDim2.new(0, 150, 0, 40)
	btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	btn.BorderColor3 = Color3.fromRGB(0, 120, 255)
	btn.BorderSizePixel = 3
	btn.Text = "Lock off"
	btn.TextColor3 = Color3.new(1, 1, 1)

	-- Nhãn hiển thị tên mục tiêu
	local lbl = Instance.new("TextLabel", btn)
	lbl.AnchorPoint = Vector2.new(0, 1)
	lbl.Position = UDim2.new(0, 5, 1, -2)
	lbl.Size = UDim2.new(1, -10, 0, 12)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
	lbl.Text = "No target"

	local toggleBtn = Instance.new("TextButton", btnContainer)
	toggleBtn.Size = UDim2.new(0, 50, 0, 40)
	toggleBtn.Position = UDim2.new(0, 160, 0, 0)
	toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	toggleBtn.Text = "Hide"
	
	local inputContainer = Instance.new("Frame", mainFrame)
	inputContainer.Size = UDim2.new(1, 0, 0, 130)
	inputContainer.Position = UDim2.new(0, 0, 0, 60)
	inputContainer.BackgroundTransparency = 1

	toggleBtn.MouseButton1Click:Connect(function()
		inputContainer.Visible = not inputContainer.Visible
		toggleBtn.Text = inputContainer.Visible and "Hide" or "Show"
	end)

	for i = 1, 5 do
		local box = Instance.new("TextBox", inputContainer)
		box.Size = UDim2.new(1, 0, 0, 22)
		box.Position = UDim2.new(0, 0, 0, (i - 1) * 26)
		box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		box.BorderColor3 = Color3.fromRGB(0, 120, 255)
		box.Text = ""
		box.PlaceholderText = "Target " .. i
		box.TextColor3 = Color3.new(1, 1, 1)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			targetList[i] = string.lower(string.gsub(box.Text, "%s+", ""))
		end)
	end

	btn.MouseButton1Click:Connect(function()
		locked = not locked
		btn.Text = locked and "Lock on" or "Lock off"
		tgt = locked and getTarget() or nil
		lbl.Text = (locked and tgt) and ("Target: " .. tgt.Name) or "No target"
	end)

	run.RenderStepped:Connect(function()
		local h = (tick() * 0.25) % 1
		btn.TextColor3 = hsv(h, 1, 1)
		if locked then
			if not tgt or not alive(tgt) then 
				tgt = getTarget() 
				lbl.Text = (tgt) and ("Target: " .. tgt.Name) or "No target"
			end
			if tgt and alive(tgt) then
				local hum = tgt.Character:FindFirstChildOfClass("Humanoid")
				local hrp = tgt.Character:FindFirstChild("HumanoidRootPart")
				if hrp and hum then
					cam.CFrame = CFrame.new(cam.CFrame.Position, hrp.Position + Vector3.new(0, (hum.RigType == Enum.HumanoidRigType.R15 and 2.25 or 2.0), 0))
				end
			end
		end
	end)
end

makeUI()
