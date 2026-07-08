require("lua_static.CommonLib.externPlus")

-- 客户端2.7.0以后才加的

LuaCmdController = class("LuaCmdController")

local lccontroller = nil

function LuaCmdController.getInstance(  )
	if nil == lccontroller then
		lccontroller = LuaCmdController.new()
	end
	return lccontroller
end

function LuaCmdController.purge( )
	lccontroller = nil
end

function LuaCmdController:ctor(  )
	self.data = {}
end

function LuaCmdController:sendCmd( cmd )
	if nil == cmd then
		return false
	end
	if nil == cmd.name then
		return false
	end
	LuaController:call("sendCMD", tostring(cmd.name), cmd.data)
	table.insert(self.data, #self.data + 1, cmd)
	return true;
end

function LuaCmdController:onGetCmdBack( dict )
	if nil == dict then
		return
	end
	local location = 0
	local cmd = nil
	for i,v in ipairs(self.data) do
		if v:handleReceive(dict) ~= false then
			location = i
			cmd = v
			break
		end
	end
	if location > 0 and location <= table.getn(self.data) then
		cmd:releaseData()
		table.remove(self.data, location)
		-- MyPrint(table.getn(self.data))
	end
end