
GetSuperCampAttackLastCmd = class("GetSuperCampAttackLastCmd", LuaCommandBase)

function GetSuperCampAttackLastCmd:create(cb)
	MyPrint("GetSuperCampAttackLastCmd.create")
	local ret = GetSuperCampAttackLastCmd.new()
	ret:initWithName("super.camp.get")
	ret.cb = cb
	return ret
end

function GetSuperCampAttackLastCmd:handleReceive( dict )
	-- local cmdname = dict:valueForKey("cmd"):getCString()
	-- if cmdname ~= "super.camp.get" then
	-- 	return false
	-- end
	MyPrint("GetSuperCampAttackLastCmd:handleReceive")
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end
	if self.cb then
		self.cb(tbl)
	end

	return true
end

return GetSuperCampAttackLastCmd