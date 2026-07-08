-- 虚空权益信息
local VoidBattlefieldProfitInfoCmd = class("VoidBattlefieldProfitInfoCmd", LuaCommandBase)

function VoidBattlefieldProfitInfoCmd:create()
  local ret = VoidBattlefieldProfitInfoCmd.new()
  ret:initWithName("vacant.right")
  return ret
end

function VoidBattlefieldProfitInfoCmd:handleReceive( dict )
	Dprint("VoidBattlefieldProfitInfoCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("VoidBattlefieldProfitInfoCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("VoidBattlefieldProfitDetailNode:refreshNode", params)

	return true
end

return VoidBattlefieldProfitInfoCmd