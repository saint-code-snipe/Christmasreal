-- Pengaturan Variabel Global
getgenv().UnwrapOn = false
getgenv().GrabOn = false
getgenv().AutoGiftOpen = false
getgenv().AutoBuyOn = false
getgenv().AutoBuyAny = true
getgenv().AntiRagdollOn = false

-- Daftar Target Brainrots dengan Asset ID Gambar
local BrainrotTargets = {
	{ Name = "Renito Cabinito", ImageId = "rbxassetid://83372587454565", Selected = true },
	{ Name = "Jolletti Tualetti", ImageId = "rbxassetid://82915827308667", Selected = true },
	{ Name = "Festivora", ImageId = "rbxassetid://88575207980757", Selected = true },
	{ Name = "Santa Jockey", ImageId = "rbxassetid://80933948879112", Selected = true },
	{ Name = "Snowfanto Elefanto", ImageId = "rbxassetid://122821492626520", Selected = true },
	{ Name = "Giftini Spyderini", ImageId = "rbxassetid://135635914612413", Selected = true },
	{ Name = "Star Lucky Block", ImageId = "rbxassetid://84163689922208", Selected = true }
}

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Hapus UI lama jika sudah ada
if CoreGui:FindFirstChild("ChocolaAutoGiftUI") then
	CoreGui.ChocolaAutoGiftUI:Destroy()
end

local UI_WIDTH = 228
local UI_HEIGHT = 312

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChocolaAutoGiftUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- Frame Utama (Latar Putih)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(248, 250, 252)
MainFrame.Position = UDim2.new(0.5, -math.floor(UI_WIDTH / 2), 0.5, -math.floor(UI_HEIGHT / 2))
MainFrame.Size = UDim2.new(0, UI_WIDTH, 0, UI_HEIGHT)
MainFrame.Active = true
MainFrame.ClipsDescendants = true

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 9)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(220, 175, 55)
MainStroke.Thickness = 1.8

-- Wadah Efek Salju Berjatuhan di UI Warna Putih (Dari Atas Sampai Bawah)
local SnowLayer = Instance.new("Frame")
SnowLayer.Name = "SnowLayer"
SnowLayer.Parent = MainFrame
SnowLayer.BackgroundTransparency = 1
SnowLayer.Position = UDim2.new(0, 0, 0, 0)
SnowLayer.Size = UDim2.new(1, 0, 1, 0)
SnowLayer.ZIndex = 2
SnowLayer.ClipsDescendants = true

-- UI Tersembunyi (Drawer) untuk Auto Buy Brainrot
local AutoBuyDrawer = Instance.new("Frame")
AutoBuyDrawer.Name = "AutoBuyDrawer"
AutoBuyDrawer.Parent = ScreenGui
AutoBuyDrawer.BackgroundColor3 = Color3.fromRGB(20, 24, 22)
AutoBuyDrawer.Position = UDim2.new(0.5, math.floor(UI_WIDTH / 2) + 8, 0.5, -math.floor(UI_HEIGHT / 2))
AutoBuyDrawer.Size = UDim2.new(0, 164, 0, 236)
AutoBuyDrawer.Visible = false
AutoBuyDrawer.Active = true
AutoBuyDrawer.ZIndex = 20
Instance.new("UICorner", AutoBuyDrawer).CornerRadius = UDim.new(0, 8)

local DrawerStroke = Instance.new("UIStroke", AutoBuyDrawer)
DrawerStroke.Color = Color3.fromRGB(220, 175, 55)
DrawerStroke.Thickness = 1.5

local DrawerHeader = Instance.new("Frame")
DrawerHeader.Parent = AutoBuyDrawer
DrawerHeader.BackgroundColor3 = Color3.fromRGB(95, 18, 24)
DrawerHeader.Size = UDim2.new(1, 0, 0, 24)
DrawerHeader.BorderSizePixel = 0
DrawerHeader.ZIndex = 21
Instance.new("UICorner", DrawerHeader).CornerRadius = UDim.new(0, 8)

local DrawerTitle = Instance.new("TextLabel")
DrawerTitle.Parent = DrawerHeader
DrawerTitle.BackgroundTransparency = 1
DrawerTitle.Position = UDim2.new(0, 8, 0, 0)
DrawerTitle.Size = UDim2.new(1, -28, 1, 0)
DrawerTitle.Font = Enum.Font.GothamBlack
DrawerTitle.Text = "AUTO BUY"
DrawerTitle.TextColor3 = Color3.fromRGB(255, 225, 115)
DrawerTitle.TextSize = 8.5
DrawerTitle.TextXAlignment = Enum.TextXAlignment.Left
DrawerTitle.ZIndex = 22

local CloseDrawerBtn = Instance.new("TextButton")
CloseDrawerBtn.Parent = DrawerHeader
CloseDrawerBtn.BackgroundColor3 = Color3.fromRGB(165, 30, 38)
CloseDrawerBtn.Position = UDim2.new(1, -20, 0.5, -7)
CloseDrawerBtn.Size = UDim2.new(0, 14, 0, 14)
CloseDrawerBtn.Font = Enum.Font.GothamBold
CloseDrawerBtn.Text = "x"
CloseDrawerBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseDrawerBtn.TextSize = 10
CloseDrawerBtn.ZIndex = 22
Instance.new("UICorner", CloseDrawerBtn).CornerRadius = UDim.new(0, 4)

local ToggleAutoBuyBtn = Instance.new("TextButton")
ToggleAutoBuyBtn.Parent = AutoBuyDrawer
ToggleAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
ToggleAutoBuyBtn.Position = UDim2.new(0, 8, 0, 32)
ToggleAutoBuyBtn.Size = UDim2.new(1, -16, 0, 22)
ToggleAutoBuyBtn.Font = Enum.Font.GothamBold
ToggleAutoBuyBtn.Text = "AUTO BUY: OFF"
ToggleAutoBuyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleAutoBuyBtn.TextSize = 8.5
ToggleAutoBuyBtn.ZIndex = 22
Instance.new("UICorner", ToggleAutoBuyBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", ToggleAutoBuyBtn).Color = Color3.fromRGB(220, 175, 55)

local ToggleBuyAnyBtn = Instance.new("TextButton")
ToggleBuyAnyBtn.Parent = AutoBuyDrawer
ToggleBuyAnyBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
ToggleBuyAnyBtn.Position = UDim2.new(0, 8, 0, 60)
ToggleBuyAnyBtn.Size = UDim2.new(1, -16, 0, 22)
ToggleBuyAnyBtn.Font = Enum.Font.GothamBold
ToggleBuyAnyBtn.Text = "MODE: ALL BRAINROT (ON)"
ToggleBuyAnyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBuyAnyBtn.TextSize = 8
ToggleBuyAnyBtn.ZIndex = 22
Instance.new("UICorner", ToggleBuyAnyBtn).CornerRadius = UDim.new(0, 6)

local ToggleAntiRagdollBtn = Instance.new("TextButton")
ToggleAntiRagdollBtn.Parent = AutoBuyDrawer
ToggleAntiRagdollBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
ToggleAntiRagdollBtn.Position = UDim2.new(0, 8, 0, 88)
ToggleAntiRagdollBtn.Size = UDim2.new(1, -16, 0, 22)
ToggleAntiRagdollBtn.Font = Enum.Font.GothamBold
ToggleAntiRagdollBtn.Text = "ANTI RAGDOLL: OFF"
ToggleAntiRagdollBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleAntiRagdollBtn.TextSize = 8
ToggleAntiRagdollBtn.ZIndex = 22
Instance.new("UICorner", ToggleAntiRagdollBtn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", ToggleAntiRagdollBtn).Color = Color3.fromRGB(220, 175, 55)

local AutoBuyInfo = Instance.new("TextLabel")
AutoBuyInfo.Parent = AutoBuyDrawer
AutoBuyInfo.BackgroundColor3 = Color3.fromRGB(15, 18, 16)
AutoBuyInfo.Position = UDim2.new(0, 8, 0, 116)
AutoBuyInfo.Size = UDim2.new(1, -16, 1, -124)
AutoBuyInfo.Font = Enum.Font.Gotham
AutoBuyInfo.Text = "Auto buy khusus Brainrot tanpa menyembunyikan prompt Ambil / Sell di base."
AutoBuyInfo.TextColor3 = Color3.fromRGB(210, 220, 215)
AutoBuyInfo.TextSize = 8
AutoBuyInfo.TextWrapped = true
AutoBuyInfo.ZIndex = 22
Instance.new("UICorner", AutoBuyInfo).CornerRadius = UDim.new(0, 6)

local function syncDrawerPosition()
	if AutoBuyDrawer.Visible then
		AutoBuyDrawer.Position = UDim2.new(
			0,
			MainFrame.AbsolutePosition.X + MainFrame.AbsoluteSize.X + 8,
			0,
			MainFrame.AbsolutePosition.Y
		)
	end
end

-- Dragging yang stabil berbasis UserInputService
do
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	local function update(input)
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
		syncDrawerPosition()
	end

	MainFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	MainFrame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

-- Header Merah Tua
local Header = Instance.new("Frame")
Header.Parent = MainFrame
Header.BackgroundColor3 = Color3.fromRGB(95, 18, 24)
Header.Size = UDim2.new(1, 0, 0, 26)
Header.BorderSizePixel = 0
Header.ZIndex = 5
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 9)

local StatusDot = Instance.new("Frame")
StatusDot.Parent = Header
StatusDot.BackgroundColor3 = Color3.fromRGB(60, 220, 110)
StatusDot.Position = UDim2.new(0, 8, 0.5, -3.5)
StatusDot.Size = UDim2.new(0, 7, 0, 7)
StatusDot.ZIndex = 6
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Parent = Header
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 18, 0, 0)
TitleLabel.Size = UDim2.new(1, -76, 1, 0)
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.Text = "CHRISTMAS EVENT"
TitleLabel.TextColor3 = Color3.fromRGB(255, 225, 115)
TitleLabel.TextSize = 8
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 6

local OpenAutoBuyBtn = Instance.new("TextButton")
OpenAutoBuyBtn.Name = "OpenAutoBuyBtn"
OpenAutoBuyBtn.Parent = Header
OpenAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
OpenAutoBuyBtn.Position = UDim2.new(1, -58, 0.5, -8)
OpenAutoBuyBtn.Size = UDim2.new(0, 34, 0, 16)
OpenAutoBuyBtn.Font = Enum.Font.GothamBold
OpenAutoBuyBtn.Text = "BUY"
OpenAutoBuyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenAutoBuyBtn.TextSize = 8
OpenAutoBuyBtn.ZIndex = 6
Instance.new("UICorner", OpenAutoBuyBtn).CornerRadius = UDim.new(0, 4)

local MinBtn = Instance.new("TextButton")
MinBtn.Parent = Header
MinBtn.BackgroundColor3 = Color3.fromRGB(165, 30, 38)
MinBtn.Position = UDim2.new(1, -21, 0.5, -8)
MinBtn.Size = UDim2.new(0, 15, 0, 16)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 12
MinBtn.ZIndex = 6
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		MainFrame:TweenSize(UDim2.new(0, UI_WIDTH, 0, 26), "Out", "Quad", 0.2, true)
		MinBtn.Text = "+"
	else
		MainFrame:TweenSize(UDim2.new(0, UI_WIDTH, 0, UI_HEIGHT), "Out", "Quad", 0.2, true)
		MinBtn.Text = "-"
	end
end)

OpenAutoBuyBtn.MouseButton1Click:Connect(function()
	AutoBuyDrawer.Visible = not AutoBuyDrawer.Visible
	syncDrawerPosition()
end)

CloseDrawerBtn.MouseButton1Click:Connect(function()
	AutoBuyDrawer.Visible = false
end)

ToggleAutoBuyBtn.MouseButton1Click:Connect(function()
	getgenv().AutoBuyOn = not getgenv().AutoBuyOn
	if getgenv().AutoBuyOn then
		ToggleAutoBuyBtn.Text = "AUTO BUY: ON"
		ToggleAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
		OpenAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	else
		ToggleAutoBuyBtn.Text = "AUTO BUY: OFF"
		ToggleAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
		OpenAutoBuyBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
	end
end)

ToggleBuyAnyBtn.MouseButton1Click:Connect(function()
	getgenv().AutoBuyAny = not getgenv().AutoBuyAny
	if getgenv().AutoBuyAny then
		ToggleBuyAnyBtn.Text = "MODE: ALL BRAINROT (ON)"
		ToggleBuyAnyBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
	else
		ToggleBuyAnyBtn.Text = "MODE: SELECTED ONLY"
		ToggleBuyAnyBtn.BackgroundColor3 = Color3.fromRGB(95, 75, 20)
	end
end)

local function getUprightCFrame(cf)
	local look = cf.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 1e-4 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end
	return CFrame.lookAt(cf.Position, cf.Position + flatLook, Vector3.new(0, 1, 0))
end

local function applyHumanoidRagdollGuard(humanoid, hrp)
	if humanoid then
		pcall(function()
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not getgenv().AntiRagdollOn)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, not getgenv().AntiRagdollOn)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not getgenv().AntiRagdollOn)
			humanoid.PlatformStand = false
			if getgenv().AntiRagdollOn then
				local st = humanoid:GetState()
				if st == Enum.HumanoidStateType.Ragdoll
					or st == Enum.HumanoidStateType.Physics
					or st == Enum.HumanoidStateType.FallingDown then
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)
	end
	if hrp then
		pcall(function()
			if getgenv().AntiRagdollOn then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hrp.CFrame = getUprightCFrame(hrp.CFrame)
				hrp.Anchored = true
			else
				hrp.Anchored = false
			end
		end)
	end
end

local function clearKnockbackForces(char)
	if not char then
		return
	end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BodyVelocity")
			or obj:IsA("BodyThrust")
			or obj:IsA("BodyAngularVelocity")
			or obj:IsA("LinearVelocity")
			or obj:IsA("AngularVelocity")
			or obj:IsA("VectorForce") then
			pcall(function()
				if obj:IsA("LinearVelocity") or obj:IsA("AngularVelocity") or obj:IsA("VectorForce") then
					obj.Enabled = false
				else
					obj:Destroy()
				end
			end)
		end
	end
end

local function bindCharacterAntiRagdoll(char)
	if not char then
		return
	end
	local hrp = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	local humanoid = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	if humanoid or hrp then
		applyHumanoidRagdollGuard(humanoid, hrp)
	end
	if humanoid then
		humanoid.StateChanged:Connect(function(_, newState)
			if not getgenv().AntiRagdollOn then
				return
			end
			if newState == Enum.HumanoidStateType.Ragdoll
				or newState == Enum.HumanoidStateType.Physics
				or newState == Enum.HumanoidStateType.FallingDown then
				pcall(function()
					humanoid.PlatformStand = false
					humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
					if hrp then
						hrp.AssemblyLinearVelocity = Vector3.zero
						hrp.AssemblyAngularVelocity = Vector3.zero
						hrp.CFrame = getUprightCFrame(hrp.CFrame)
						hrp.Anchored = true
					end
				end)
			end
		end)
	end
end

if LocalPlayer.Character then
	task.spawn(bindCharacterAntiRagdoll, LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(bindCharacterAntiRagdoll)

ToggleAntiRagdollBtn.MouseButton1Click:Connect(function()
	getgenv().AntiRagdollOn = not getgenv().AntiRagdollOn
	if getgenv().AntiRagdollOn then
		ToggleAntiRagdollBtn.Text = "ANTI RAGDOLL: ON"
		ToggleAntiRagdollBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
	else
		ToggleAntiRagdollBtn.Text = "ANTI RAGDOLL: OFF"
		ToggleAntiRagdollBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
	end
	local char = LocalPlayer.Character
	if char then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		applyHumanoidRagdollGuard(humanoid, hrp)
		if getgenv().AntiRagdollOn then
			clearKnockbackForces(char)
		end
	end
end)

-- Menjaga karakter tetap tegak & tidak terdorong/terpental saat Anti Ragdoll aktif (tanpa scan workspace)
RunService.Heartbeat:Connect(function()
	if not getgenv().AntiRagdollOn then
		return
	end
	pcall(function()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			if humanoid.PlatformStand then
				humanoid.PlatformStand = false
			end
			local st = humanoid:GetState()
			if st == Enum.HumanoidStateType.Ragdoll
				or st == Enum.HumanoidStateType.Physics
				or st == Enum.HumanoidStateType.FallingDown then
				humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end
		if hrp then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
			hrp.CFrame = getUprightCFrame(hrp.CFrame)
			if not hrp.Anchored then
				hrp.Anchored = true
			end
		end
	end)
end)

-- Barisan Titik Warna-Warni
local DotsContainer = Instance.new("Frame")
DotsContainer.Parent = MainFrame
DotsContainer.BackgroundTransparency = 1
DotsContainer.Position = UDim2.new(0, 0, 0, 27)
DotsContainer.Size = UDim2.new(1, 0, 0, 7)
DotsContainer.ZIndex = 4

local DotsLayout = Instance.new("UIListLayout")
DotsLayout.Parent = DotsContainer
DotsLayout.FillDirection = Enum.FillDirection.Horizontal
DotsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
DotsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
DotsLayout.Padding = UDim.new(0, 6)

local dotColors = {
	Color3.fromRGB(235, 65, 65),
	Color3.fromRGB(50, 185, 85),
	Color3.fromRGB(230, 180, 35),
	Color3.fromRGB(180, 195, 210)
}
for i = 1, 14 do
	local d = Instance.new("Frame")
	d.Size = UDim2.new(0, 3, 0, 3)
	d.BackgroundColor3 = dotColors[((i - 1) % #dotColors) + 1]
	d.ZIndex = 4
	d.Parent = DotsContainer
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
end

-- Kontainer Isi
local ContentFrame = Instance.new("Frame")
ContentFrame.Parent = MainFrame
ContentFrame.BackgroundTransparency = 1
ContentFrame.Position = UDim2.new(0, 0, 0, 35)
ContentFrame.Size = UDim2.new(1, 0, 1, -35)
ContentFrame.ClipsDescendants = true
ContentFrame.ZIndex = 4

-- 1. BARIS ATAS: TOMBOL UNWRAP & GRAB
local UnwrapBtn = Instance.new("TextButton")
UnwrapBtn.Parent = ContentFrame
UnwrapBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
UnwrapBtn.Position = UDim2.new(0, 7, 0, 1)
UnwrapBtn.Size = UDim2.new(0.5, -9.5, 0, 23)
UnwrapBtn.Font = Enum.Font.GothamBold
UnwrapBtn.Text = "UNWRAP: OFF"
UnwrapBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
UnwrapBtn.TextSize = 8.5
UnwrapBtn.ZIndex = 5
Instance.new("UICorner", UnwrapBtn).CornerRadius = UDim.new(0, 6)
local UnwrapStroke = Instance.new("UIStroke", UnwrapBtn)
UnwrapStroke.Color = Color3.fromRGB(220, 175, 55)
UnwrapStroke.Thickness = 1

local GrabBtn = Instance.new("TextButton")
GrabBtn.Parent = ContentFrame
GrabBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
GrabBtn.Position = UDim2.new(0.5, 2.5, 0, 1)
GrabBtn.Size = UDim2.new(0.5, -9.5, 0, 23)
GrabBtn.Font = Enum.Font.GothamBold
GrabBtn.Text = "GRAB: OFF"
GrabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GrabBtn.TextSize = 8.5
GrabBtn.ZIndex = 5
Instance.new("UICorner", GrabBtn).CornerRadius = UDim.new(0, 6)
local GrabStroke = Instance.new("UIStroke", GrabBtn)
GrabStroke.Color = Color3.fromRGB(220, 175, 55)
GrabStroke.Thickness = 1

UnwrapBtn.MouseButton1Click:Connect(function()
	getgenv().UnwrapOn = not getgenv().UnwrapOn
	if getgenv().UnwrapOn then
		UnwrapBtn.Text = "UNWRAP: ON"
		UnwrapBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
	else
		UnwrapBtn.Text = "UNWRAP: OFF"
		UnwrapBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
	end
end)

GrabBtn.MouseButton1Click:Connect(function()
	getgenv().GrabOn = not getgenv().GrabOn
	if getgenv().GrabOn then
		GrabBtn.Text = "GRAB: ON"
		GrabBtn.BackgroundColor3 = Color3.fromRGB(34, 135, 65)
	else
		GrabBtn.Text = "GRAB: OFF"
		GrabBtn.BackgroundColor3 = Color3.fromRGB(115, 20, 28)
	end
end)

-- 2. BARIS TENGAH: AUTO GIFT OPEN
local AutoGiftBox = Instance.new("Frame")
AutoGiftBox.Parent = ContentFrame
AutoGiftBox.BackgroundColor3 = Color3.fromRGB(22, 38, 28)
AutoGiftBox.Position = UDim2.new(0, 7, 0, 28)
AutoGiftBox.Size = UDim2.new(1, -14, 0, 29)
AutoGiftBox.ZIndex = 5
Instance.new("UICorner", AutoGiftBox).CornerRadius = UDim.new(0, 6)
local AutoGiftStroke = Instance.new("UIStroke", AutoGiftBox)
AutoGiftStroke.Color = Color3.fromRGB(70, 110, 85)
AutoGiftStroke.Thickness = 1

local GiftIcon = Instance.new("Frame")
GiftIcon.Parent = AutoGiftBox
GiftIcon.BackgroundColor3 = Color3.fromRGB(215, 45, 55)
GiftIcon.Position = UDim2.new(0, 6, 0.5, -8)
GiftIcon.Size = UDim2.new(0, 16, 0, 16)
GiftIcon.ZIndex = 6
Instance.new("UICorner", GiftIcon).CornerRadius = UDim.new(0, 3)

local RibV = Instance.new("Frame")
RibV.Parent = GiftIcon
RibV.BackgroundColor3 = Color3.fromRGB(255, 215, 65)
RibV.BorderSizePixel = 0
RibV.Position = UDim2.new(0.5, -1.5, 0, 0)
RibV.Size = UDim2.new(0, 3, 1, 0)
RibV.ZIndex = 7

local RibH = Instance.new("Frame")
RibH.Parent = GiftIcon
RibH.BackgroundColor3 = Color3.fromRGB(255, 215, 65)
RibH.BorderSizePixel = 0
RibH.Position = UDim2.new(0, 0, 0.5, -1.5)
RibH.Size = UDim2.new(1, 0, 0, 3)
RibH.ZIndex = 7

local AutoGiftTitle = Instance.new("TextLabel")
AutoGiftTitle.Parent = AutoGiftBox
AutoGiftTitle.BackgroundTransparency = 1
AutoGiftTitle.Position = UDim2.new(0, 26, 0, 2)
AutoGiftTitle.Size = UDim2.new(1, -64, 0, 12)
AutoGiftTitle.Font = Enum.Font.GothamBold
AutoGiftTitle.Text = "Auto Gift Open"
AutoGiftTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoGiftTitle.TextSize = 9
AutoGiftTitle.TextXAlignment = Enum.TextXAlignment.Left
AutoGiftTitle.ZIndex = 6

local AutoGiftStatus = Instance.new("TextLabel")
AutoGiftStatus.Parent = AutoGiftBox
AutoGiftStatus.BackgroundTransparency = 1
AutoGiftStatus.Position = UDim2.new(0, 26, 0, 14)
AutoGiftStatus.Size = UDim2.new(1, -64, 0, 11)
AutoGiftStatus.Font = Enum.Font.Gotham
AutoGiftStatus.Text = "Stopped"
AutoGiftStatus.TextColor3 = Color3.fromRGB(185, 195, 190)
AutoGiftStatus.TextSize = 8
AutoGiftStatus.TextXAlignment = Enum.TextXAlignment.Left
AutoGiftStatus.ZIndex = 6

local SwitchBtn = Instance.new("TextButton")
SwitchBtn.Parent = AutoGiftBox
SwitchBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
SwitchBtn.Position = UDim2.new(1, -34, 0.5, -6.5)
SwitchBtn.Size = UDim2.new(0, 28, 0, 13)
SwitchBtn.Text = ""
SwitchBtn.ZIndex = 6
Instance.new("UICorner", SwitchBtn).CornerRadius = UDim.new(1, 0)

local SwitchKnob = Instance.new("Frame")
SwitchKnob.Parent = SwitchBtn
SwitchKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SwitchKnob.Position = UDim2.new(0, 2, 0.5, -4.5)
SwitchKnob.Size = UDim2.new(0, 9, 0, 9)
SwitchKnob.ZIndex = 7
Instance.new("UICorner", SwitchKnob).CornerRadius = UDim.new(1, 0)

SwitchBtn.MouseButton1Click:Connect(function()
	getgenv().AutoGiftOpen = not getgenv().AutoGiftOpen
	if getgenv().AutoGiftOpen then
		AutoGiftStatus.Text = "Running"
		AutoGiftStatus.TextColor3 = Color3.fromRGB(85, 235, 130)
		TweenService:Create(SwitchBtn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(46, 204, 113) }):Play()
		TweenService:Create(SwitchKnob, TweenInfo.new(0.2), { Position = UDim2.new(1, -11, 0.5, -4.5) }):Play()
	else
		AutoGiftStatus.Text = "Stopped"
		AutoGiftStatus.TextColor3 = Color3.fromRGB(185, 195, 190)
		TweenService:Create(SwitchBtn, TweenInfo.new(0.2), { BackgroundColor3 = Color3.fromRGB(65, 65, 65) }):Play()
		TweenService:Create(SwitchKnob, TweenInfo.new(0.2), { Position = UDim2.new(0, 2, 0.5, -4.5) }):Play()
	end
end)

-- 3. KONTROL TARGET BRAINROTS
local ControlBar = Instance.new("Frame")
ControlBar.Parent = ContentFrame
ControlBar.BackgroundTransparency = 1
ControlBar.Position = UDim2.new(0, 7, 0, 61)
ControlBar.Size = UDim2.new(1, -14, 0, 18)
ControlBar.ZIndex = 5

local TodosBtn = Instance.new("TextButton")
TodosBtn.Parent = ControlBar
TodosBtn.BackgroundColor3 = Color3.fromRGB(28, 52, 38)
TodosBtn.Size = UDim2.new(0, 48, 1, 0)
TodosBtn.Font = Enum.Font.GothamBold
TodosBtn.Text = "All"
TodosBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TodosBtn.TextSize = 8.5
TodosBtn.ZIndex = 6
Instance.new("UICorner", TodosBtn).CornerRadius = UDim.new(0, 5)
Instance.new("UIStroke", TodosBtn).Color = Color3.fromRGB(85, 135, 100)

local NingunoBtn = Instance.new("TextButton")
NingunoBtn.Parent = ControlBar
NingunoBtn.BackgroundColor3 = Color3.fromRGB(28, 52, 38)
NingunoBtn.Position = UDim2.new(0, 51, 0, 0)
NingunoBtn.Size = UDim2.new(0, 52, 1, 0)
NingunoBtn.Font = Enum.Font.GothamBold
NingunoBtn.Text = "Clear"
NingunoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NingunoBtn.TextSize = 8.5
NingunoBtn.ZIndex = 6
Instance.new("UICorner", NingunoBtn).CornerRadius = UDim.new(0, 5)
Instance.new("UIStroke", NingunoBtn).Color = Color3.fromRGB(85, 135, 100)

local CountLabel = Instance.new("TextLabel")
CountLabel.Parent = ControlBar
CountLabel.BackgroundTransparency = 1
CountLabel.Position = UDim2.new(0, 107, 0, 0)
CountLabel.Size = UDim2.new(1, -107, 1, 0)
CountLabel.Font = Enum.Font.GothamBold
CountLabel.Text = "7/7 seleccionados"
CountLabel.TextColor3 = Color3.fromRGB(30, 41, 59)
CountLabel.TextSize = 8.5
CountLabel.TextXAlignment = Enum.TextXAlignment.Left
CountLabel.ZIndex = 6

-- 4. GRID KARTU TARGET BRAINROTS (LATAR HITAM PENUH, TANPA SALJU DI AREA TARGET)
local GridFrame = Instance.new("ScrollingFrame")
GridFrame.Parent = ContentFrame
GridFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
GridFrame.BackgroundTransparency = 0
GridFrame.Position = UDim2.new(0, 7, 0, 83)
GridFrame.Size = UDim2.new(1, -14, 1, -90)
GridFrame.CanvasSize = UDim2.new(0, 0, 0, 220)
GridFrame.ScrollBarThickness = 3
GridFrame.ScrollBarImageColor3 = Color3.fromRGB(220, 175, 55)
GridFrame.ZIndex = 6
Instance.new("UICorner", GridFrame).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", GridFrame).Color = Color3.fromRGB(220, 175, 55)

local GridPadding = Instance.new("UIPadding", GridFrame)
GridPadding.PaddingTop = UDim.new(0, 4)
GridPadding.PaddingLeft = UDim.new(0, 4)
GridPadding.PaddingRight = UDim.new(0, 4)
GridPadding.PaddingBottom = UDim.new(0, 4)

local GridLayout = Instance.new("UIGridLayout")
GridLayout.Parent = GridFrame
GridLayout.CellSize = UDim2.new(0, 66, 0, 74)
GridLayout.CellPadding = UDim2.new(0, 4, 0, 4)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder

GridLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	GridFrame.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 10)
end)

local cardUpdaters = {}

local function updateCounter()
	local selectedCount = 0
	for _, t in ipairs(BrainrotTargets) do
		if t.Selected then
			selectedCount += 1
		end
	end
	CountLabel.Text = selectedCount .. "/" .. #BrainrotTargets .. " seleccionados"
end

local function getInitials(name)
	local initials = ""
	for word in string.gmatch(name, "%S+") do
		initials ..= string.sub(word, 1, 1)
		if #initials >= 2 then
			break
		end
	end
	return string.upper(initials)
end

for idx, target in ipairs(BrainrotTargets) do
	local Card = Instance.new("TextButton")
	Card.Parent = GridFrame
	Card.LayoutOrder = idx
	Card.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
	Card.Text = ""
	Card.AutoButtonColor = false
	Card.ZIndex = 7
	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 6)

	local CardStroke = Instance.new("UIStroke", Card)
	CardStroke.Color = Color3.fromRGB(220, 175, 55)
	CardStroke.Thickness = 1.1

	local FallbackBadge = Instance.new("Frame")
	FallbackBadge.Parent = Card
	FallbackBadge.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	FallbackBadge.Position = UDim2.new(0.5, -22, 0, 3)
	FallbackBadge.Size = UDim2.new(0, 44, 0, 44)
	FallbackBadge.ZIndex = 7
	Instance.new("UICorner", FallbackBadge).CornerRadius = UDim.new(1, 0)
	local FallbackStroke = Instance.new("UIStroke", FallbackBadge)
	FallbackStroke.Color = Color3.fromRGB(220, 175, 55)
	FallbackStroke.Thickness = 1

	local FallbackText = Instance.new("TextLabel")
	FallbackText.Parent = FallbackBadge
	FallbackText.BackgroundTransparency = 1
	FallbackText.Size = UDim2.new(1, 0, 1, 0)
	FallbackText.Font = Enum.Font.GothamBlack
	FallbackText.Text = getInitials(target.Name)
	FallbackText.TextColor3 = Color3.fromRGB(255, 225, 115)
	FallbackText.TextSize = 13
	FallbackText.ZIndex = 8

	local ItemImg = Instance.new("ImageLabel")
	ItemImg.Name = "ItemImg"
	ItemImg.Parent = Card
	ItemImg.BackgroundTransparency = 1
	ItemImg.ImageTransparency = 0
	ItemImg.Position = UDim2.new(0.5, -22, 0, 3)
	ItemImg.Size = UDim2.new(0, 44, 0, 44)
	ItemImg.Image = target.ImageId
	ItemImg.ScaleType = Enum.ScaleType.Fit
	ItemImg.ZIndex = 8

	local function refreshImageVisual()
		local loaded = false
		pcall(function()
			loaded = (ItemImg.IsLoaded == true)
		end)
		if loaded then
			FallbackBadge.Visible = false
			ItemImg.Visible = true
		else
			FallbackBadge.Visible = true
		end
	end

	ItemImg:GetPropertyChangedSignal("IsLoaded"):Connect(function()
		refreshImageVisual()
	end)

	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ ItemImg })
		end)
		refreshImageVisual()
	end)

	refreshImageVisual()

	local OkBadge = Instance.new("TextLabel")
	OkBadge.Parent = Card
	OkBadge.BackgroundColor3 = Color3.fromRGB(225, 200, 95)
	OkBadge.Position = UDim2.new(1, -15, 0, 2)
	OkBadge.Size = UDim2.new(0, 13, 0, 13)
	OkBadge.Font = Enum.Font.GothamBlack
	OkBadge.Text = "OK"
	OkBadge.TextColor3 = Color3.fromRGB(20, 25, 20)
	OkBadge.TextSize = 7
	OkBadge.ZIndex = 9
	Instance.new("UICorner", OkBadge).CornerRadius = UDim.new(1, 0)

	local NameLbl = Instance.new("TextLabel")
	NameLbl.Parent = Card
	NameLbl.BackgroundTransparency = 1
	NameLbl.Position = UDim2.new(0, 2, 1, -24)
	NameLbl.Size = UDim2.new(1, -4, 0, 22)
	NameLbl.Font = Enum.Font.GothamBold
	NameLbl.Text = target.Name
	NameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	NameLbl.TextSize = 7
	NameLbl.TextWrapped = true
	NameLbl.ZIndex = 8

	local function refreshCard()
		if target.Selected then
			Card.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
			CardStroke.Color = Color3.fromRGB(220, 175, 55)
			OkBadge.BackgroundColor3 = Color3.fromRGB(225, 200, 95)
			OkBadge.Text = "OK"
		else
			Card.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
			CardStroke.Color = Color3.fromRGB(110, 110, 110)
			OkBadge.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
			OkBadge.Text = "OFF"
		end
	end

	refreshCard()

	Card.MouseButton1Click:Connect(function()
		target.Selected = not target.Selected
		refreshCard()
		updateCounter()
	end)

	table.insert(cardUpdaters, refreshCard)
end

updateCounter()

TodosBtn.MouseButton1Click:Connect(function()
	for _, t in ipairs(BrainrotTargets) do
		t.Selected = true
	end
	for _, fn in ipairs(cardUpdaters) do
		fn()
	end
	updateCounter()
end)

NingunoBtn.MouseButton1Click:Connect(function()
	for _, t in ipairs(BrainrotTargets) do
		t.Selected = false
	end
	for _, fn in ipairs(cardUpdaters) do
		fn()
	end
	updateCounter()
end)

-- =========================================================================
-- EFEK SALJU BIASA BERJATUHAN DI UI WARNA PUTIH (DARI ATAS SAMPAI BAWAH)
-- =========================================================================
task.spawn(function()
	while ScreenGui.Parent do
		if not isMinimized and SnowLayer.Parent then
			pcall(function()
				local flake = Instance.new("Frame")
				local size = math.random(4, 7)
				local startX = math.random(6, UI_WIDTH - 6)
				local driftX = startX + math.random(-12, 12)
				local duration = math.random(28, 46) / 10

				flake.AnchorPoint = Vector2.new(0.5, 0.5)
				flake.BackgroundColor3 = Color3.fromRGB(205, 225, 245)
				flake.BackgroundTransparency = math.random(10, 40) / 100
				flake.BorderSizePixel = 0
				flake.Position = UDim2.new(0, startX, 0, -size)
				flake.Size = UDim2.new(0, size, 0, size)
				flake.ZIndex = 2
				flake.Parent = SnowLayer

				local stroke = Instance.new("UIStroke", flake)
				stroke.Color = Color3.fromRGB(165, 195, 225)
				stroke.Thickness = 0.8
				stroke.Transparency = 0.35

				Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)

				local tween = TweenService:Create(
					flake,
					TweenInfo.new(duration, Enum.EasingStyle.Linear),
					{
						Position = UDim2.new(0, driftX, 1, size + 4),
						BackgroundTransparency = 0.9
					}
				)
				tween:Play()
				tween.Completed:Connect(function()
					if flake then
						flake:Destroy()
					end
				end)
			end)
		end
		task.wait(0.28)
	end
end)

-- =========================================================================
-- FUNGSI PENCARI ZONA PENGUMPULAN (COLLECTION ZONE) DI PANGKALAN PLAYER
-- =========================================================================
local function findMyCollectionZone()
	local myName = string.lower(LocalPlayer.Name or "")
	local myDisplayName = string.lower(LocalPlayer.DisplayName or "")
	local myPlot = nil

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("BillboardGui") then
			local txt = obj:IsA("TextLabel") and string.lower(obj.Text or "") or ""
			if string.find(txt, "pangkalan kamu", 1, true)
				or string.find(txt, "your base", 1, true)
				or (myName ~= "" and string.find(txt, myName, 1, true))
				or (myDisplayName ~= "" and string.find(txt, myDisplayName, 1, true)) then
				local curr = obj.Parent
				for _ = 1, 6 do
					if curr and curr ~= workspace then
						local lowerCurr = string.lower(curr.Name)
						if string.find(lowerCurr, "plot", 1, true)
							or string.find(lowerCurr, "base", 1, true)
							or curr.Parent == workspace then
							myPlot = curr
							break
						end
						curr = curr.Parent
					end
				end
				if myPlot then
					break
				end
			end
		end
	end

	local searchScope = myPlot or workspace
	local bestZone = nil
	local shortestBaseDist = math.huge
	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

	for _, part in ipairs(searchScope:GetDescendants()) do
		if part:IsA("BasePart") then
			local pName = string.lower(part.Name)
			local hasZoneText = false
			for _, child in ipairs(part:GetDescendants()) do
				if child:IsA("TextLabel") then
					local t = string.lower(child.Text or "")
					if string.find(t, "pengumpulan", 1, true) or string.find(t, "collect", 1, true) then
						hasZoneText = true
						break
					end
				end
			end

			if string.find(pName, "collect", 1, true)
				or string.find(pName, "delivery", 1, true)
				or string.find(pName, "zone", 1, true)
				or hasZoneText then
				if myPlot then
					return part.Position
				elseif hrp then
					local d = (hrp.Position - part.Position).Magnitude
					if d < shortestBaseDist then
						shortestBaseDist = d
						bestZone = part.Position
					end
				end
			end
		end
	end

	return bestZone
end

-- Fungsi Pathfinding untuk Naik Tangga Kayu Menuju Zona Pengumpulan
local isDelivering = false
local function walkViaStairsToZone(targetZonePos)
	if isDelivering then
		return
	end
	isDelivering = true

	task.spawn(function()
		pcall(function()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			if not hrp or not humanoid then
				return
			end

			local path = PathfindingService:CreatePath({
				AgentRadius = 2,
				AgentHeight = 5,
				AgentCanJump = true,
				WaypointSpacing = 4
			})
			path:ComputeAsync(hrp.Position, targetZonePos)

			if path.Status == Enum.PathStatus.Success then
				local waypoints = path:GetWaypoints()
				for _, wp in ipairs(waypoints) do
					if not getgenv().GrabOn or getgenv().UnwrapOn or getgenv().AutoGiftOpen then
						break
					end
					if wp.Action == Enum.PathWaypointAction.Jump then
						humanoid.Jump = true
					end
					humanoid:MoveTo(wp.Position)
					local timeout = 0
					while (hrp.Position - wp.Position).Magnitude > 3.5 and timeout < 150 do
						task.wait(0.1)
						timeout += 1
					end
				end
			else
				humanoid:MoveTo(targetZonePos)
			end
		end)
		task.wait(0.5)
		isDelivering = false
	end)
end

-- Cek apakah karakter sedang membawa Brainrot hasil Grab
local function isCarryingBrainrot(char)
	if not char then
		return false
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool then
		local toolName = string.lower(tool.Name)
		if not string.find(toolName, "bat", 1, true) and not string.find(toolName, "slap", 1, true) then
			return true
		end
	end
	for _, child in ipairs(char:GetChildren()) do
		if child:IsA("Model") and child.Name ~= "Hair" then
			return true
		end
	end
	return false
end

-- =========================================================================
-- LOOP UTAMA: UNWRAP / AUTO GIFT OPEN & GRAB TARGET (HANYA YANG OK)
-- =========================================================================
local function getCombinedPromptText(prompt)
	if not prompt or not prompt.Parent then
		return ""
	end
	local parts = {}
	pcall(function()
		table.insert(parts, string.lower(prompt.ActionText or ""))
		table.insert(parts, string.lower(prompt.ObjectText or ""))
		table.insert(parts, string.lower(prompt.Name or ""))

		local parent = prompt.Parent
		if parent then
			table.insert(parts, string.lower(parent.Name or ""))
			for _, desc in ipairs(parent:GetDescendants()) do
				if desc:IsA("TextLabel") or desc:IsA("TextButton") then
					table.insert(parts, string.lower(desc.Text or ""))
				end
			end
			if parent.Parent then
				for _, desc in ipairs(parent.Parent:GetDescendants()) do
					if desc:IsA("TextLabel") or desc:IsA("TextButton") then
						table.insert(parts, string.lower(desc.Text or ""))
					end
				end
			end
		end
	end)
	return table.concat(parts, " | ")
end

-- Memastikan hanya target yang Selected == true (OK) yang boleh di-steal, dan yang OFF tidak pernah dipicu
local function isTargetOkOnly(objText)
	local lowerObj = string.lower(objText or "")
	local matchedSelected = false
	for _, target in ipairs(BrainrotTargets) do
		local tName = string.lower(target.Name)
		if string.find(lowerObj, tName, 1, true) then
			if not target.Selected then
				return false
			end
			matchedSelected = true
		end
	end
	return matchedSelected
end

-- Mendeteksi prompt buka bungkus / hadiah secara lebih fleksibel
local function isGiftOpenPrompt(prompt)
	if not prompt or not prompt.Parent then
		return false
	end
	local action = ""
	local objectName = ""
	pcall(function()
		action = string.lower(prompt.ActionText or "")
		objectName = string.lower(prompt.ObjectText or "")
	end)
	local combined = getCombinedPromptText(prompt)

	local hasGiftWord = string.find(objectName, "hadiah", 1, true)
		or string.find(objectName, "santa", 1, true)
		or string.find(objectName, "bungkus", 1, true)
		or string.find(objectName, "present", 1, true)
		or string.find(objectName, "gift", 1, true)
		or string.find(objectName, "box", 1, true)
		or string.find(combined, "santa's present", 1, true)
		or string.find(combined, "hadiah santa", 1, true)
		or string.find(combined, "present", 1, true)
		or string.find(combined, "gift", 1, true)
		or string.find(combined, "hadiah", 1, true)
		or string.find(combined, "bungkus", 1, true)

	local hasOpenWord = string.find(action, "unwrap", 1, true)
		or string.find(action, "buka", 1, true)
		or string.find(action, "open", 1, true)
		or string.find(combined, "unwrap", 1, true)
		or string.find(combined, "buka bungkus", 1, true)
		or string.find(combined, "buka", 1, true)
		or string.find(combined, "open", 1, true)

	return hasGiftWord or hasOpenWord
end

local function getPromptWorldPos(prompt)
	if not prompt or not prompt.Parent then
		return nil
	end
	local pos = nil
	pcall(function()
		if prompt.Parent:IsA("BasePart") then
			pos = prompt.Parent.Position
		elseif prompt.Parent:IsA("Attachment") then
			pos = prompt.Parent.WorldPosition
		elseif prompt.Parent:IsA("Model") then
			if prompt.Parent.PrimaryPart then
				pos = prompt.Parent.PrimaryPart.Position
			else
				local part = prompt.Parent:FindFirstChildWhichIsA("BasePart", true)
				if part then
					pos = part.Position
				end
			end
		else
			local part = prompt.Parent:FindFirstChildWhichIsA("BasePart", true)
			if part then
				pos = part.Position
			end
		end
	end)
	return pos
end

local function triggerPromptSafely(prompt, delaySec)
	if not prompt or not prompt.Parent then
		return
	end
	local isEnabled = false
	local maxActDist = 12
	local holdDur = 0
	pcall(function()
		isEnabled = (prompt.Enabled == true)
		maxActDist = (prompt.MaxActivationDistance or 12) + 8
		holdDur = prompt.HoldDuration or 0
	end)
	if not isEnabled then
		return
	end

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local pos = getPromptWorldPos(prompt)
	if not hrp or not pos then
		return
	end
	if (hrp.Position - pos).Magnitude > maxActDist then
		return
	end

	pcall(function()
		prompt.RequiresLineOfSight = false
	end)

	local fired = false
	if typeof(fireproximityprompt) == "function" then
		pcall(function()
			fireproximityprompt(prompt)
			fired = true
		end)
	end

	pcall(function()
		prompt:InputHoldBegin()
	end)
	task.wait(math.max(0.05, holdDur))
	pcall(function()
		if prompt and prompt.Parent then
			prompt:InputHoldEnd()
		end
	end)

	if not fired then
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			local key = prompt.KeyboardKeyCode or Enum.KeyCode.E
			vim:SendKeyEvent(true, key, false, game)
			task.wait(0.03)
			vim:SendKeyEvent(false, key, false, game)
		end)
	end

	if delaySec and delaySec > 0 then
		task.wait(delaySec)
	end
end

local promptCooldowns = setmetatable({}, { __mode = "k" })
local busyPrompts = setmetatable({}, { __mode = "k" })
local UNWRAP_DELAY = 0.08
local STEAL_DELAY = 0.55
local SCAN_INTERVAL = 0.14
local lastGiftScan = 0
local lastStealScan = 0

-- Loop khusus Unwrap / Auto Gift Open (ringan dengan interval scan)
RunService.Heartbeat:Connect(function()
	local giftActive = (getgenv().UnwrapOn == true) or (getgenv().AutoGiftOpen == true)
	if not giftActive then
		return
	end

	local now = os.clock()
	if (now - lastGiftScan) < SCAN_INTERVAL then
		return
	end
	lastGiftScan = now

	pcall(function()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end

		local shortestDist = math.huge
		local bestGiftPrompt = nil

		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ProximityPrompt") then
				local okEnabled = false
				pcall(function()
					okEnabled = (obj.Enabled == true)
				end)
				if okEnabled and isGiftOpenPrompt(obj) then
					local targetPos = getPromptWorldPos(obj)
					if targetPos then
						local dist = (hrp.Position - targetPos).Magnitude
						if dist < shortestDist then
							shortestDist = dist
							bestGiftPrompt = obj
						end
					end
				end
			end
		end

		if bestGiftPrompt and not busyPrompts[bestGiftPrompt] then
			local lastFired = promptCooldowns[bestGiftPrompt] or 0
			local maxDist = 24
			pcall(function()
				maxDist = (bestGiftPrompt.MaxActivationDistance or 12) + 12
			end)

			if shortestDist <= maxDist and (now - lastFired) >= UNWRAP_DELAY then
				promptCooldowns[bestGiftPrompt] = now
				busyPrompts[bestGiftPrompt] = true

				task.spawn(function()
					pcall(function()
						triggerPromptSafely(bestGiftPrompt, UNWRAP_DELAY)
					end)
					busyPrompts[bestGiftPrompt] = nil
				end)
			end
		end
	end)
end)

-- Loop khusus Grab Target (diblokir otomatis saat Unwrap / Auto Gift Open aktif)
RunService.Heartbeat:Connect(function()
	local giftActive = (getgenv().UnwrapOn == true) or (getgenv().AutoGiftOpen == true)
	if giftActive or not getgenv().GrabOn then
		return
	end

	local now = os.clock()
	if (now - lastStealScan) < SCAN_INTERVAL then
		return
	end
	lastStealScan = now

	pcall(function()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if not hrp or not humanoid then
			return
		end

		if isCarryingBrainrot(char) then
			local zonePos = findMyCollectionZone()
			if zonePos and not isDelivering then
				walkViaStairsToZone(zonePos)
			end
			return
		end

		local shortestDist = math.huge
		local bestStealPrompt = nil

		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ProximityPrompt") then
				local okEnabled = false
				pcall(function()
					okEnabled = (obj.Enabled == true)
				end)
				if okEnabled then
					local action = ""
					local objectName = ""
					pcall(function()
						action = string.lower(obj.ActionText or "")
						objectName = string.lower(obj.ObjectText or "")
					end)
					local combined = getCombinedPromptText(obj)
					local validGrab = (action == "steal" or string.find(combined, "steal", 1, true))
						and isTargetOkOnly(combined ~= "" and combined or objectName)

					if validGrab then
						local targetPos = getPromptWorldPos(obj)
						if targetPos then
							local dist = (hrp.Position - targetPos).Magnitude
							if dist < shortestDist then
								shortestDist = dist
								bestStealPrompt = obj
							end
						end
					end
				end
			end
		end

		if bestStealPrompt and not busyPrompts[bestStealPrompt] then
			local lastFired = promptCooldowns[bestStealPrompt] or 0
			local maxDist = 20
			pcall(function()
				maxDist = (bestStealPrompt.MaxActivationDistance or 12) + 8
			end)

			if shortestDist <= maxDist and (now - lastFired) >= STEAL_DELAY then
				promptCooldowns[bestStealPrompt] = now
				busyPrompts[bestStealPrompt] = true

				task.spawn(function()
					pcall(function()
						triggerPromptSafely(bestStealPrompt, STEAL_DELAY)
					end)
					busyPrompts[bestStealPrompt] = nil
				end)
			end
		end
	end)
end)

-- =========================================================================
-- AUTO BUY INSTAN BRAINROT (PROMPT AMBIL / SELL TETAP TAMPIL & TIDAK DIPICU AUTO BUY)
-- =========================================================================
local NON_BRAINROT_PROMPT_KEYWORDS = {
	"toko",
	"shop",
	"robux",
	"koin",
	"coin",
	"plaza",
	"perdagangan",
	"trade",
	"teleport",
	"kalender",
	"advent",
	"buka",
	"open",
	"sell",
	"jual",
	"ambil",
	"take",
	"collect",
	"kumpulkan",
	"unwrap",
	"steal",
	"present",
	"gift",
	"bat",
	"slap",
	"wheel",
	"spin",
	"keberuntungan"
}

local function isNonBrainrotPrompt(prompt)
	local txt = getCombinedPromptText(prompt)
	for _, kw in ipairs(NON_BRAINROT_PROMPT_KEYWORDS) do
		if string.find(txt, kw, 1, true) then
			return true
		end
	end
	return false
end

local function isValidBrainrotBuyPrompt(obj)
	if not obj or not obj:IsA("ProximityPrompt") or not obj.Enabled then
		return false
	end
	if isNonBrainrotPrompt(obj) then
		return false
	end

	local objectName = string.lower(obj.ObjectText or "")
	local fullText = getCombinedPromptText(obj)

	if getgenv().AutoBuyAny then
		return true
	end

	return isTargetOkOnly(objectName)
		or isTargetOkOnly(fullText)
		or string.find(fullText, "brainrot", 1, true)
end

local function fireBuyPromptInstant(prompt)
	if not prompt or not prompt.Parent or not prompt.Enabled then
		return
	end
	pcall(function()
		prompt.RequiresLineOfSight = false
	end)

	if typeof(fireproximityprompt) == "function" then
		pcall(function()
			fireproximityprompt(prompt)
		end)
	end

	pcall(function()
		prompt:InputHoldBegin()
	end)
	task.wait(0.05)
	pcall(function()
		prompt:InputHoldEnd()
	end)
end

local buyCooldowns = setmetatable({}, { __mode = "k" })
local busyBuyPrompts = setmetatable({}, { __mode = "k" })
local INSTANT_BUY_COOLDOWN = 0.08
local lastBuyScan = 0

RunService.Heartbeat:Connect(function()
	if not getgenv().AutoBuyOn then
		return
	end

	local now = os.clock()
	if (now - lastBuyScan) < SCAN_INTERVAL then
		return
	end
	lastBuyScan = now

	pcall(function()
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end

		for _, obj in ipairs(workspace:GetDescendants()) do
			if isValidBrainrotBuyPrompt(obj) and not busyBuyPrompts[obj] then
				local lastBuy = buyCooldowns[obj] or 0
				if (now - lastBuy) >= INSTANT_BUY_COOLDOWN then
					local pos = getPromptWorldPos(obj)
					local maxDist = (obj.MaxActivationDistance or 12) + 12
					if pos and (hrp.Position - pos).Magnitude <= maxDist then
						buyCooldowns[obj] = now
						busyBuyPrompts[obj] = true
						task.spawn(function()
							fireBuyPromptInstant(obj)
							busyBuyPrompts[obj] = nil
						end)
					end
				end
			end
		end
	end)
end)
