-- 虚空之门信息命令 
local VoidBattlefieldMainInfoCmd = class("VoidBattlefieldMainInfoCmd", LuaCommandBase)

function VoidBattlefieldMainInfoCmd.create(serverId)
	local ret = VoidBattlefieldMainInfoCmd.new()
	ret:initWithName("vacant.kingdom_info")
	ret:putParam("sid", CCInteger:create(tonumber(serverId)))
	return ret
end

function VoidBattlefieldMainInfoCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("VoidBattlefieldMainView_INIT",params)
	return true
end

return VoidBattlefieldMainInfoCmd
