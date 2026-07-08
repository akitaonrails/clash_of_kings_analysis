

local QuestionActivityObj = class("QuestionActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function QuestionActivityObj.create( params )
	MyPrint("QuestionActivityObj.create")
	local ret = QuestionActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function QuestionActivityObj:parse( params )
	MyPrint("QuestionActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function QuestionActivityObj:getCurActivityStageAndLeftTime( )
	MyPrint("QuestionActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function QuestionActivityObj:getGameTickStr( )
	MyPrint("QuestionActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function QuestionActivityObj:requestActivityDetail(  )
	MyPrint("QuestionActivityObj:requestActivityDetail")
	-- require("game.dragonWorldCup.DragonWorldCupManager").requestActivityData()
end

return QuestionActivityObj