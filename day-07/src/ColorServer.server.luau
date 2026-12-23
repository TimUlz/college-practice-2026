--!strict
local Players = game:GetService("Players")
local Storage = game:GetService("ReplicatedStorage")
local Config = require(Storage:WaitForChild("GameConfig") :: ModuleScript)
local Controller = require(script.Parent:WaitForChild("ColorController") :: ModuleScript)
local workspaceService = game:GetService("Workspace")

local function bind(remoteName: string, partName: string)
    local event = Storage:WaitForChild(remoteName) :: RemoteEvent
    local block = workspaceService:WaitForChild(partName) :: BasePart
    local controller = Controller.new(block, Config.COLORS, Config.COLOR_CHANGE_COOLDOWN)
    -- Clients request one step. The server chooses the target, colour and time.
    event.OnServerEvent:Connect(function(player: Player)
        local changed, index = controller.press(player, os.clock())
        if changed then
            print("[RobloxQuest]", player.Name, partName, "цвет", index)
        else
            print("[RobloxQuest]", player.Name, partName, "отклонено: интервал меньше 0,5 с")
        end
    end)
    Players.PlayerRemoving:Connect(controller.remove)
end

bind("ChangeColor", "ColorBlock")
bind("ChangeColor2", "ColorBlock2")
print("[RobloxQuest] Сервер готов. E — первый блок, Q — второй.")
