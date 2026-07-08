
local QueenWorldCupActivityObj = class("QueenWorldCupActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function QueenWorldCupActivityObj.create( params )
	Dprint("QueenWorldCupActivityObj.create")
	local ret = QueenWorldCupActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function QueenWorldCupActivityObj:parse( params )
	Dprint("QueenWorldCupActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function QueenWorldCupActivityObj:getCurActivityStageAndLeftTime( )
	Dprint("QueenWorldCupActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function QueenWorldCupActivityObj:getGameTickStr( )
	Dprint("QueenWorldCupActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function QueenWorldCupActivityObj:requestActivityDetail(  )
	
end

return QueenWorldCupActivityObj