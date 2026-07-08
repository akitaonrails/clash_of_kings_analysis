require("game.controller.ActivityEventObjForLua")

local RecallEventObj = class("RecallEventObj", function (  )
	return ActivityEventObjForLua:call("create")
end)

function RecallEventObj.create( params )
	MyPrint("RecallEventObj.create")
	local ret = testobj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end

function RecallEventObj:getCurActivityStageAndLeftTime(  )
	MyPrint("RecallEventObj:getCurActivityStageAndLeftTime")
	return self:getNormalCurActivityStageAndLeftTime()
end

function RecallEventObj:getGameTickStr( )
	MyPrint("RecallEventObj:getGameTickStr")
	return self:getNormalGameTickStr()
end