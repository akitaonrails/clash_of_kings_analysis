-- 联盟对决活动类
local AllianceDuelActivityObj = class("AllianceDuelActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function AllianceDuelActivityObj.create( params )
	local ret = AllianceDuelActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function AllianceDuelActivityObj:parse( params )
	ActivityEventObjForLua.parse(self, params)
end

function AllianceDuelActivityObj:getCurActivityStageAndLeftTime( )
	return self:getNormalCurActivityStageAndLeftTime()
end

function AllianceDuelActivityObj:getGameTickStr( )
	return self:getNormalGameTickStr()
end

function AllianceDuelActivityObj:requestActivityDetail(  )
	
end

return AllianceDuelActivityObj