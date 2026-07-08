local FunActivityObj = class("FunActivityObj", function (   )
    return ActivityEventObjForLua:call("create")
end)

function FunActivityObj.create( params )
    if not require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
        local ret = FunActivityObj.new()
        if ret:init(params) then return ret end
    end
end

-- 可重载
function FunActivityObj:parse( params )
    ActivityEventObjForLua.parse(self, params)
end

function FunActivityObj:isRelatedSwitchOpen()
    return true
end

function FunActivityObj:getCurActivityStageAndLeftTime( )
    return ActivityStage.ActivityStage_Running, -1
end

function FunActivityObj:getGameTickStr( )
    return self:getNormalGameTickStr()
end

function FunActivityObj:requestActivityDetail()
    if CCCommonUtilsForLua:isFunOpenByKey("wcb_free_on") then 
        require("game.worldCraft.match.MatchController").getInstance():reqBaseData(false, true)
    end
end

return FunActivityObj