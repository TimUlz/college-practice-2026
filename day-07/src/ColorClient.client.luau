--!strict
local Input = game:GetService("UserInputService")
local Storage = game:GetService("ReplicatedStorage")
local Config = require(Storage:WaitForChild("GameConfig") :: ModuleScript)
local bindings: {[Enum.KeyCode]: RemoteEvent} = {
    [Enum.KeyCode.E] = Storage:WaitForChild("ChangeColor") :: RemoteEvent,
    [Enum.KeyCode.Q] = Storage:WaitForChild("ChangeColor2") :: RemoteEvent,
}
local last: {[Enum.KeyCode]: number} = {}

Input.InputBegan:Connect(function(input: InputObject, processed: boolean)
    if processed or Input:GetFocusedTextBox() then
        return
    end
    local key = input.KeyCode
    local event = bindings[key]
    if not event then
        return
    end
    local now = os.clock()
    local previous = last[key]
    if previous and now - previous < Config.INPUT_COOLDOWN then
        return
    end
    last[key] = now
    event:FireServer()
end)

-- Each Studio client logs only the colour it actually received from the server.
if game:GetService("RunService"):IsStudio() then
    for _, name in {"ColorBlock", "ColorBlock2"} do
        local part = workspace:WaitForChild(name) :: BasePart
        part:GetPropertyChangedSignal("Color"):Connect(function()
            print("[QuestView]", name, part.Color:ToHex())
        end)
    end
end
