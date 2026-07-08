-- @Author: yanwei
-- @Date:   2020-06-23 14:29:56
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-24 10:16:09
local FTCommandBase = class('CommandBase', LuaCommandBase)
function FTCommandBase:send(  )
	LuaCommandBase.send(self)
	-- test yanwei
	-- local tbl = dictToLuaTable(self.data)
	-- dump(tbl, 'handleRequest--'..self.name)

	-- test yanwei
	-- Dprint('receiveCMD--', self.name)
	-- local tbl = Drequire('game.formationTrain..utils.Debug')[self.name]
	-- if tbl then
	-- 	self:dealData(tbl)
	-- end
end
function FTCommandBase:handleReceive( dict )
	local tbl = self:parseMsg(dict)
	
    if type(tbl) == "boolean" then
        return tbl
    end
    --test yanwei
    -- dump(tbl, 'handleReceive--'..self.name)
    self:dealData(tbl)
	return true
end
function FTCommandBase:dealData( tbl )
	-- donothing
end

return FTCommandBase