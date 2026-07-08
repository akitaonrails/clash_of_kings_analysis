
local VoidBattlefieldActivityObj = class("VoidBattlefieldActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function VoidBattlefieldActivityObj.create( params )
	Dprint("VoidBattlefieldActivityObj.create")
	local ret = VoidBattlefieldActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function VoidBattlefieldActivityObj:parse( params )
	Dprint("VoidBattlefieldActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function VoidBattlefieldActivityObj:getCurActivityStageAndLeftTime( )
	Dprint("VoidBattlefieldActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function VoidBattlefieldActivityObj:getGameTickStr( )
	Dprint("VoidBattlefieldActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function VoidBattlefieldActivityObj:requestActivityDetail(  )
	
end

return VoidBattlefieldActivityObj