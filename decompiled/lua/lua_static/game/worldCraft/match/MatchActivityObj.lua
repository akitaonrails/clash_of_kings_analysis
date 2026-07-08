local MatchActivityObj = class("MatchActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function MatchActivityObj.create( params )
    if not require("game.worldCraft.battle.WorldCraftController").getInstance():isInBattleServer() then
    	local ret = MatchActivityObj.new()
    	if ret:init(params) then return ret end
    end
end

-- 可重载
function MatchActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
end

function MatchActivityObj:getCurActivityStageAndLeftTime( )
	return ActivityStage.ActivityStage_Running, -1
end

function MatchActivityObj:getGameTickStr( )
	return self:getNormalGameTickStr()
end

function MatchActivityObj:requestActivityDetail()
	if CCCommonUtilsForLua:isFunOpenByKey("wcb_on") then 
		require("game.worldCraft.match.MatchController").getInstance():reqBaseData(false)
	end
end

return MatchActivityObj