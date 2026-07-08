

local EggRhexisActivityObj = class("EggRhexisActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function EggRhexisActivityObj.create( params )
	MyPrint("EggRhexisActivityObj.create")
	local ret = EggRhexisActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function EggRhexisActivityObj:parse( params )
	MyPrint("EggRhexisActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function EggRhexisActivityObj:getCurActivityStageAndLeftTime( )
	-- MyPrint("EggRhexisActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function EggRhexisActivityObj:getGameTickStr( )
	MyPrint("EggRhexisActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function EggRhexisActivityObj:requestActivityDetail(  )
	MyPrint("EggRhexisActivityObj:requestActivityDetail")
	-- require("game.dragonWorldCup.DragonWorldCupManager").requestActivityData()
end

return EggRhexisActivityObj