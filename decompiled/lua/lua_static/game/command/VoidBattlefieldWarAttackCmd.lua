-- 战场信息命令 
local VoidBattlefieldWarAttackCmd = class("VoidBattlefieldWarAttackCmd", LuaCommandBase)

function VoidBattlefieldWarAttackCmd.create(kingdomId,attackTo,uuid)
	local ret = VoidBattlefieldWarAttackCmd.new()
	ret:initWithName("vacant.attack")
	ret:putParam("kingdomid", CCInteger:create(kingdomId))
	ret:putParam("attackto", CCInteger:create(attackTo))
	ret:putParam("uuid", CCString:create(uuid))
	return ret
end

function VoidBattlefieldWarAttackCmd:handleReceive( dict )
	local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
	end
    -- CCSafeNotificationCenter:postNotification("VoidBattlefieldDeclareWarView_INIT",params)
	return true
end

return VoidBattlefieldWarAttackCmd
