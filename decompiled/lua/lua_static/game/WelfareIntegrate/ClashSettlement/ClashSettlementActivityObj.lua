local ClashSettlementActivityObj = class("ClashSettlementActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function ClashSettlementActivityObj.create( params )
    if not require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
        local ret = ClashSettlementActivityObj.new()
        if ret:init(params) then return ret end
    end
end

-- 可重载
function ClashSettlementActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    local data = dictToLuaTable(params)
    self.rankRewards = data.rankRewards
    self.currentRoundStartTime = data.currentRoundStartTime
    self.currentRoundEndTime = data.currentRoundEndTime
    self.currentRoundRankRewardEndTime = data.currentRoundRankRewardEndTime
    self.nextRoundStartTime = data.nextRoundStartTime
    self.famousCityPoint = data.famousCityPoint or -1
end

function ClashSettlementActivityObj:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

function ClashSettlementActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

return ClashSettlementActivityObj