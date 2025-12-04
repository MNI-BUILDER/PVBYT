-- =========================
-- DEBUG + FUNCTIONAL UI SCRIPT
-- =========================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local MAIN_UI = "HUD"
local TARGETS = {"Gears", "Seeds"}

print("🔍 UI Script Loaded. Searching for HUD...")

-- // GET HUD
local Hud = playerGui:WaitForChild(MAIN_UI, 5)

if Hud then
	print("✔ Found HUD:", Hud.Name)
else
	warn("❌ HUD NOT FOUND in PlayerGui. Script STOPPED.")
	return
end

local frames = {}

-- // FIND GEAR + SEEDS
for _, name in ipairs(TARGETS) do
	local frame = Hud:FindFirstChild(name)

	if frame then
		print("✔ Found UI Frame:", frame.Name)
		frame.Visible = true
		table.insert(frames, frame)
	else
		warn("⚠ Could NOT find:", name)
	end
end

if #frames == 0 then
	warn("❌ No valid UI frames found. Nothing to manage.")
	return
end


-- =========================
-- POSITIONING
-- =========================

local function updateLayout()
	local cam = workspace.CurrentCamera
	if not cam then return end

	local screen = cam.ViewportSize
	local width = (screen.X / 2) - 40
	local height = screen.Y * 0.9

	print("📐 Updating layout... Screen:", screen)

	for i, frame in ipairs(frames) do
		frame.Visible = true
		frame.Size = UDim2.new(0, width, 0, height)

		if i == 1 then
			frame.Position = UDim2.new(0, 20, 0.5, -height/2)
			print("⬅ Positioned:", frame.Name, "(LEFT)")
		else
			frame.Position = UDim2.new(1, -width - 20, 0.5, -height/2)
			print("➡ Positioned:", frame.Name, "(RIGHT)")
		end
	end
end

updateLayout()

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	print("📺 Screen resized — updating layout.")
	updateLayout()
end)


-- =========================
-- SCROLLING
-- =========================

local scrollFrames = {}

local function detectScrollingFrames()
	for _, f in ipairs(frames) do
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("ScrollingFrame") then
				if not table.find(scrollFrames, d) then
					table.insert(scrollFrames, d)
					d.ScrollingEnabled = true
					d.ScrollBarThickness = 6
					print("🧾 Registered scrolling frame:", d:GetFullName())
				end
			end
		end
	end
end

detectScrollingFrames()

task.spawn(function()
	while true do
		detectScrollingFrames()
		task.wait(1)
	end
end)


-- =========================
-- AUTO SCROLL ENGINE
-- =========================

local scroll = 0
local direction = 1
local SPEED = 0.06
local PAUSE_TIME = 1.2
local waiting = false

RunService.RenderStepped:Connect(function(dt)
	if waiting or #scrollFrames == 0 then return end

	scroll += direction * dt * SPEED

	if scroll >= 1 then
		scroll = 1
		waiting = true
		task.delay(PAUSE_TIME, function()
			waiting = false
			direction = -1
		end)
	elseif scroll <= 0 then
		scroll = 0
		waiting = true
		task.delay(PAUSE_TIME, function()
			waiting = false
			direction = 1
		end)
	end

	for _, sf in ipairs(scrollFrames) do
		local max = math.max(0, sf.AbsoluteCanvasSize.Y - sf.AbsoluteWindowSize.Y)
		sf.CanvasPosition = Vector2.new(0, max * scroll)
	end
end)

print("✅ UI Manager fully active.")
