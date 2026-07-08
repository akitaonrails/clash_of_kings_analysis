
QUEST_DATA = 53
NEWBIE_TASK_INFO = 2
NEWBIE_TASK_CLAIM = 54

--server 请求数据命令
local NewbieTaskCmd = class("NewbieTaskCmd", LuaCommandBase)
function NewbieTaskCmd:ctor(  )
	self.super.ctor(self, "trigger.activity")
	self:putParam("type", CCInteger:create(tonumber(QUEST_DATA)))
	self:putParam("request_flag", CCString:create(tostring(NEWBIE_TASK_INFO)))
end

function NewbieTaskCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "trigger.activity" then
		return false
	end
	-- local rawData = dictToLuaTable(dict)
	-- dump(rawData, 'NewbieTaskCmd:handleReceive')
	GameController:call("getInstance"):call("removeWaitInterface")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	NewbieTaskController.getInstance():refreshFromData(params)
	return true
end

--server 领任务奖励
local NewbieTaskClaimCmd = class("NewbieTaskClaimCmd", LuaCommandBase)

function NewbieTaskClaimCmd:ctor( taskId )
	self.super.ctor(self, "trigger.activity")
	self:putParam("type", CCInteger:create(tonumber(NEWBIE_TASK_CLAIM)))
	self:putParam("key_client_event_var1", CCInteger:create(tonumber(taskId)))
end

function NewbieTaskClaimCmd:handleReceive(dict)
	local data, params = self:parseMsg(dict)
	if (type(data) == "boolean") then
		return data
	end

	return true
end

function createCmd( type ,param1)
	if type =="cmdNewbieTask" then
		return NewbieTaskCmd.new()
	elseif type =="cmdNewbieTaskClaim" then
		return NewbieTaskClaimCmd.new(param1)
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

