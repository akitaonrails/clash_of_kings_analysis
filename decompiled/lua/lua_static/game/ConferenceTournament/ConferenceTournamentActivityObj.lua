-- 联盟锦标赛活动类
local ConferenceTournamentActivityObj = class("ConferenceTournamentActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function ConferenceTournamentActivityObj.create( params )
	local ret = ConferenceTournamentActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function ConferenceTournamentActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
end

function ConferenceTournamentActivityObj:getCurActivityStageAndLeftTime( )
	return self:getNormalCurActivityStageAndLeftTime()
end

function ConferenceTournamentActivityObj:getGameTickStr( )
	return self:getNormalGameTickStr()
end

function ConferenceTournamentActivityObj:requestActivityDetail(  )
	
end

return ConferenceTournamentActivityObj