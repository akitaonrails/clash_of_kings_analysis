

local AllianceLegendActivityObj = class("AllianceLegendActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function AllianceLegendActivityObj.create( params )
	MyPrint("AllianceLegendActivityObj.create")
	local ret = AllianceLegendActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function AllianceLegendActivityObj:parse( params )
	MyPrint("AllianceLegendActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function AllianceLegendActivityObj:getCurActivityStageAndLeftTime( )
	-- MyPrint("AllianceLegendActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function AllianceLegendActivityObj:getGameTickStr( )
	MyPrint("AllianceLegendActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function AllianceLegendActivityObj:requestActivityDetail(  )
	MyPrint("AllianceLegendActivityObj:requestActivityDetail")
	-- require("game.dragonWorldCup.DragonWorldCupManager").requestActivityData()
end

return AllianceLegendActivityObj