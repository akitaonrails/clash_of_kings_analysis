
-- 57158
local NewResBattleObj = class("NewResBattleObj", function (	)
	return ActivityEventObjForLua:call("create")
end)
local NewResBattleDetailCmd = class("NewResBattleDetailCmd", LuaCommandBase)


function NewResBattleDetailCmd:ctor(  )
	LuaCommandBase.ctor(self, "newResourcebattle.activity.show")
end

function NewResBattleDetailCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newResourcebattle.activity.show" then
		return false
	end
	MyPrint("NewResBattleDetailCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("NewResBattleDetailCmd:handleReceive ... errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	local obj = ActivityController:call("getActObj", "57158")
	if nil ~= obj then
		if params:objectForKey("startTime") then
			local startTime = params:valueForKey("startTime"):doubleValue()
			startTime = startTime / 1000
			startTime = GlobalData:call("changeTime", startTime)
			obj:setProperty("startTime", startTime)
		end

		if params:objectForKey("endTime") then
			local endTime = params:valueForKey("endTime"):doubleValue()
			endTime = endTime / 1000
			endTime = GlobalData:call("changeTime", endTime)
			obj:setProperty("endTime", endTime)
		end

		if params:objectForKey("centerPoint") then
			local centerPoint = params:valueForKey("centerPoint"):intValue()
			obj.centerPoint = centerPoint
		end

		obj.remainResInfo = params:valueForKey("remainResInfo"):getCString()
		MyPrint("obj.centerPoint obj.remainResInfo", obj.centerPoint, obj.remainResInfo)
	end
	return true
end

function NewResBattleObj.create( params )
	MyPrint("NewResBattleObj.create")
	local ret = NewResBattleObj.new()
	if ret:init(params) == false then
		ret = nil
	end
	return ret
end


-- state int 
-- NONE_STATE(0),// 活动没开始
--         WAITING_STATE(1),// 准备阶段
--         COLLECT_STATE(2),// 采集阶段
-- startTime long
-- endTime long
-- 可重载
function NewResBattleObj:parse( params )
	MyPrint("NewResBattleObj:parse")
	ActivityEventObjForLua.parse(self, params)

	self.state = params:valueForKey("state"):intValue()
	self.centerPoint = params:valueForKey("centerPoint"):intValue()
	self.remainResInfo = ""
end

function NewResBattleObj:getCurActivityStageAndLeftTime(  )
	MyPrint("NewResBattleObj:getCurActivityStageAndLeftTime")
-- 0点到8点：xx:xx:xx后活动开始
-- 8点到9点：xx:xx:xx后开始采集
-- 9点到11点:  xx:xx:xx后活动结束
	local now = GlobalData:call("getWorldTime")
	local endTime = self:getProperty("endTime")
	local left = endTime - now
	left = math.max(0, left)
	local stage = 2
	if self.state == 2 then
		stage = 1
	end
	return stage, left
end

function NewResBattleObj:getGameTickStr( )
	MyPrint("NewResBattleObj:getGameTickStr")
	local now = GlobalData:call("getWorldTime")
	local left = self:getProperty("endTime") - now
	local timestr = format_time(left)
	local str = ""
	-- 0点到8点：xx:xx:xx后活动开始
-- 8点到9点：xx:xx:xx后开始采集
-- 9点到11点:  xx:xx:xx后活动结束
-- 	149644  {0}后活动开始
-- 149645  {0}后开始采集
-- 149646  {0}后活动结束
	if self.state == 0 then
		str = getLang("149644", timestr)
	elseif self.state == 1 then
		str = getLang("149645", timestr)
	elseif self.state == 2 then
		str = getLang("149646", timestr)
	end

	return str
end

function NewResBattleObj:requestActivityDetail(  )
	MyPrint("NewResBattleObj:requestActivityDetail")
	
	local cmd = NewResBattleDetailCmd.new()
	cmd:send()
end

-- 可重载
function NewResBattleObj:isRelatedSwitchOpen(  )
	MyPrint("NewResBattleObj:isRelatedSwitchOpen ")
	return CCCommonUtilsForLua:call("isFunOpenByKey", "new_spr_open")
end

return NewResBattleObj