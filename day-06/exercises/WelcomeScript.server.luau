--!strict
local block = game:GetService("Workspace"):WaitForChild("TestBlock") :: BasePart
print("Сервер RobloxQuest запущен")
task.wait(1)
block.Color = Color3.fromRGB(0, 190, 255)
block.Material = Enum.Material.Neon
warn("Цвет блока изменён", block.Name, block.Color)
block.Touched:Connect(function(other: BasePart)
    print("Касание", other.Name)
end)
