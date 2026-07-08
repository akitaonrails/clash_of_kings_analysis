-- 战场攻击命令
local VoidBattlefieldAttackCmd = class("VoidBattlefieldAttackCmd", LuaCommandBase)

function VoidBattlefieldAttackCmd.create(serverId)
	local ret = VoidBattlefieldAttackCmd.new()
	ret:initWithName("world.march")
	ret:putParam("vacantFightId", CCInteger:create(serverId))
	return ret
end

function VoidBattlefieldAttackCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
	-- CCSafeNotificationCenter:postNotification("VoidBattlefieldDeclareWarView_INIT",params)

	return true
end

return VoidBattlefieldAttackCmd
