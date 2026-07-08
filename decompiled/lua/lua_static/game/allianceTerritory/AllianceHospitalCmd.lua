
CMD_ALLIANCE_HOSPITAL_CREATE = 'territory.hospital.create'
CMD_ALLIANCE_HOSPITAL_CANCEL = 'territory.hospital.cancel'
CMD_PUSH_TERRITORY_HOSPITAL_CREATE = 'push.territory.hospital.create' -- 领地医院创建
CMD_PUSH_TERRITORY_HOSPITAL_UPDATE = 'push.territory.hospital.update' -- 领地医院状态更新
CMD_PUSH_TERRITORY_HOSPITAL_CANCEL = 'push.territory.hospital.cancel' -- 领地医院取消
CMD_ALLIANCE_HOSPITAL_CURE = 'alliance.hospital.cure'
CMD_ALLIANCE_HOSPITAL_CURE_DIRECTLY = 'alliance.hospital.curedirectly'
CMD_ALLIANCE_HOSPITAL_CURE_FINISH = 'alliance.hospital.curefinish'
CMD_ALLIANCE_HOSPITAL_INFO = 'alliance.hospital.info' -- 全部
CMD_PUSH_ALLIANCE_HOSPITAL_TREAT = 'push.alliance.hospital.treat' -- 个人伤兵信息
CMD_ALLIANCE_HOSPITAL_CHECK = "alliance.hospital.check"

-- create
local AllianceHospitalCreateCmd = class("AllianceHospitalCreateCmd", LuaCommandBase)
function AllianceHospitalCreateCmd:ctor (point)
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CREATE)
	self:putParam("point", CCInteger:create(point))
	MyPrint("AllianceHospitalCreateCmd new")
end

function AllianceHospitalCreateCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CREATE then
		return false
	end
	local rawData = dictToLuaTable(dict)
	dump(rawData, 'AllianceHospitalCreateCmd:handleReceive')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCreateCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCreateCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	return true
end

-- info
local AllianceHospitalInfoCmd = class("AllianceHospitalInfoCmd", LuaCommandBase)
function AllianceHospitalInfoCmd:ctor (point)
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_INFO)
	-- self:putParam("point", CCInteger:create(point))
	MyPrint("AllianceHospitalInfoCmd new")
end

function AllianceHospitalInfoCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_INFO then
		return false
	end
	-- local rawData = dictToLuaTable(dict)
	-- dump(rawData, 'AllianceHospitalInfoCmd:handleReceive')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalInfoCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalInfoCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local tbl = dictToLuaTable(params)
	dump(tbl, 'AllianceHospitalInfoCmd:handleReceive')
	AllianceHospitalController.getInstance():refreshFromData(tbl)

	return true
end

-- cancel
local AllianceHospitalCancelCmd = class("AllianceHospitalCancelCmd", LuaCommandBase)
function AllianceHospitalCancelCmd:ctor (uid, point)
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CANCEL)
	self:putParam('uid', CCString:create(uid))
	self:putParam('point', CCInteger:create(point))
	MyPrint("AllianceHospitalCancelCmd new")
end

function AllianceHospitalCancelCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CANCEL then
		return false
	end
	local rawData = dictToLuaTable(dict)
	dump(rawData, 'AllianceHospitalCancelCmd:handleReceive')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCancelCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCancelCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	return true
end

-- cure
local AllianceHospitalCureCmd = class("AllianceHospitalCureCmd", LuaCommandBase)

function AllianceHospitalCureCmd:ctor (treatList)
	dump(treatList, "AllianceHospitalCureCmd new")
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CURE)
	self.cmdTreatList = {}
	local hospitalInfo = CCDictionary:create()
	for k,v in pairs(treatList) do
		if v.prepareToTreat > 0 then
			hospitalInfo:setObject(CCInteger:create(v.prepareToTreat), tostring(v.armyId))
    		v.id = v.armyId
    		table.insert(self.cmdTreatList, v)
    	end
    end
	self:putParam('hospitalInfo', hospitalInfo)
    	-- self:putParam('107200', CCInteger:create(5))
end

function AllianceHospitalCureCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CURE then
		return false
	end
	local rawData = dictToLuaTable(dict)
	dump(rawData, 'AllianceHospitalCureCmd:handleReceive')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCureCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCureCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	AllianceHospitalController.getInstance():onCureRet(params, self.cmdTreatList)
	return true
end

-- finish cure
local AllianceHospitalCureFinishCmd = class("AllianceHospitalCureFinishCmd", LuaCommandBase)

function AllianceHospitalCureFinishCmd:ctor (quid)
	--Dprint("@@ AllianceHospitalCureFinishCmd", quid)
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CURE_FINISH)
	MyPrint("AllianceHospitalCureFinishCmd new")

	self:putParam("quid", CCString:create(tostring(quid)))
end

function AllianceHospitalCureFinishCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CURE_FINISH then
		return false
	end
	local params = dict:objectForKey("params")
	local rawData = dictToLuaTable(params)
	dump(rawData, 'AllianceHospitalCureFinishCmd:handleReceive')
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCureFinishCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCureFinishCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	AllianceHospitalController.getInstance():onCureFinishRet(params)
	return true
end

-- cure directly
local AllianceHospitalCureDirectlyCmd = class("AllianceHospitalCureDirectlyCmd", LuaCommandBase)

function AllianceHospitalCureDirectlyCmd:ctor (type, treatList)
	dump(treatList, "AllianceHospitalCureDirectlyCmd new")
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CURE_DIRECTLY)
	self:putParam('M__REQUEST_ID__H', CCString:create(type))
	if 'directly1' == type then -- 金币治疗
		dump(treatList, "AllianceHospitalCureDirectlyCmd new")
		local hospitalInfo = CCDictionary:create()
		for k,v in pairs(treatList) do
			if v.prepareToTreat > 0 then
				hospitalInfo:setObject(CCInteger:create(v.prepareToTreat), tostring(v.armyId))
	    	end
	    end
		self:putParam('hospitalInfo', hospitalInfo)
    	-- self:putParam('107200', CCInteger:create(5))
	elseif 'directly2' == type then

	end
	MyPrint("AllianceHospitalCureDirectlyCmd new")
end

function AllianceHospitalCureDirectlyCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CURE_DIRECTLY then
		return false
	end
	-- local rawData = dictToLuaTable(dict)
	-- dump(rawData, 'AllianceHospitalCureDirectlyCmd:handleReceive')
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCureDirectlyCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCureDirectlyCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	AllianceHospitalController.getInstance():onCureDirectlyRet(params)
	return true
end

---------------------------------------------------------------------

local AllianceHospitalCheckCmd = class("AllianceHospitalCheckCmd", LuaCommandBase)
function AllianceHospitalCheckCmd:ctor (type)
	self.super.ctor(self, CMD_ALLIANCE_HOSPITAL_CHECK)
	MyPrint("AllianceHospitalCheckCmd new")
end

function AllianceHospitalCheckCmd:handleReceive (dict)
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= CMD_ALLIANCE_HOSPITAL_CHECK then
		return false
	end
	local params = dict:objectForKey("params")
	if nil == params then
		MyPrint("ERROR: AllianceHospitalCheckCmd:handleReceive nil == params")
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("ERROR: AllianceHospitalCheckCmd:handleReceive ... errorCode .. " .. errorCode)
	 	CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end
	
	AllianceHospitalController.getInstance():getHospitalCheckInfoFromServer(params)
	return true
end

function createCmd (type, param1)
	MyPrint('AllianceHospitalCmd createCmd', type)
	dump(param1, 'AllianceHospitalCmd createCmd')
	if type == "create" then
		return AllianceHospitalCreateCmd.new(param1)
	elseif type == "cancel" then
		return AllianceHospitalCancelCmd.new(param1.uid, param1.point)
	elseif type == "info" then
		return AllianceHospitalInfoCmd.new()
	elseif type == "cure" then
		return AllianceHospitalCureCmd.new(param1)
	elseif type == "cureFinish" then
		return AllianceHospitalCureFinishCmd.new(param1)
	elseif type == "cureDirectly" then
		return AllianceHospitalCureDirectlyCmd.new(param1.type, param1.treatList)
	elseif type == "check" then
		return AllianceHospitalCheckCmd.new()
	else
		MyPrint("createCmd Error: not cmdType", type)
	end
end

return createCmd

