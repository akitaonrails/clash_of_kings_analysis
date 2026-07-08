-- 战场攻击命令
local VoidBattlefieldArmyBackCmd = class("VoidBattlefieldArmyBackCmd", LuaCommandBase)

function VoidBattlefieldArmyBackCmd.create(severId, uuid)
	local ret = VoidBattlefieldArmyBackCmd.new()
	ret:initWithName("vacant.armyback")
	ret:putParam("serverId", CCInteger:create(severId))
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function VoidBattlefieldArmyBackCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
	CCSafeNotificationCenter:postNotification("VoidBattlefieldArmyBackCmd",params)

	return true
end

return VoidBattlefieldArmyBackCmd
