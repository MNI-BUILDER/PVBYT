-- PRO UI AUTO LAYOUT + AUTO SCROLL (NO CHILD RESIZE)
-- TARGET UI: Main.Gears + Main.Seeds

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-------------------------------------------------------
-- CONFIG
-------------------------------------------------------

local UI_PARENT = "Main"
local PANELS = { "Gears", "Seeds" }

local UI_PADDING = 20
local SCROLL_SPEED = 0.08
local WAIT_BEFORE_REVERSE = 1.3

-------------------------------------------------------
-- GET UI ROOT
-------------------------------------------------------

local Main = playerGui:WaitForChild(UI_PARENT)

local foundPanels = {}

for _, name in ipairs(PANELS) do
	local panel = Main:FindFirstChild(name)
	if panel then table.insert(foundPanels, panel) end
end

Main.ChildAdded:Connect(function(child)
	if table.find(PANELS, child.Name) then
		table.insert(foundPanels, child)
	end
end)

-------------------------------------------------------
-- POSITION PANELS (HALF SCREEN EACH)
-------------------------------------------------------

local function updateLayout()
	local camera = workspace.CurrentCamera
	if not camera then return end

	local size = camera.ViewportSize

	-- each UI takes HALF screen width
	local width = math.floor(size.X * 0.48)
	local height = math.floor(size.Y * 0.95)

	for i, panel in ipairs(foundPanels) do
		for _, ui in ipairs(panel:GetChildren()) do
			if ui:IsA("Frame") or ui:IsA("ImageLabel") or ui:IsA("ScrollingFrame") then
				
				ui.Size = UDim2.new(0, width, 0, height)

				if i == 1 then
					-- Left screen
					ui.AnchorPoint = Vector2.new(0, 0.5)
					ui.Position = UDim2.new(0, UI_PADDING, 0.5, 0)
				else
					-- Right screen
					ui.AnchorPoint = Vector2.new(1, 0.5)
					ui.Position = UDim2.new(1, -UI_PADDING, 0.5, 0)
				end

				-- DO NOT SCALE CHILDREN ANYMORE
			end
		end
	end
end

updateLayout()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)

-------------------------------------------------------
-- AUTO SCROLL SYSTEM
-------------------------------------------------------

local scrollingFrames = {}

local function registerScroll(frame)
	for _, info in ipairs(scrollingFrames) do
		if info.frame == frame then return end
	end

	table.insert(scrollingFrames, {
		frame = frame,
		layout = frame:FindFirstChildOfClass("UIListLayout") or frame:FindFirstChildOfClass("UIGridLayout")
	})

	frame.ScrollingEnabled = true
	frame.ScrollBarThickness = 6
end

local function scanForScrollingFrames()
	for _, panel in ipairs(foundPanels) do
		for _, d in ipairs(panel:GetDescendants()) do
			if d:IsA("ScrollingFrame") then registerScroll(d) end
		end
	end
end

scanForScrollingFrames()
task.spawn(function()
	while true do
		scanForScrollingFrames()
		task.wait(1)
	end
end)

-------------------------------------------------------
-- AUTOMATIC SMOOTH SCROLL
-------------------------------------------------------

local direction = 1
local progress = 0
local paused = false
local pauseTimer = 0

local function getMaxScroll(entry)
	local layoutSize = entry.layout and entry.layout.AbsoluteContentSize.Y or entry.frame.CanvasSize.Y.Offset
	return math.max(0, layoutSize - entry.frame.AbsoluteSize.Y)
end

RunService.RenderStepped:Connect(function(dt)
	if paused or #scrollingFrames == 0 then return end

	progress += dt * SCROLL_SPEED * direction

	if progress >= 1 then
		progress = 1
		paused = true
		task.delay(WAIT_BEFORE_REVERSE, function()
			paused = false
			direction = -1
		end)
	elseif progress <= 0 then
		progress = 0
		paused = true
		task.delay(WAIT_BEFORE_REVERSE, function()
			paused = false
			direction = 1
		end)
	end

	for _, entry in ipairs(scrollingFrames) do
		local maxScroll = getMaxScroll(entry)
		entry.frame.CanvasPosition = Vector2.new(0, math.clamp(progress * maxScroll, 0, maxScroll))
	end
end)
