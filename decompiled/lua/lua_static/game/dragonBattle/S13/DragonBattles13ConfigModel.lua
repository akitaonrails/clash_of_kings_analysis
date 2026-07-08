-- 巨龙S13配置
local DragonBattles13ConfigModel = class('DragonBattles13ConfigModel')
function DragonBattles13ConfigModel:create(  )
	local model = DragonBattles13ConfigModel.new()
	model:initModel()
	return model
end

local UnlockOpType = {
    Repair              = 1,--1 建筑修复
    CrystalCollect      = 2,--2 晶矿采集
    BuffUnlock          = 3,--3 buff解锁
    BuffUse             = 4,--4 buff使用
}
function DragonBattles13ConfigModel:initModel(  )
    self.m_buildingIds = nil
    self.m_buildIdToBuildingIdMap = {}

	self.m_dragon_building_cfg = nil
    self.m_dragon_stage_cfg = nil
    self.m_dragon_battle_buff_cfg = nil
    self.m_dragon_battle_buff_unlock_cfg = nil
    self.m_dragon_battle_buffSkillMap = nil
    self.m_dragonBuffIdLevel = {}
    self.m_maxLv = 0
    self.m_unLockTotalNum = 0
    self:initBuildingConfig()
    self:getDBStageCfg()
    self:getDragonBuffUnlockCfg()
end

----------------------------- cfg server start -----------------------------
function DragonBattles13ConfigModel:getMaxDBRepairNum()
    local count = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k1")
    return atoi(count) or 5
end

-- 获取修理建筑cfg
function DragonBattles13ConfigModel:getRepairingCfg()
    -- K5 x秒结算一次状态修复值
    -- K6 y个兵提供建筑修复值
    -- K7 每次结算修复值n
    local time = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k5")
    local soilderCount = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k6")
    local oneRepairNum = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k7")
    time = atoi(time) or 0
    soilderCount = atoi(soilderCount) or 0
    oneRepairNum = atoi(oneRepairNum) or 0
    return time,soilderCount,oneRepairNum
end

----------------------------- cfg build start -----------------------------
function DragonBattles13ConfigModel:initBuildingConfig()
    if not self.m_buildingIds or table.isNilOrEmpty(self.m_dragon_building_cfg) then
		self.m_buildingIds = {}
		local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build_c")
        self.m_dragon_building_cfg = xmlData
		for id,v in pairs(xmlData or {}) do
			table.insert(self.m_buildingIds, id)
            self.m_buildIdToBuildingIdMap[v.item_id] = id
		end
    end
end

function DragonBattles13ConfigModel:getDragonnBuildCfgById(id)
    local cfg = self.m_dragon_building_cfg and self.m_dragon_building_cfg[id] or nil
    return cfg
end

function DragonBattles13ConfigModel:getDBBuildDesc(_type)
    local desc = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build_c")
    for k,v in pairs(xmlData or {}) do
        if atoi(v.type) == _type then
            desc = getLang(v.desc)
            break
        end
    end
    return desc
end

function DragonBattles13ConfigModel:getDBBuildNameAndState(_type,state)
    local buildName = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("wa_build")
    for k,v in pairs(xmlData or {}) do
        if atoi(v.type) == atoi(_type) then
            buildName = getLang(v.name)
            break
        end
    end
    local stateStr =self:getDBBuildStateStr(state)
    return buildName, stateStr
end

function DragonBattles13ConfigModel:getDBBuildStateStr(state)
    local stateStr = ""
    if state ~= nil then
        if state == "0" then
            stateStr = getLang("115309")
        elseif state == "1" then
            stateStr = getLang("165044")
        end
        if not string.isNilOrEmpty(stateStr) then
            stateStr = "("..stateStr..")"
        end
    end
    return stateStr
end

function DragonBattles13ConfigModel:getDBBuildNameByBuildingId(buildingId)
    local _cfg = self:getDragonnBuildCfgById(buildingId)
    local buildName = _cfg and self:getDBBuildNameAndState(atoi(_cfg.type)) or ""
    local posStr = ""
    if _cfg and _cfg.location then
        local locationTbl = string.split(_cfg.location, ";")
        posStr = _cfg and string.format("(X:%d,Y:%d)", locationTbl[1],locationTbl[2]) or ""
    end
    return buildName,posStr
end

----------------------------- cfg stage start -----------------------------
function DragonBattles13ConfigModel:getDBStageCfg()
    if self.m_dragon_stage_cfg then
        return self.m_dragon_stage_cfg
    end
    
    local temp = {}
    local xmlData = luaXmlController:getGroupByKey("dragon_battle_stage")
    for k,v in pairs(xmlData) do
        local unlockDBFList = {}
        if not string.isNilOrEmpty(v.unlock_building) then
            local vec = string.split(v.unlock_building,"|")
            for index, value in ipairs(vec) do
                unlockDBFList[value] = true
            end
        end
        v.unlockDBFList = unlockDBFList
        local unlockDBFfunctionList = {}
        local tmpvec = string.split(v.unlock_function,"|")
        for _, v2 in ipairs(tmpvec) do
            unlockDBFfunctionList[atoi(v2)] = true
        end
        v.unlockDBFfunctionList = unlockDBFfunctionList
        temp[atoi(v.stage)] = v
    end
    self.m_dragon_stage_cfg = temp
    
    for stage, value in ipairs(temp) do
        local unlockBuildList = {}
        for index, _id in ipairs(self.m_buildingIds) do
            local isUnlock = value.unlockDBFList[_id] == true
            local unLockStageNum = 0
            if not isUnlock then
                unLockStageNum = self:getBuildingUnLockStageNum(1, _id, stage)
            end
            unlockBuildList[_id] = {isUnlock = isUnlock, unLockStageNum = unLockStageNum}
        end
        value.unlockBuildList = unlockBuildList

        local unlockFunctionList = {}
        for key, _opType in pairs(UnlockOpType) do
            local isUnlock = value.unlockDBFfunctionList[_opType] == true
            local unLockStageNum = 0
            if not isUnlock then
                unLockStageNum = self:getBuildingUnLockStageNum(2, _opType, stage)
            end
            unlockFunctionList[_opType] = {isUnlock = isUnlock, unLockStageNum = unLockStageNum}
        end
        value.unlockFunctionList = unlockFunctionList
    end

    return self.m_dragon_stage_cfg
end

function DragonBattles13ConfigModel:getDBBuildId(_itemId)
    return self.m_buildIdToBuildingIdMap[_itemId]
end

function DragonBattles13ConfigModel:getStageCfgByNum(stageNum)
    local dragon_stage_cfg = self:getDBStageCfg()
    return dragon_stage_cfg[stageNum] or {}
end

-- 获取解锁的阶段
--[[@_type 1建筑 2操作
    @_id 类型1:建筑id 类型2:操作
    @_curstageNum 当前阶段
--]]
function DragonBattles13ConfigModel:getBuildingUnLockStageNum(_type, _targetStr, _curstageNum)
	local function checkIsUnlock(_type, _cfg, _targetStr)
		local state = _cfg.unlockDBFList[_targetStr]
        if _type == 2 then
            state = _cfg.unlockDBFfunctionList[_targetStr]
        end
		return state
	end

	local unLockStageNum = -1
	local num = _curstageNum>0 and _curstageNum or 1
    while num > 0 do
		local nextStage = num + 1
		local nextCfg = self.m_dragon_stage_cfg and self.m_dragon_stage_cfg[nextStage] or nil
		if not nextCfg then
			num = -1
			break
		end
		local state = checkIsUnlock(_type, nextCfg, _targetStr)
		if state then
			unLockStageNum = nextStage
			num = -1
		else
			num = num + 1
		end
    end
	return unLockStageNum
end

function DragonBattles13ConfigModel:setUnLockTime(stageData)
	local dragon_stage_cfg = self:getDBStageCfg()
    for key, value in pairs(dragon_stage_cfg) do
        for _id,v in pairs(value.unlockBuildList or {}) do
            local unlockTime = 0
            if atoi(v.unLockStageNum) > 0 then
                unlockTime = stageData[v.unLockStageNum].stageStartTime or 0
            end
            v.unlockTime = unlockTime
        end
        for _op,v in pairs(value.unlockFunctionList or {}) do
            local unlockTime = 0
            if atoi(v.unLockStageNum) > 0 then
                unlockTime = stageData[v.unLockStageNum].stageStartTime or 0
            end
            v.unlockTime = unlockTime
        end
    end
    self.m_dragon_stage_cfg = dragon_stage_cfg
end

function DragonBattles13ConfigModel:getUnLockTimeAndStage(_type, _targetStr, _curstageNum,_stages)
    self:getDBStageCfg()

    local time = 0
    local unLockStageNum = -1
    _curstageNum = _curstageNum < 1 and 1 or _curstageNum
    local stageData = self:getStageCfgByNum(_curstageNum)
    if not stageData then
        return time,unLockStageNum
    end
    
    if _type == 1 then
        local data  = stageData.unlockBuildList and stageData.unlockBuildList[_targetStr] or {}
        unLockStageNum = data and data.unLockStageNum or 0
        local curStageServerData = _stages[unLockStageNum]
        time = curStageServerData and curStageServerData.stageStartTime or 0
        return time,num
    end
    if _type == 2 then
        local data  = stageData.unlockFunctionList and stageData.unlockFunctionList[_targetStr] or {}
        unLockStageNum = data and data.unLockStageNum or 0
        local curStageServerData = _stages[unLockStageNum]
        time = curStageServerData and curStageServerData.stageStartTime or 0
    end
    return time,unLockStageNum
end
----------------------------- cfg buff start -----------------------------
function DragonBattles13ConfigModel:getDragonBuffCfg()
    if self.m_dragon_battle_buff_cfg then
        return self.m_dragon_battle_buff_cfg
    end

    self.m_dragon_battle_buff_cfg = {}
    self.m_dragon_battle_buffSkillMap = {}
    local xmlData = luaXmlController:getGroupByKey("dragon_battle_buff")
    for k,v in pairs(xmlData) do
        self.m_dragon_battle_buff_cfg[v.id] = v
        if v.skill_type then
            self.m_dragon_battle_buffSkillMap[v.skill_type] = v
        end
    end
    return self.m_dragon_battle_buff_cfg
end

function DragonBattles13ConfigModel:getDragonBuffCfgById(id)
    local cfg = self:getDragonBuffCfg()
    return cfg[id]
end

function DragonBattles13ConfigModel:getDragonBuffCfgBySkillType(skillType)
    local cfg = self:getDragonBuffCfg()
    return self.m_dragon_battle_buffSkillMap[tostring(skillType)]
end

function DragonBattles13ConfigModel:getDragonBuffUnlockCfg()
    if self.m_dragon_battle_buff_unlock_cfg then
        return self.m_dragon_battle_buff_unlock_cfg
    end

    local temp = {}
    local unLockTotalNum = 0
    local xmlData = luaXmlController:getGroupByKey("dragon_battle_buff_unlock")
    for k,v in pairs(xmlData) do
        local levelNum = atoi(v.level)
        temp[levelNum] = v
        unLockTotalNum = unLockTotalNum + atoi(v.num)
        if not string.isNilOrEmpty(v.buffs) then
            local tmpVec = string.split(v.buffs, "|")
            for i, buffId in ipairs(tmpVec) do
                self.m_dragonBuffIdLevel[buffId] = {level = levelNum, index = i}
            end
        end
        if levelNum > self.m_maxLv then
            self.m_maxLv = levelNum
        end
    end
    self.m_unLockTotalNum = unLockTotalNum

    self.m_dragon_battle_buff_unlock_cfg = temp
    return self.m_dragon_battle_buff_unlock_cfg
end

function DragonBattles13ConfigModel:getDragonBuffIdLevelMap()
    return self.m_dragonBuffIdLevel
end

function DragonBattles13ConfigModel:getDragonBuffUnlockCfgByLevel(level)
    local cfg = self:getDragonBuffUnlockCfg()
    return cfg[tonumber(level)]
end

function DragonBattles13ConfigModel:getMaxLv()
    if self.m_maxLv == 0 then
        self:getDragonBuffUnlockCfg()
    end
    return self.m_maxLv
end

function DragonBattles13ConfigModel:getUnlockTotalNum()
    if self.m_unLockTotalNum == 0 then
        self:getDragonBuffUnlockCfg()
    end
    return self.m_unLockTotalNum
end

return DragonBattles13ConfigModel
