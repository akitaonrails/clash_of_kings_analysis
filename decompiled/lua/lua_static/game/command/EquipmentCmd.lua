
-- 升品石合成命令 
ComposeSuitStoneCmd = class("ComposeSuitStoneCmd", LuaCommandBase)

function ComposeSuitStoneCmd:ctor( uuid, num )
	MyPrint("ComposeSuitStoneCmd:ctor", uuid, num)
	LuaCommandBase.ctor(self, "item.compose.suitequipment.store")
	self:putParam("uuid", CCString:create(uuid))
	self:putParam("num", CCInteger:create(num))
end

function ComposeSuitStoneCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "item.compose.suitequipment.store" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ComposeSuitStoneCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyText", getLang(errorCode))
		return true
	end

	EquipmentController:call("getInstance"):endComposeStone(params)

	return true
end



-- 新版套装锻造命令
SuitEquipForgeStoneCmd = class("SuitEquipForgeStoneCmd", LuaCommandBase)

function SuitEquipForgeStoneCmd:ctor(groupId, isUseGold, stoneuuid)
	MyPrint("SuitEquipForgeStoneCmd:ctor", groupId, isUseGold, stoneuuid)
	LuaCommandBase.ctor(self, "suit.create")
	self:putParam("groupId", CCInteger:create(groupId))
	self:putParam("gold", CCInteger:create(isUseGold))
	self:putParam("material", CCString:create(stoneuuid))
	self.m_groupId = groupId
end

function SuitEquipForgeStoneCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "suit.create" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end

	EquipmentController:call("getInstance"):endForgeSuitEquipWithStone(params, self.m_groupId, self.subEquipUuid)

	return true
end


