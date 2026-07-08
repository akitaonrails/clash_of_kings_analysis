-- 三周年活动，消息
local helpApi = myRequire("game.anniversary3.anniversary3help")

 

--server 请求三周年数据命令
 local Anniversary3Cmd = class("Anniversary3Cmd", LuaCommandBase)
 function Anniversary3Cmd:ctor(  )
	-- body
	self.super.ctor(self, "third.anniversary")
	MyPrint("XYLUA:Anniversary3Cmd new")
	--self:putParam("groupId", CCString:create(groupId))
end

function Anniversary3Cmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "third.anniversary" then
		return false
	end
	GameController:call("getInstance"):call("removeWaitInterface")
	MyPrint("XYLUA:Anniversary3Cmd handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("XYLUA ERROR: Anniversary3Cmd:handleReceive nil == params " )
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("XYLUA ERROR: Anniversary3Cmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	 
	CCSafeNotificationCenter:call("postNotification", "Anniversary3view:refresh", params)
	return true
end

--server 领蛋糕 212023 蛋糕id
local Anniversary3CakeCmd = class("Anniversary3CakeCmd", LuaCommandBase)

 function Anniversary3CakeCmd:ctor( getItemId )
	-- body
	MyPrint("XYLUA:Anniversary3CakeCmd new itemId",getItemId)
	self.super.ctor(self, "item.askFor")
	self:putParam("itemId", CCInteger:create( tonumber(getItemId)  ))
	
	
	--self:putParam("groupId", CCString:create(groupId))
end

function Anniversary3CakeCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "item.askFor" then
		return false
	end
	GameController:call("getInstance"):call("removeWaitInterface")
	MyPrint("XYLUA:Anniversary3CakeCmd handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("XYLUA ERROR: Anniversary3CakeCmd:handleReceive nil == params " )
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("XYLUA ERROR: Anniversary3CakeCmd:handleReceive ... errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	 local cmddata = dictToLuaTable(params)
	 dump(cmddata, "XYLUA CAKE Message")
	--CCSafeNotificationCenter:call("postNotification", "Anniversary3view:getCake", params)
	return true
end


--领取箱子请求
local Anniversary3BoxCmd = class("Anniversary3BoxCmd", LuaCommandBase)

 function Anniversary3BoxCmd:ctor( boxIndex )
	-- body
	MyPrint("XYLUA:Anniversary3BoxCmd new boxIdx",boxIndex)
	self.super.ctor(self, "third.anniversary.reward")
	self:putParam("boxIdx", CCInteger:create( tonumber(boxIndex)  ))
	self.box_index = tonumber(boxIndex)
	
end

function Anniversary3BoxCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "third.anniversary.reward" then
		return false
	end
	
	MyPrint("XYLUA:Anniversary3BoxCmd handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("XYLUA ERROR: Anniversary3BoxCmd:handleReceive nil == params " )
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("XYLUA ERROR: Anniversary3BoxCmd:handleReceive ... errorCode .. " .. errorCode)
		-- CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	 
	params:setObject ( CCInteger:create( tonumber(self.box_index) ), "box_index"  ) 
	 
	CCSafeNotificationCenter:call("postNotification", "Anniversary3view:getBox", params)
	return true
end



function createCmd( type ,param1)
	if type =="cmdAnniversary3" then
		return Anniversary3Cmd.new()
	elseif type =="cmdAnniversary3Cake" then
		return Anniversary3CakeCmd.new(param1)
	elseif type=="cmdAnniversary3Box" then
		return Anniversary3BoxCmd.new(param1)
	else
		MyPrint("XYLUA createCmd Error: not cmdType",type)
	end
end


return createCmd
