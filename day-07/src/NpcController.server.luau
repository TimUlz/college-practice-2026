local players=game:GetService("Players")
local paths=game:GetService("PathfindingService")
local rules=require(script.Parent.Rules)
local npc=workspace.NPC
local root=npc.HumanoidRootPart
local hum=npc.Humanoid
local patrol={workspace.Patrol.Point1.Position,workspace.Patrol.Point2.Position}
local index=1
local state="PATROL"
npc:SetAttribute("State",state)
if root:CanSetNetworkOwnership() then root:SetNetworkOwner(nil) end
local function nearest()
    local best,d=nil,math.huge
    for _,p in players:GetPlayers() do
        local c=p.Character
        local h=c and c:FindFirstChildOfClass("Humanoid")
        local part=c and c:FindFirstChild("HumanoidRootPart")
        if part and h and h.Health>0 then
            local dist=(root.Position-part.Position).Magnitude
            if dist<d then best,d=part,dist end
        end
    end
    return best,d
end
while npc.Parent and hum.Health>0 do
    local target,d=nearest()
    local nextState=rules.mode(d,state=="CHASE")
    if state~=nextState then
        state=nextState
        npc:SetAttribute("State",state)
        hum.DisplayName=if state=="CHASE" then "Хранитель • Погоня" else "Хранитель"
        hum.WalkSpeed=if state=="CHASE" then 13 else 9
    end
    if (root.Position-patrol[index]).Magnitude<4 then index=3-index end
    local goal=if state=="CHASE" then target.Position else patrol[index]
    local path=paths:CreatePath({AgentRadius=2,AgentHeight=6,AgentCanJump=true,WaypointSpacing=4})
    local ok=pcall(function() path:ComputeAsync(root.Position,goal) end)
    if ok and path.Status==Enum.PathStatus.Success then
        local nodes=path:GetWaypoints()
        local node=nodes[2] or nodes[1]
        if node then
            if node.Action==Enum.PathWaypointAction.Jump then hum.Jump=true end
            hum:MoveTo(node.Position)
        end
    elseif state=="PATROL" then index=3-index
    else hum:MoveTo(patrol[index]) end
    path:Destroy()
    task.wait(2/5)
end
