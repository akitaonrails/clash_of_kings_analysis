local FightForThroneActivityObj = class("FightForThroneActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function FightForThroneActivityObj.create( params )
    local ret = FightForThroneActivityObj.new()
    if ret:init(params) then return ret end
end

-- 可重载
function FightForThroneActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
    local data = dictToLuaTable(params)
    self.currentRoundStartTime = data.phaseStart
    self.currentRoundEndTime = data.phaseEnd
    self.nextRoundStartTime = data.nextKeyTime
    self.nowStageNum = data.phase and tonumber(data.phase) or -1
end

function FightForThroneActivityObj:getCurActivityStageAndLeftTime( )
    return self:getNormalCurActivityStageAndLeftTime()
end

function FightForThroneActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

return FightForThroneActivityObj