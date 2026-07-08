--[[
	战场活动对象
	2018.7.3	Awen
]]


local BattlefieldActivityObj = class("BattlefieldActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function BattlefieldActivityObj.create( params )
	Dprint("BattlefieldActivityObj.create")
	local ret = BattlefieldActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function BattlefieldActivityObj:parse( params )
	Dprint("BattlefieldActivityObj:parse")
	ActivityEventObjForLua.parse(self, params)
end

function BattlefieldActivityObj:getCurActivityStageAndLeftTime( )
	Dprint("BattlefieldActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function BattlefieldActivityObj:getGameTickStr( )
	Dprint("BattlefieldActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function BattlefieldActivityObj:requestActivityDetail(  )
	
end

return BattlefieldActivityObj