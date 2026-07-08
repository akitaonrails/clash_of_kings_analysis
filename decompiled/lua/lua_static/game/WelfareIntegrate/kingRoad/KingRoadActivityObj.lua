--[[
	新服活动对象
	2019.2.28	Awen
]]

local KingRoadActivityObj = class("KingRoadActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function KingRoadActivityObj.create( params )
	Dprint("KingRoadActivityObj.create")
	local ret = KingRoadActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function KingRoadActivityObj:parse( params )
	Dprint("KingRoadActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
	self.openActivityId = params:valueForKey("openActivityId"):getCString()
end

function KingRoadActivityObj:getCurActivityStageAndLeftTime( )
	Dprint("KingRoadActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function KingRoadActivityObj:getGameTickStr( )
	Dprint("KingRoadActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function KingRoadActivityObj:requestActivityDetail(  )
	
end

return KingRoadActivityObj