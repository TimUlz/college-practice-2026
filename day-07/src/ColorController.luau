--!strict
-- Each binding owns its colour index and its own per-player cooldown.
local Controller = {}

function Controller.new(block: BasePart, palette: {Color3}, cooldown: number)
    assert(#palette >= 2 and cooldown > 0)
    local current = table.find(palette, block.Color) or 1
    local lastUse: {[Player]: number} = {}
    local function press(player: Player, now: number): (boolean, number)
        local previous = lastUse[player]
        if previous and now - previous < cooldown then
            return false, current
        end
        lastUse[player] = now
        current = current % #palette + 1
        block.Color = palette[current]
        return true, current
    end
    local function remove(player: Player)
        lastUse[player] = nil
    end
    return {press = press, remove = remove}
end

return Controller
