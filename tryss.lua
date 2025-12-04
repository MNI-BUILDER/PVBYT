-- 🔥 NEW GAME UI AUTO-MANAGER (Based on previous system)
-- Scans for UIs at Main.Gears and Main.Seeds, attaches auto-scroll + layout logic

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------
-- CONFIG
---------------------------------------
local UI_PARENT_NAME = "Main" -- Parent where UI Panels exist
local UI_TARGETS = { "Gears", "Seeds" }

local UI_SCALE = 0.76
local UI_PADDING = 20
local SCAN_RATE = 1
local SCROLL_SPEED = 0.1
local SCROLL_PAUSE_TIME = 1.5

---------------------------------------
-- DEBUG (toggle)
---------------------------------------
local function debug(...)
	-- print("[AUTO UI]", ...)
end

---------------------------------------
-- Detect Main UI container
---------------------------------------
local Main = playerGui:WaitForChild(UI_PARENT_NAME)

local foundUIs = {}
local function registerUI(ui)
	if not table.find(foundUIs, ui) then
		table.insert(foundUIs, ui)
		debug("UI Registered:", ui.Name)
	end
end

for _, name in ipairs(UI_TARGETS) do
	local found = Main:FindFirstChild(name)
	if found then
		registerUI(found)
	end
end

-- Listen for new UI in Main
Main.ChildAdded:Connect(function(child)
	if table.find(UI_TARGETS, child.Name) then
		registerUI(child)
	end
end)


---------------------------------------
-- AUTO POSITION LOGIC
---------------------------------------
local layoutPositions = {
	{anchor = Vector2.new(0, 0), position = UDim2.new(0, UI_PADDING, 0, UI_PADDING)},
	{anchor = Vector2.new(1, 0), position = UDim2.new(1, -UI_PADDING, 0, UI_PADDING)},
}

local function updateUILayout()
	local camera = workspace.CurrentCamera
	if not camera then return end

	local viewport = camera.ViewportSize
	local uiWidth = math.floor(viewport.X * 0.30)
	local uiHeight = math.floor(viewport.Y * 0.50)

	for index, ui in ipairs(foundUIs) do
		local settings = layoutPositions[((index - 1) % #layoutPositions) + 1]

		for _, item in ipairs(ui:GetChildren()) do
			if item:IsA("Frame") or item:IsA("ImageLabel") or item:IsA("ScrollingFrame") then
				item.AnchorPoint = settings.anchor
				item.Position = settings.position
				item.Size = UDim2.new(0, uiWidth, 0, uiHeight)

				local scale = item:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", item)
				scale.Scale = UI_SCALE
			end
		end
	end
end

updateUILayout()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateUILayout)

---------------------------------------
-- SCROLLING SYSTEM
---------------------------------------
local managedFrames = {}

local function addScrollingFrame(frame)
	for _, f in ipairs(managedFrames) do
		if f.frame == frame then return end
	end

	table.insert(managedFrames, {
		frame = frame,
		lay = frame:FindFirstChildOfClass("UIListLayout") or frame:FindFirstChildOfClass("UIGridLayout")
	})

	frame.ScrollingEnabled = true
	frame.ScrollBarThickness = 8
	debug("Scrolling Attached:", frame:GetFullName())
end

local function scanScrollingFrames()
	for _, ui in ipairs(foundUIs) do
		for _, d in ipairs(ui:GetDescendants()) do
			if d:IsA("ScrollingFrame") then
				addScrollingFrame(d)
			end
		end
	end
end

scanScrollingFrames()

task.spawn(function()
	while true do
		scanScrollingFrames()
		task.wait(SCAN_RATE)
	end
end)


---------------------------------------
-- AUTO SCROLL BEHAVIOR
---------------------------------------
local scrollDirection = 1
local scrollProgress = 0
local paused = false
local pauseTimer = 0

local function getContentSize(entry)
	if entry.lay then return entry.lay.AbsoluteContentSize.Y end
	return entry.frame.CanvasSize.Y.Offset
end

local function getMaxScroll(entry)
	return math.max(0, getContentSize(entry) - entry.frame.AbsoluteSize.Y)
end

RunService.RenderStepped:Connect(function(dt)
	if paused or #managedFrames == 0 then return end

	scrollProgress += dt * SCROLL_SPEED * scrollDirection

	if scrollProgress >= 1 then
		scrollProgress = 1
		paused = true
	elseif scrollProgress <= 0 then
		scrollProgress = 0
		paused = true
	end

	if paused then
		task.delay(SCROLL_PAUSE_TIME, function()
			scrollDirection *= -1
			paused = false
		end)
	end

	for _, entry in ipairs(managedFrames) do
		local maxScroll = getMaxScroll(entry)
		if maxScroll > 0 then
			entry.frame.CanvasPosition = Vector2.new(0, math.clamp(scrollProgress * maxScroll, 0, maxScroll))
		end
	end
end)


debug("📦 NEW UI AUTO-MANAGER READY.")
