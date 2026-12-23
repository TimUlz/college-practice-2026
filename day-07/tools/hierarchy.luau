-- Inspect the saved place itself. Preserve gameplay objects, group art by model.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local game = r.deserializePlace(fs.readFile("RobloxQuest.rbxl"))
local rows = {
    "# Структура RobloxQuest.rbxl",
    "",
    "Выгрузка из бинарного файла. Для декораций Garden приведено только общее число деталей. Обновить список можно командой `lune run tools/hierarchy`.",
    "",
    "| Путь | Класс | Свойства |",
    "|---|---|---|",
}
local function tree(inst, path)
    local note = ""
    if inst:IsA("BasePart") then
        local p = inst.CFrame.Position
        note = string.format("(%g, %g, %g) · Anchored %s · CanCollide %s",p.X,p.Y,p.Z,tostring(inst.Anchored),tostring(inst.CanCollide))
    elseif inst:IsA("Model") and inst.PrimaryPart then
        note = "PrimaryPart = " .. inst.PrimaryPart.Name
    elseif inst == game.Workspace.Garden then
        local count = 0
        for _, piece in inst:GetDescendants() do
            if piece:IsA("BasePart") then count += 1 end
        end
        note = tostring(count) .. " деталей"
    end
    table.insert(rows, string.format("| `%s` | %s | %s |",path,inst.ClassName,note))
    if inst == game.Workspace.Garden then return end
    local items = inst:GetChildren()
    table.sort(items,function(a,b) return a.Name < b.Name end)
    for _, item in items do tree(item,path .. "." .. item.Name) end
end
for _, service in {"Workspace","ReplicatedStorage","ServerScriptService","StarterPlayer","StarterGui","Lighting"} do
    tree(game[service],service)
end
fs.writeFile("docs/structure.md",table.concat(rows,"\n") .. "\n")
