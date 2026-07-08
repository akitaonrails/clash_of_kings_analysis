-- 虚空任务信息
local VoidBattlefieldTaskInfoCmd = class("VoidBattlefieldTaskInfoCmd", LuaCommandBase)

function VoidBattlefieldTaskInfoCmd.create()
	local ret = VoidBattlefieldTaskInfoCmd.new()
	ret:initWithName("vacant.mission")
	return ret
end

function VoidBattlefieldTaskInfoCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("VoidBattlefieldTaskView_INIT",params)
	return true
end

return VoidBattlefieldTaskInfoCmd
