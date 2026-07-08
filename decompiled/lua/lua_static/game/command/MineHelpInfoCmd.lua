MineHelpInfoCmd = class("MineHelpInfoCmd", LuaCommandBase)

function MineHelpInfoCmd.create(callback)
  local ret = MineHelpInfoCmd.new()
  ret:initWithName("mine.help.info")
  ret.callback = callback
  return ret
end

function MineHelpInfoCmd:handleReceive( dict )
	MyPrint("MineHelpInfoCmd:handleReceive")
	local tbl = self:parseMsg(dict)
	if type(tbl) == "boolean" then
		return tbl
	end

	dump(tbl,"----handleReceive------")
	local params = dict:objectForKey("params")
	if self.callback ~= nil then
		self.callback(params)
	end

	return true
end