-- 战场信息命令 
local VoidBattlefieldInfoCmd = class("VoidBattlefieldInfoCmd", LuaCommandBase)

function VoidBattlefieldInfoCmd.create()
	local ret = VoidBattlefieldInfoCmd.new()
	ret:initWithName("vacant.fieldinfo")
	return ret
end

function VoidBattlefieldInfoCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("VoidBattlefieldDeclareWarView_INIT",params)
	return true
end

return VoidBattlefieldInfoCmd
