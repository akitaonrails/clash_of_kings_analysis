local ALLIANCE_COMMENT_CHECK = "al.comment.check"

local AllianceCommentCheck = class("AllianceCommentCheck", LuaCommandBase)

function AllianceCommentCheck.create(allianceId,callback)
  local ret = AllianceCommentCheck.new()
    MyPrint("check1")
  --ret:initWithName(ALLIANCE_COMMENT_CHECK)
  MyPrint("check2")
  ret.allianceId = allianceId
  ret.cmdCallback = callback
  return ret
end

function AllianceCommentCheck:handleReceive( dict )
	MyPrint("AllianceCommentCheck:handleReceive")

	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= ALLIANCE_COMMENT_CHECK then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("AllianceCommentCheck:handleReceive ... errorCode .. " .. errorCode)
		if (CCCommonUtilsForLua:call("isAllowShowHandleRecieveErrorDialog", errorCode)) then
			CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		end

		return true
	end
	self:cmdCallback(params)
	CCSafeNotificationCenter:postNotification(ALLIANCE_AL_HELPDATA_BACK, params)
	
	return true
end

return AllianceCommentCheck