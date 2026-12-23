local remote=game:GetService("ReplicatedStorage"):WaitForChild("RequestDash")
local lastDash,lastReply={},{}
local function request(player,...)
    local char=player.Character
    local hum=char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health<=0 then return false,"inactive" end
    if select("#",...)~=0 then return false,"bad arguments" end
    local root=char:FindFirstChild("HumanoidRootPart")
    if not root or root.Anchored or hum.Sit or hum.PlatformStand or hum.FloorMaterial==Enum.Material.Air then
        return false,"ground required"
    end
    local id=player.UserId
    local now=os.clock()
    if now-(lastDash[id] or -math.huge)<1 then return false,"cooldown" end
    local dir=root.CFrame.LookVector*Vector3.new(1,0,1)
    if dir.Magnitude<0.01 then return false,"direction" end
    lastDash[id]=now
    root.AssemblyLinearVelocity=dir.Unit*78+Vector3.new(0,3,0)
    return true,"dash"
end
remote.OnServerEvent:Connect(function(player,...)
    local ok,reason=request(player,...)
    local id=player.UserId
    local now=os.clock()
    if ok or now-(lastReply[id] or -math.huge)>=0.12 then
        lastReply[id]=now
        print("RELAY server",id,ok,reason)
        remote:FireClient(player,ok,reason)
    end
end)
game:GetService("Players").PlayerRemoving:Connect(function(player)
    lastDash[player.UserId]=nil
    lastReply[player.UserId]=nil
end)
