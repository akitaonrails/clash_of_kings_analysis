
local CMD_REVENGE_LIST = 'revengelist.info'
local CMD_REVENGE_UPDATE = 'revengelist.update'

--server 请求数据命令
local RevengeListCmd = class("RevengeListCmd", LuaCommandBase)
function RevengeListCmd:ctor ()
	self.super.ctor(self, CMD_REVENGE_LIST)
	-- self:putParam("type", CCInteger:create(1))
	MyPrint("RevengeListCmd new")
end

function RevengeListCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_REVENGE_LIST then
		return false
	end
	local rawData = dictToLuaTable(dict)
	dump(rawData.params.attackedInfo, 'RevengeListCmd:handleReceive')
	GameController:call("getInstance"):call("removeWaitInterface")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: RevengeListCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: RevengeListCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	CCSafeNotificationCenter:call('postNotification', 'RevengeList.refresh', params)
	return true
end

--server 请求数据命令

local RevengeUpdateCmd = class("RevengeUpdateCmd", LuaCommandBase)
function RevengeUpdateCmd:ctor (data)
	dump(data, "RevengeUpdateCmd new")
	self.super.ctor(self, CMD_REVENGE_UPDATE)
	self:putParam("euid", CCString:create(data.uid))
	self:putParam("ename", CCString:create(data.name))
	self:putParam("pic", CCString:create(data.pic))
	self:putParam("picVer", CCInteger:create(data.picVer))
end

function RevengeUpdateCmd:handleReceive (dict)
    local flag, params = self:parseMsg(dict)
    Dprint("RevengeUpdateCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
	dump(dictToLuaTable(params), 'RevengeUpdateCmd:handleReceive')
	CCSafeNotificationCenter:call('postNotification', 'RevengeList.update', params)
	return true
end


function createCmd (type, param1)
	if type == "info" then
		return RevengeListCmd.new()
	elseif type == "update" then
		return RevengeUpdateCmd.new(param1)
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

