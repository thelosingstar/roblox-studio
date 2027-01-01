local Players = game:GetService("Players")
local checkpoints = workspace:WaitForChild("Checkpoints")
local killbrick = workspace:WaitForChild("KillBricks")
local debounce = {}

game.Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	
	local stages = Instance.new("IntValue")
	stages.Name = "Stage"
	stages.Value = 0
	stages.Parent = leaderstats
	
	print("WORKING")
	
	player.CharacterAdded:Connect(function(character)
		local target = checkpoints:FindFirstChild(tostring(stages.Value))
		if target and target:IsA("BasePart") then
			character:PivotTo(target.CFrame + Vector3.new(0, 5, 0))
		end
	end)
end)

local function onKillBrickTouched(otherPart)
	local character = otherPart.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	
	if humanoid and humanoid.Health > 0 then
		humanoid.Health = 0
	end
end

for idx, brick in pairs(killbrick:GetDescendants()) do
	if brick:IsA("BasePart") then
		brick.Touched:Connect(onKillBrickTouched)
	end
end
for idx, checkpoint in pairs(checkpoints:GetChildren()) do
	local stageNumber = tonumber(checkpoint.Name)
	if checkpoint:IsA("BasePart") and stageNumber then 
		checkpoint.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player or debounce[player] then return end
			
			local leaderstats = player:FindFirstChild("leaderstats")
			local stage = leaderstats and leaderstats:FindFirstChild("Stage")
			if not stage then return end
			
			if stageNumber > stage.Value then
				debounce[player] = true
				stage.Value = stageNumber
				task.delay(0.5 , function()
					debounce[player] = nil
				end)
			end
		end)
	end
end

Players.PlayerRemoving:Connect(function(player)
	debounce[player] = nil
end)
