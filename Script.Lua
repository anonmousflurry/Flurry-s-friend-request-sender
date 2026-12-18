local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local me = Players.LocalPlayer

local looping, running = false, false
local lastTry = {}

local gui = Instance.new("ScreenGui")
gui.Name = "FriendGui"
gui.ResetOnSpawn = false
gui.Parent = me:WaitForChild("PlayerGui")

local function makeButton(text, y)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(160, 40)
	b.Position = UDim2.new(0, 10, 0.4, y)
	b.Text = text
	b.Parent = gui
	return b
end

local addBtn = makeButton("Add All", 0)
local loopBtn = makeButton("Loop: OFF", 45)

local function addAll()
	if running then return end
	running = true
	for _, p in ipairs(Players:GetPlayers()) do
		local id = p.UserId
		if p ~= me and p.Parent and id > 0
			and (not lastTry[id] or os.clock() - lastTry[id] >= 30) then
			local ok, friends = pcall(me.IsFriendsWith, me, id)
			if ok and not friends then
				lastTry[id] = os.clock()
				pcall(StarterGui.SetCore, StarterGui, "PromptSendFriendRequest", p)
				task.wait(4) -- time to answer the popup
			end
		end
	end
	running = false
end

addBtn.Activated:Connect(addAll)

loopBtn.Activated:Connect(function()
	looping = not looping
	loopBtn.Text = looping and "Loop: ON" or "Loop: OFF"
end)

task.spawn(function()
	while true do
		if looping then addAll() end
		task.wait(1)
	end
end)
