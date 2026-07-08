local LongjingChargeCmd = class("LongjingChargeCmd", LuaCommandBase)

function LongjingChargeCmd.create(uuid, num, type)
	MyPrint("LongjingChargeCmd.create", uuid, num, type)
	local ret = LongjingChargeCmd.new()
    ret:initWithName("dragon_crystal.charge")
    ret:putParam("uuid", CCString:create(uuid))
    ret:putParam("num", CCInteger:create(num))
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function LongjingChargeCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "dragon_crystal.charge" then
		return false
	end
	
	local tbl, params = self:parseMsg(dict)
    Dprint("LongjingInitateCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end

    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", tbl.errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(tbl.errorCode))
		end
        return true
    end
	CCSafeNotificationCenter:postNotification("LONGJING_CHARGE_FINISH",params)
	return true
end

return LongjingChargeCmd