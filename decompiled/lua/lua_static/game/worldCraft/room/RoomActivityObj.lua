local RoomActivityObj = class("RoomActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function RoomActivityObj.create( params )
    if not require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
        local ret = RoomActivityObj.new()
        if ret:init(params) then return ret end
    end
end

-- 可重载
function RoomActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
end

function RoomActivityObj:isRelatedSwitchOpen()
    local startTime = self:getProperty("startTime")
    local endTime = self:getProperty("endTime")
    if startTime == 0 and endTime == 0 then 
        return false
    else
        return true
    end
end

function RoomActivityObj:getCurActivityStageAndLeftTime( )
    return ActivityStage.ActivityStage_Running, -1
end

function RoomActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

function RoomActivityObj:requestActivityDetail()

end

return RoomActivityObj