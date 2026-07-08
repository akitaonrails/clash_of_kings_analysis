local VoidBattlefieldSpeechCmd = class("VoidBattlefieldSpeechCmd", LuaCommandBase)

function VoidBattlefieldSpeechCmd.create(message)
  local ret = VoidBattlefieldSpeechCmd.new()
  ret:initWithName("vacant.speech")
  ret:putParam("msg", CCString:create(tostring(message)))
  return ret
end

function VoidBattlefieldSpeechCmd:handleReceive( dict )
	Dprint("VoidBattlefieldSpeechCmd:handleReceive")
	
	local tbl, params = self:parseMsg(dict, true)
    Dprint("VoidBattlefieldSpeechCmd:handleReceive | parse tbl=", tbl)
    if (type(tbl) == "boolean") then
        return tbl
    end
    LuaController:flyHint("", "", getLang("4100041"))
    CCSafeNotificationCenter:postNotification("VoidBattlefieldMainView:refreshLogView")

	return true
end

return VoidBattlefieldSpeechCmd