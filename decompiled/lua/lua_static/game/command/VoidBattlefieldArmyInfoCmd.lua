-- 战场部队信息
local VoidBattlefieldArmyInfoCmd = class("VoidBattlefieldArmyInfoCmd", LuaCommandBase)

function VoidBattlefieldArmyInfoCmd.create(serverId) 
	local ret = VoidBattlefieldArmyInfoCmd.new()
	ret:initWithName("vacant.armyinfo")
	ret:putParam("id", CCInteger:create(serverId))
	return ret
end

function VoidBattlefieldArmyInfoCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

	CCSafeNotificationCenter:postNotification("VoidBattlefieldKingdomListView_INIT",params)
	
	return true
end

return VoidBattlefieldArmyInfoCmd
