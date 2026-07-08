FortressPointCommand = class("FortressPointCommand", LuaCommandBase)
FortressGetMyRwdCommand = class("FortressGetMyRwdCommand", LuaCommandBase)
FortressGetAllRwdCommand = class("FortressGetAllRwdCommand", LuaCommandBase)
FortressGetHistoryCommand = class("FortressGetHistoryCommand", LuaCommandBase)
FortressGetExpRwdCommand = class("FortressGetExpRwdCommand",LuaCommandBase)
-- 
-- newexpidition.activityinfo
-- kingdominfolist[serverid,score]
-- state,score,alliancescore,kingdominfolist,rank
function FortressPointCommand:ctor(  )
	LuaCommandBase.ctor(self, "newexpidition.activityinfo")
end

function FortressPointCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newexpidition.activityinfo" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		-- CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	require("game.fortress.FortressController")
	FortressController.getInstance():endGetPointData(params)
	return true
end

--领取个人奖励
function FortressGetMyRwdCommand:ctor( id )
	LuaCommandBase.ctor(self, "newexpidition.takepersonreward")
	self:putParam("id", CCString:create(tostring(id)))
    self.m_id = id
end

function FortressGetMyRwdCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
    dump(dictToLuaTable(ref),"FortressGetMyRwdCommand:handleReceive")
	if cmdname ~= "newexpidition.takepersonreward" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		--CCCommonUtilsForLua:call("flyText", getLang(errorCode))

        local dict = CCDictionary:create()
        dict:setObject(CCString:create(errorCode), "errorCode")
        dict:setObject(CCString:create(self.m_id), "id")
        CCSafeNotificationCenter:call("postNotification", "msg_get_my_reward",dict)

		return true
	end

	require("game.fortress.FortressController")
	FortressController.getInstance():endGetMyRwd(params)
	return true
end


function FortressGetAllRwdCommand:ctor( id )
	LuaCommandBase.ctor(self, "newexpidition.takealliancereward")
	self:putParam("id", CCString:create(tostring(id)))
	
end

function FortressGetAllRwdCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newexpidition.takealliancereward" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FortressGetAllRwdCommand:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	require("game.fortress.FortressController")
	FortressController.getInstance():endGetAllRwd(params)
	return true
end

--历史排名信息
function FortressGetHistoryCommand:ctor( )
	LuaCommandBase.ctor(self, "newexpidition.rankinfo")
end

function FortressGetHistoryCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "newexpidition.rankinfo" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FortressGetHistoryCommand:handleReceive ... errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	FortressController.getInstance():endGetHistoryData(params)
	return true
end

--领取远征积分奖励
function FortressGetExpRwdCommand:ctor( id )
	LuaCommandBase.ctor(self, "newexpidition.takeexpedreward")
	self:putParam("id", CCString:create(tostring(id)))
    self.m_id = id
end

function FortressGetExpRwdCommand:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
    dump(dictToLuaTable(ref),"FortressGetExpRwdCommand:handleReceive")
	if cmdname ~= "newexpidition.takeexpedreward" then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("FortressGetExpRwdCommand:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	require("game.fortress.FortressController")
	FortressController.getInstance():endGetExpRwd(params)
	return true
end