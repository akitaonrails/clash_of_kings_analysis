

local TreasureFamActivityObj = class("TreasureFamActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function TreasureFamActivityObj.create( params )
	MyPrint("TreasureFamActivityObj.create")
	local ret = TreasureFamActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function TreasureFamActivityObj:parse( params )
	MyPrint("TreasureFamActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function TreasureFamActivityObj:getCurActivityStageAndLeftTime( )
	-- MyPrint("TreasureFamActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function TreasureFamActivityObj:getGameTickStr( )
	-- MyPrint("TreasureFamActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function TreasureFamActivityObj:requestActivityDetail(  )
	-- MyPrint("TreasureFamActivityObj:requestActivityDetail")
	-- require("game.dragonWorldCup.DragonWorldCupManager").requestActivityData()
end

return TreasureFamActivityObj