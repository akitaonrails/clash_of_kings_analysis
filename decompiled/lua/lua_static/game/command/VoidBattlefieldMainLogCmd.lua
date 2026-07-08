-- 虚空之门本势力简报命令 
local VoidBattlefieldMainLogCmd = class("VoidBattlefieldMainLogCmd", LuaCommandBase)

function VoidBattlefieldMainLogCmd.create(serverId)
	local ret = VoidBattlefieldMainLogCmd.new()
	ret:initWithName("vacant.log")
	-- ret:putParam("sid", CCInteger:create(tonumber(serverId)))
	return ret
end

function VoidBattlefieldMainLogCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("VoidBattlefieldMainViewLog_INIT",params)
	return true
end

return VoidBattlefieldMainLogCmd
