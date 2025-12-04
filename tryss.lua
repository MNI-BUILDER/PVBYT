-- 🔥 FINAL FIXED UI HANDLER (NO CHILD RESIZE, ONLY FRAME RESIZE)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-------------------------------------------------
-- CONFIG
-------------------------------------------------
local MAIN_UI = "HUD" -- you said main is HUD
local TARGET_FRAMES = { "Gears", "Seeds" }

local FRAME_PADDING = 20   -- gap from edges
local HEIGHT_PERCENT = 0.95 -- how tall the frames are

-------------------------------------------------
-- FIND UI
-------------------------------------------------
local Main = playerGui:WaitForChild(MAIN_UI)

local frames = {}

local function register(frame)
	if frame and frame:IsA("Frame") and table.find(TARGET_FRAMES, frame.Name) then
		if not table.find(frames, frame) then
			table.insert(frames, frame)
			frame.Visible = true
		end
	end
end

for _, name in ipairs(TARGET_FRAMES) do
	register(Main:FindFirstChild(name))
end

Main.ChildAdded:Connect(register)

-------------------------------------------------
-- LAYOUT (HALF SCREEN EACH)
-------------------------------------------------
local function applyLayout()
	local cam = workspace.CurrentCamera
	if not cam then return end

	local screen = cam.ViewportSize
	local frameWidth = (screen.X / 2) - (FRAME_PADDING * 2)
	local frameHeight = screen.Y * HEIGHT_PERCENT

	for i, frame in ipairs(frames) do
		frame.Visible = true
		frame.AnchorPoint = Vector2.new(i == 1 and 0 or 1, 0.5)
		
		frame.Size = UDim2.new(0, frameWidth, 0, frameHeight)

		if i == 1 then
			frame.Position = UDim2.new(0, FRAME_PADDING, 0.5, 0)       -- LEFT
		else
			frame.Position = UDim2.new(1, -FRAME_PADDING, 0.5, 0)     -- RIGHT
		end
	end
end

applyLayout()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(applyLayout)

-------------------------------------------------
-- AUTO SCROLL FOR SCROLLING FRAMES
-------------------------------------------------
local scrollingFrames = {}

local function trackScrollingFrames()
	for _, frame in ipairs(frames) do
		for _, child in ipairs(frame:GetDescendants()) do
			if child:IsA("ScrollingFrame") then
				if not table.find(scrollingFrames, child) then
					table.insert(scrollingFrames, child)
					child.ScrollingEnabled = true
				end
			end
		end
	end
end

trackScrollingFrames()

task.spawn(function()
	while true do
		trackScrollingFrames()
		task.wait(1)
	end
end)

-------------------------------------------------
-- SMOOTH AUTO SCROLL
-------------------------------------------------
local scrollDir = 1
local scrollVal = 0
local pause = false
local PAUSE_TIME = 1.4
local SPEED = 0.06

RunService.RenderStepped:Connect(function(dt)
	if pause then return end

	scrollVal += dt * SPEED * scrollDir

	for _, sf in ipairs(scrollingFrames) do
		local content = sf.AbsoluteCanvasSize.Y
		local maxScroll = math.max(0, content - sf.AbsoluteWindowSize.Y)

		if maxScroll > 0 then
			sf.CanvasPosition = Vector2.new(0, maxScroll * scrollVal)
		end
	end

	if scrollVal >= 1 then
		scrollVal = 1
		pause = true
		task.delay(PAUSE_TIME, function() pause = false; scrollDir = -1 end)

	elseif scrollVal <= 0 then
		scrollVal = 0
		pause = true
		task.delay(PAUSE_TIME, function() pause = false; scrollDir = 1 end)
	end
end)

print("✔ UI Applying Script Loaded Successfully.")
