local DragonWarmUpActivityObj = class("DragonWarmUpActivityObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function DragonWarmUpActivityObj.create( params )
	Dprint("DragonWarmUpActivityObj.create")
	local ret = DragonWarmUpActivityObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

-- 可重载
function DragonWarmUpActivityObj:parse( params )
	dump(dictToLuaTable(params),"hxq DragonWarmUpActivityObj params is ")
	ActivityEventObjForLua.parse(self, params)
end

function DragonWarmUpActivityObj:getCurActivityStageAndLeftTime( )
	-- Dprint("DragonWarmUpActivityObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function DragonWarmUpActivityObj:getGameTickStr( )
	Dprint("DragonWarmUpActivityObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

function DragonWarmUpActivityObj:requestActivityDetail(  )
	
end

return DragonWarmUpActivityObj