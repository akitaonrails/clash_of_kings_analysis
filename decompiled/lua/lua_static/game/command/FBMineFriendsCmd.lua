FBMineFriendsCmd = class("FBMineFriendsCmd", LuaCommandBase)

function FBMineFriendsCmd.create(ids, callback)
  local ret = FBMineFriendsCmd.new()
  ret:initWithName("mine.friend")
  ret:putParam("ids", CCString:create(ids))
  ret.callback = callback
  --ret.callback=func
  return ret
end

function FBMineFriendsCmd:handleReceive( dict )
	MyPrint("FBMineFriendsCmd:handleReceive")
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	
	local params = dict:objectForKey("params")
	if self.callback then
		self.callback(params)
	end
	return true
end