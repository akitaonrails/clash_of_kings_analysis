

local NationalWarHospitalController = class("NationalWarHospitalController")
local _NationalWarHospitalController = _NationalWarHospitalController or nil

-------------------------------------------- 国战医院信息 --------------------------------------------
local NATIONALWAR_HOSPITAL_INFO_COMMAND = "hospital.info"
local NationalWarHospitalInfoCommand = class("NationalWarHospitalInfoCommand", LuaCommandBase)

function NationalWarHospitalInfoCommand:create(type)
    local ret = NationalWarHospitalInfoCommand.new()
    ret:initWithName(NATIONALWAR_HOSPITAL_INFO_COMMAND)
    ret:putParam("type", CCInteger:create(tonumber(type)))
    return ret
end

function NationalWarHospitalInfoCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalInfoCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_INFO_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalInfoCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end
    NationalWarHospitalController.getInstance():refreshFromData(tbl)
    return true
end
-------------------------------------------- 国战医院信息 --------------------------------------------

-------------------------------------------- 治疗 --------------------------------------------
local NATIONALWAR_HOSPITAL_CURE_COMMAND = "hospital.cureDead"
local NationalWarHospitalCureCommand = class("NationalWarHospitalCureCommand", LuaCommandBase)

function NationalWarHospitalCureCommand:create(type, isBuyRes, treatList)
	local ret = NationalWarHospitalCureCommand.new()
    ret:initWithName(NATIONALWAR_HOSPITAL_CURE_COMMAND)
    ret:putParam("type", CCInteger:create(tonumber(type)))
    ret:putParam("isBuyRes", CCInteger:create(tonumber(isBuyRes)))
	ret.cmdTreatList = {}
	local hospitalInfo = CCDictionary:create()
	for k,v in pairs(treatList) do
		if v.prepareToTreat > 0 then
			hospitalInfo:setObject(CCInteger:create(v.prepareToTreat), tostring(v.armyId))
    		v.id = v.armyId
    		table.insert(ret.cmdTreatList, v)
    	end
    end
	ret:putParam('hospitalInfo', hospitalInfo)
    
    return ret
end

function NationalWarHospitalCureCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalCureCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_CURE_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalCureCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
	end
	NationalWarHospitalController.getInstance():onCureRet(params, self.cmdTreatList)
    return true
end
-------------------------------------------- 治疗 --------------------------------------------

-------------------------------------------- 立即治疗 --------------------------------------------
local NATIONALWAR_HOSPITAL_CURE_DIRECTLY_COMMAND = "hospital.cureDirect"
local NationalWarHospitalCureDirectlyCommand = class("NationalWarHospitalCureDirectlyCommand", LuaCommandBase)

function NationalWarHospitalCureDirectlyCommand:create(type, multySpeedType, items,treatList)
	local ret = NationalWarHospitalCureDirectlyCommand.new()
	ret:initWithName(NATIONALWAR_HOSPITAL_CURE_DIRECTLY_COMMAND)
	ret:putParam("type", CCInteger:create(tonumber(type)))
    ret:putParam("multySpeedType", CCInteger:create(tonumber(multySpeedType)))
    ret:putParam("items", CCString:create(tostring(items)))
    local hospitalInfo = CCDictionary:create()
    for k,v in pairs(treatList) do
        if v.prepareToTreat > 0 then
            hospitalInfo:setObject(CCInteger:create(v.prepareToTreat), tostring(v.armyId))
        end
    end
    ret:putParam('hospitalInfo', hospitalInfo)
    return ret
end

function NationalWarHospitalCureDirectlyCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalCureDirectlyCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_CURE_DIRECTLY_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalCureDirectlyCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
	end
	NationalWarHospitalController.getInstance():onCureDirectlyRet(params)
    return true
end
-------------------------------------------- 立即治疗 --------------------------------------------

-------------------------------------------- 治疗结束 --------------------------------------------
local NATIONALWAR_HOSPITAL_CURE_FINISH_COMMAND = "alliance.hospital.curefinish"
local NationalWarHospitalCureFinishCommand = class("NationalWarHospitalCureFinishCommand", LuaCommandBase)

function NationalWarHospitalCureFinishCommand:create(quid)
	local ret = NationalWarHospitalCureFinishCommand.new()
	ret:initWithName(NATIONALWAR_HOSPITAL_CURE_FINISH_COMMAND)
	ret:putParam("quid", CCString:create(tostring(quid)))
    return ret
end

function NationalWarHospitalCureFinishCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalCureFinishCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_CURE_FINISH_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalCureFinishCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
	end
	NationalWarHospitalController.getInstance():onCureFinishRet(params)
    return true
end
-------------------------------------------- 治疗结束--------------------------------------------

-------------------------------------------- 取消治疗 （预留） --------------------------------------------
local NATIONALWAR_HOSPITAL_CURE_CANNEL_COMMAND = "hospital.cancel"
local NationalWarHospitalCureCannelCommand = class("NationalWarHospitalCureCannelCommand", LuaCommandBase)

function NationalWarHospitalCureCannelCommand:create(quid, callBack)
	local ret = NationalWarHospitalCureCannelCommand.new()
	ret:initWithName(NATIONALWAR_HOSPITAL_CURE_CANNEL_COMMAND)
	ret:putParam("quid", CCString:create(tostring(quid)))
	ret._callBack = callBack
	ret.isError = false
    return ret
end

function NationalWarHospitalCureCannelCommand:errorCallBack( tbl )
    self.isError = true
end

function NationalWarHospitalCureCannelCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalCureCannelCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_CURE_CANNEL_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalCureCannelCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
	end
	if self._callBack and not self.isError then
        self._callBack(tbl)
    end
    return true
end
-------------------------------------------- 取消治疗--------------------------------------------

-------------------------------------------- 解雇伤兵 （预留）--------------------------------------------
local NATIONALWAR_HOSPITAL_ARMY_FIRE_COMMAND = "hospital.firewounded"
local NationalWarHospitalArmyFireCommand = class("NationalWarHospitalArmyFireCommand", LuaCommandBase)

function NationalWarHospitalArmyFireCommand:create(id ,num)
	local ret = NationalWarHospitalArmyFireCommand.new()
	ret:initWithName(NATIONALWAR_HOSPITAL_ARMY_FIRE_COMMAND)
	ret:putParam("id", CCString:create(id))
    ret:putParam("num", CCInteger:create(tonumber(num)))
    return ret
end

function NationalWarHospitalArmyFireCommand:handleReceive(dict)
    MyPrint("NationalWarHospitalArmyFireCommand handleReceive")
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= NATIONALWAR_HOSPITAL_ARMY_FIRE_COMMAND then
        return false
    end
    local params = dict:objectForKey("params")
    if nil == params then
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)   
    -- dump(tbl,"NationalWarHospitalArmyFireCommand tbl")
    GameController:call("removeWaitInterface")
    if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
	end
	CCSafeNotificationCenter:postNotification('NATIONALWAR_HOSPITAL_ARMY_FIRE_COMMAND', params)
    return true
end
-------------------------------------------- 解雇伤兵--------------------------------------------

function NationalWarHospitalController.getInstance ()
	if not _NationalWarHospitalController then
		_NationalWarHospitalController = NationalWarHospitalController.new()
	end
	return _NationalWarHospitalController
end

function NationalWarHospitalController:ctor ()
    self.capacity = 0 -- 医院容量
    self.deadNum = 0 -- 当前医院死兵总数
    self.haveCure = 0 -- 当前阶段已经治疗数
    self.cureMax = 0 -- 当前阶段治疗兵数上限
    self.disCount = 0 -- 当前折扣
    self.healNum = 0 -- 当前正在治疗的总士兵数
end

-- 获取当前治疗队列信息
function NationalWarHospitalController:getCureQueueInfo ()
	local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NATIONALWAR_HOSPITAL)
	if qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):call("allQueuesInfo")
        local timeLeft = allQueuesInfos[qid]:getProperty('finishTime') - getWorldTime()
        if timeLeft > 0 then
            return allQueuesInfos[qid]
        else
            return nil
        end
	end
end

-- 治疗list
function NationalWarHospitalController:retrieveTreatList ()
    local treatList = GlobalData:call('shared'):getProperty('nationalWarTreatList')
    local ret = {}
    for k,v in pairs(treatList) do
    	local treatInfo = {}
    	treatInfo.armyId = v:getProperty('armyId')
    	treatInfo.dead = v:getProperty('dead')
    	if treatInfo.dead > 0 then
	    	treatInfo.heal = v:getProperty('heal')
    		treatInfo.prepareToTreat = v:getProperty('prepareToTreat')
    		table.insert(ret, treatInfo)
    	end
    end
    --dump(ret, 'NationalWarHospitalController:retrieveTreatList')
    return ret
end

-- 请求国战医院界面信息
function NationalWarHospitalController:requestData (type)
	local reqCmd = NationalWarHospitalInfoCommand:create(type)
	reqCmd:send()
end

-- 国战医院信息处理
function NationalWarHospitalController:refreshFromData (params)
    dump(params, 'NationalWarHospitalController:refreshFromData')
    self:updateInfo(params)
end

function NationalWarHospitalController:updateInfo(tbl)
    -- dump(tbl, 'NationalWarHospitalController:updateInfo')
    if tbl.capacity then
        self.capacity = tonumber(tbl.capacity)
    end
    if tbl.healNum then
        self.healNum = tonumber(tbl.healNum)
    end
    if tbl.cure then
        self.healNum = tonumber(tbl.cure)
    end
    self.deadNum = tonumber(tbl.deadNum or 0)
    self.haveCure = tonumber(tbl.haveCure or 0)
    self.cureMax = tonumber(tbl.cureMax or 0)
    self.disCount = tonumber(tbl.disCount or 0)
    if tbl.hospital then
        local armyCtl = ArmyController:call('getInstance')
        for k,v in pairs(tbl.hospital) do
            armyCtl:call('refreshNationalWarTreat', luaToDict(v))
        end
    end
    CCSafeNotificationCenter:call("postNotification", "NationalWarHospitalView_updateUi")
end

-- 治疗
function NationalWarHospitalController:cure (type, isBuyRes, treatList)
	local reqCmd = NationalWarHospitalCureCommand:create(type, isBuyRes, treatList)
	reqCmd:send()
end

function NationalWarHospitalController:onCureRet (params, cmdTreatList)
	dump(cmdTreatList, 'cmdTreatList')
	local armyCtl = ArmyController:call('getInstance')
	for k,treat in pairs(cmdTreatList) do
		treat.dead = tostring(treat.dead - treat.prepareToTreat)
		treat.heal = tostring(treat.prepareToTreat)
        armyCtl:call('refreshNationalWarTreat', luaToDict(treat))
	end
    QueueController:call('addQueueInfo', params:objectForKey('queue'))
    -- 更新资源
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    resourceInfo:call("setResourceData", params)
    local tbl = dictToLuaTable(params)
    -- 更新界面
    self:updateInfo(tbl)
end

-- 立即治疗
function NationalWarHospitalController:cureDirectly (type, multySpeedType, items, treatList)
	local reqCmd = NationalWarHospitalCureDirectlyCommand:create(type, multySpeedType, items, treatList)
	reqCmd:send()
end

function NationalWarHospitalController:onCureDirectlyRet (params)
	local tbl = dictToLuaTable(params)
	dump(tbl, 'NationalWarHospitalController:onCureDirectlyRet')
	
	local armyCtl = ArmyController:call('getInstance')
	if tbl.army then
        armyCtl:call('refreshArmyFreeNumByArray', luaToArray(tbl.army))
    end
    armyCtl:call('setNationalWarTreatEndTime', 0)
    if tbl.hospital then
        for k,v in pairs(tbl.hospital) do
        	v.heal = 0
            armyCtl:call('refreshNationalWarTreat', luaToDict(v))
        end
    end
    
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    resourceInfo:call("setResourceData", params)
    self:updateInfo(tbl)
end

-- 治疗结束
function NationalWarHospitalController:cureFinish (quid)
    -- local reqCmd = NationalWarHospitalCureFinishCommand:create(quid)
    -- reqCmd:send()
    -- 治疗结束刷新界面
    local reqCmd = NationalWarHospitalInfoCommand:create(1)
	reqCmd:send()
end

function NationalWarHospitalController:onCureFinishRet (params)
    CCSafeNotificationCenter:postNotification('NATIONALWAR_HOSPITAL_CURE_FINISH_COMMAND')
end

-- 解雇 （预留接口）
function NationalWarHospitalController:fireTreatCmd (id, num)
    local reqCmd = NationalWarHospitalArmyFireCommand:create(id, num)
	reqCmd:send()
end

function NationalWarHospitalController:onFireTreatList(tbl)
	local hospital = tbl.hospital
	if not hospital then
		return
	end

	local treatList = GlobalData:call('shared'):getProperty('nationalWarTreatList')
	local ret = {}
	for k,v in pairs(treatList) do
		local treatInfo = {}
		treatInfo.armyId = v:getProperty('armyId')
		treatInfo.dead = v:getProperty('dead')

		if treatInfo.armyId == hospital.id then
			treatInfo.dead = tonumber(hospital.dead)
			v:setProperty("dead", tonumber(hospital.dead))
		end

		if treatInfo.dead > 0 then
			treatInfo.heal = v:getProperty('heal')
			treatInfo.prepareToTreat = v:getProperty('prepareToTreat')
			table.insert(ret, treatInfo)
		end
	end
	-- dump(ret, 'NationalWarHospitalController:retrieveTreatList')
	return ret
end

-- 取消治疗（预留接口）
function NationalWarHospitalController:handlePushTreated (data)
	if not data then
		return
	end

	local armyCtl = ArmyController:call('getInstance')
    if data.hospital then
        for k,v in pairs(data.hospital) do
            armyCtl:call('refreshNationalWarTreat', luaToDict(v))
        end
    end
end

return NationalWarHospitalController
