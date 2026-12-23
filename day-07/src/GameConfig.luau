--!strict
local Config = {
    PICKUP_VALUE = 10,
    BUY_SPEED_COST = 50, SPEED_BOOST = 32, SPEED_DURATION = 5, ROUND = 120,
    MAX_COINS = 9999,
    COLOR_CHANGE_COOLDOWN = 1 / 2,
    INPUT_COOLDOWN = 1 / 4,
    COLORS = table.freeze({
        Color3.fromRGB(239, 68, 68),
        Color3.fromRGB(34, 197, 94),
        Color3.fromRGB(59, 130, 246),
        Color3.fromRGB(168, 85, 247),
    }),
}

function Config.formatCoins(amount: number): string
    return "Монеты: " .. tostring(amount)
end

function Config.isValidColor(color: Color3): boolean
    return color.R >= 0 and color.R <= 1 and color.G >= 0 and color.G <= 1
        and color.B >= 0 and color.B <= 1
end

return table.freeze(Config)
