local SamuraiKillMonsterNode =
    class("SamuraiKillMonsterNode", Drequire("game.FestivalActivities.FestivalActivitiesKillMonsterNode"))

function SamuraiKillMonsterNode:create(actId)
    local node = SamuraiKillMonsterNode.new(actId)
    if node:initNode() then
        return node
    end
end

function SamuraiKillMonsterNode:initNode()
    return true
end

return SamuraiKillMonsterNode
