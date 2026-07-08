local groupActObj = class("groupActObj", function (	)
	return ActivityEventObjForLua:call("create")
end)

function groupActObj.create( params )
	MyPrint("groupActObj.create")
	local ret = groupActObj.new()
	if ret:init(params) == false then
		ret = nil
		return nil
	end

	return ret
end

function groupActObj:getCurActivityStageAndLeftTime(  )
	-- MyPrint("groupActObj:getCurActivityStageAndLeftTime")
	return ActivityStage.ActivityStage_Running, -2
end

function groupActObj:getGameTickStr( )
	MyPrint("groupActObj:getGameTickStr")
	return self:getNormalGameTickStr()
end

return groupActObj