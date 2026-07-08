local ChangeServer2025ActivityObj = class("ChangeServer2025ActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function ChangeServer2025ActivityObj.create( params )
    if not require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
        local ret = ChangeServer2025ActivityObj.new()
        if ret:init(params) then return ret end
    end
end

-- 可重载
function ChangeServer2025ActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    local data = dictToLuaTable(params)
    self.rankRewards = data.rankRewards
    self.currentRoundStartTime = data.currentRoundStartTime
    self.currentRoundEndTime = data.currentRoundEndTime
    self.currentRoundRankRewardEndTime = data.currentRoundRankRewardEndTime
    self.nextRoundStartTime = data.nextRoundStartTime
    self.famousCityPoint = data.famousCityPoint or -1
end

function ChangeServer2025ActivityObj:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

function ChangeServer2025ActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

return ChangeServer2025ActivityObj