--!strict
local Rules = {}
function Rules.buy(coins:number, left:number, active:boolean, cost:number):(number,string)
    if left<=0 then return coins,"Время вышло" end
    if active then return coins,"Рывок уже активен" end
    if coins<cost then return coins,"Не хватает золота · нужно "..cost end
    return coins-cost,"OK"
end
function Rules.reward(coins:number,score:number,value:number,limit:number)
    return math.min(limit, coins+value),score+1
end
function Rules.mode(distance:number,chasing:boolean)
    return if distance <= (if chasing then 24 else 16) then "CHASE" else "PATROL"
end
function Rules.valid(v:any)
    return v==nil or (type(v)=="table" and v.version==1 and type(v.coins)=="number"
        and type(v.score)=="number" and type(v.rev)=="number" and v.coins>=0 and v.score>=0)
end
return table.freeze(Rules)
