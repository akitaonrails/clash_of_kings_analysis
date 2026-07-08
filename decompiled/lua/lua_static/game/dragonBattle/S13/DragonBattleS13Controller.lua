-- 巨龙S13
local DragonBattleS13Controller = class("DragonBattleS13Controller")
local _instance = _instance or nil

function DragonBattleS13Controller.getInstance()
    if not _instance then
        _instance = DragonBattleS13Controller.new()
    end
    return _instance
end

function DragonBattleS13Controller:ctor()
    self.m_configModel = require('game.dragonBattle.S13.DragonBattles13ConfigModel'):create()
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()

    self:initData()
end

function DragonBattleS13Controller:initData()
    self.m_currentStage = 0
    self.m_currentStageEndTime = 0
    self.m_DBFBuilding = {}
    self.m_DBFBuildIdIndex = {}
    self.m_stages = {}
    self.m_buildIdToBuildingIdMap = {}
    self.BuffsNodeBuild = {}
    self.BuffsNodeCityTile = {}
end

function DragonBattleS13Controller:getConfigModel()
    return self.m_configModel
end

function DragonBattleS13Controller:purge()
    self:initData()
end

----------------------------- cfg start -----------------------------
-- 阶段可操作类型
local UnlockOpType = {
    Repair              = 1,--1 建筑修复
    CrystalCollect      = 2,--2 晶矿采集
    BuffUnlock          = 3,--3 buff解锁
    BuffUse             = 4,--4 buff使用
}
DragonBattleS13Controller.UnlockOpType = UnlockOpType
-- 检查是否开启操作
function DragonBattleS13Controller:checkStageOpenOp(opType, _stageNum)
    local stageNum = stageNum or self.m_currentStage
    local cfg = self.m_configModel:getDBStageCfg()
    local v = cfg[stageNum]
    if not v then return false end
    local isOpen = v.unlockDBFfunctionList[opType] == true
    return isOpen
end

function DragonBattleS13Controller:getBuildingUnlockTime(buildingId, _stageNum)
    local stageNum = _stageNum or self.m_currentStage
    local data = self.m_configModel:getStageCfgByNum(stageNum)
    local _time = 0
    local buildingData = data.unlockBuildList and data.unlockBuildList[buildingId] or {}
    if buildingData then
        local _stages = self.m_stages
        local unLockStageNum = buildingData and buildingData.unLockStageNum or 0
        local curStageServerData = _stages[unLockStageNum]
        time = curStageServerData and curStageServerData.stageStartTime or 0
        _time = atoi(time)
        return _time
    end
    return _time
end

----------------------------- data start -----------------------------
function DragonBattleS13Controller:initWorldDB(tbl)
    local worldData = tbl.world
    if not worldData then
        return
    end
    -- dump(worldData,"DragonBattleS13Controller worldData")
    if worldData.DBFBuilding then
        for index, value in ipairs(worldData.DBFBuilding) do
            self:updateDBFBuilding(value)
        end
        self.m_dbCrystalCtrl:onDBCrystalResourceTimeRefresh(worldData.DBFBuilding)
    end
    if worldData.DBFBuff then -- 已解锁buff
        require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():initDBFBuffData(worldData.DBFBuff)
    end
    if worldData.DBFStage then
        self:updateDBFStage(worldData.DBFStage, true)
    end
    if worldData.DBFPlayer then -- 玩家buff
        self:initDBFPlayer(worldData.DBFPlayer)
    end
    if worldData.DBFAllianceBuff then -- 联盟buff
        self:initDBFAllianceBuff(worldData.DBFAllianceBuff)
    end
end

function DragonBattleS13Controller:initDBFPlayer(tbl)
    -- dump(tbl,"initDBFPlayer tbl")
    require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():initDBFPlayerBuff(tbl)
end

function DragonBattleS13Controller:initDBFAllianceBuff(tbl)
    require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance():initDBFAllianceBuff(tbl)
end

function DragonBattleS13Controller:updateDBFStageData(tbl)
    if tbl.currentStage then
        self.m_currentStage = atoi(tbl.currentStage)
    end
    if tbl.currentStageEndTime then
        local changeTime = GlobalDataCtr.changeTime(atoi(tbl.currentStageEndTime)/1000)
        local timeStr = string.format("%.0f", changeTime)
        self.m_currentStageEndTime = atoi(timeStr)
    end

    if tbl.newStage and self.m_currentStage < atoi(tbl.newStage) then
        if tbl.oldStage then
            self.m_oldStage = atoi(tbl.oldStage)
            GlobalData:call("shared"):setProperty("dbPreStageNum",atoi(tbl.m_oldStage))
        end
        if tbl.newStage then
            self.m_currentStage = atoi(tbl.newStage)
        end
        if tbl.stageEndTime then
            local changeTime = GlobalDataCtr.changeTime(atoi(tbl.stageEndTime)/1000)
            local timeStr = string.format("%.0f", changeTime)
            self.m_currentStageEndTime = atoi(timeStr)
        end
    end
    
    if tbl.stages then
        for key, value in pairs(tbl.stages or {}) do
            self.m_stages[atoi(value.stage)] = value
        end
        
        self.m_configModel:setUnLockTime(self.m_stages)
    end
end

function DragonBattleS13Controller:updateDBFStage(tbl, isInit)
    self:updateDBFStageData(tbl)
    self:updateStageLockByNum()
    
    GlobalData:call("shared"):setProperty("dbCurStageNum", self.m_currentStage)
    GlobalData:call("shared"):setProperty("dbCurStageEndTime", self.m_currentStageEndTime)
    local cfg = self.m_configModel:getStageCfgByNum(self.m_currentStage)
    local stageName = cfg and cfg.name or ""
    local unlockBuildings = cfg and cfg.unlock_building or ""
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(stageName), "stageName")
    dict:setObject(CCString:create(unlockBuildings), "unlockBuilding")
	CCSafeNotificationCenter:postNotification("db.stage.change", dict)
end

-- 更新建筑阶段锁定状态
function DragonBattleS13Controller:updateStageLockByNum(_stageNum)
	local stageNum = _stageNum or self.m_currentStage
	local curCfg = self.m_configModel:getStageCfgByNum(stageNum)
    if table.isNilOrEmpty(curCfg) or string.isNilOrEmpty(curCfg.unlock_building) then
        return
    end
    local vec = string.split(curCfg.unlock_building,"|")
    if GlobalData:call("shared"):getProperty("obing") then
        require("game.dragonBattle.DragonBattleOBController").getInstance():updateStageLockByNum(stageNum, curCfg.unlock_building)
        return
	end
    for key, v1 in pairs(self.m_DBFBuilding) do
        v1.stageLock = true
        for index, v2 in ipairs(vec) do
            if v1.buildingId == v2 then
                v1.stageLock = false
                break
            end
        end
    end
end

function DragonBattleS13Controller:onDBBuildFixUpdate(dict)
    local data = dictToLuaTable(dict)
    local pointIndex = self.m_DBFBuildIdIndex[data.buildingId]
    local buildingData = self.m_DBFBuilding[pointIndex]
    if data.state == "2" and buildingData and buildingData.state ~= data.state then
        local _cfg = self.m_configModel:getDragonnBuildCfgById(data.buildingId)
        local buildName = _cfg and self.m_configModel:getDBBuildNameAndState(atoi(_cfg.type)) or ""
        gNotifierCenter:trigger("msg_addDBTip", {stageKey = "Building",allianceName = data.allianceName, buildName = buildName})
    end
    if buildingData then
        buildingData.state = data.state
        buildingData.fixStartTime = data.fixStartTime
        buildingData.fixEndTime = data.fixEndTime
        buildingData.fixValue = data.fixValue
        buildingData.maxFixValue = data.maxFixValue
    end

    for key, uuid in pairs(data.marchIds or {}) do
        local info = WorldController:call("getWorldMarchInfoByUuid",  uuid)
        if (info  and info:getProperty("ownerType") == PlayerType.PlayerSelf and  info:getProperty("stateType") == MarchStateType.StateOccupy) then
            info:setProperty("state",tonumber(data.state))
            info:setProperty("fixEndTime",tonumber(data.fixEndTime))
            info:setProperty("fixStartTime",tonumber(data.fixStartTime))
            local uuid = info:getProperty("uuid")
            QueueController:call("getInstance"):call("addMarchQueueInfo",uuid)
        end
    end
    CCSafeNotificationCenter:postNotification("msg.build.fixupdate", dict)
    -- CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(pointIndex))
    local worldmap = WorldMapView:call("instance")
    if worldmap then
        worldmap:call("onRefreshDragonBuild", atoi(pointIndex))
    end
end

function DragonBattleS13Controller:updateDBFBuilding(data)
    local pointIndex = data.id or data.pointId
    local one = self.m_DBFBuilding[pointIndex] or {}
    if data.ai then
        one.ai = data.ai
    end
    if data.buildingId then
        one.buildingId = data.buildingId
    end
    if data.id then
        one.id = data.id
    end
    if data.itemId then
        one.itemId = data.itemId
    end
    if data.occupyST then
        one.occupyST = data.occupyST
    end
    if data.fixStartTime then
        one.fixStartTime = data.fixStartTime
    end
    if data.fixEndTime then
        one.fixEndTime = data.fixEndTime
    end
    if data.fixValue then
        one.fixValue = data.fixValue
    end
    if data.maxFixValue then
        one.maxFixValue = data.maxFixValue
    end
    if data.stageLock then -- 0 解锁 1 锁定
        one.stageLock = data.stageLock == "1"
    end
    if data.state then
        one.state = data.state
    end
    self.m_DBFBuilding[pointIndex] = one
    local _buildingId = one.buildingId
    if not _buildingId then return end
    self.m_DBFBuildIdIndex[_buildingId] = pointIndex
    
    local buffCtrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")
    buffCtrl.getInstance():updateDBFBuildingBuff(data, _buildingId)
end

function DragonBattleS13Controller:getBuildingIndex(_buildingId)
    local pointIndex  = self.m_DBFBuildIdIndex[_buildingId]
    return pointIndex
end

function DragonBattleS13Controller:getDBFBuildDataByIndex(index)
    local data = self.m_DBFBuilding[tostring(index)] or {}
    return data
end

----------------------------- func start -----------------------------
function DragonBattleS13Controller:fireCommonEvent(dict, newKey)
    -- Dprint("DragonBattleS13Controller:fireCommonEvent", newKey)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl,"tbl fireCommonEvent")
    if newKey == "initWorldDB" then
        self:initWorldDB(tbl)
    end
    if newKey == "getDBBuildNameAndState" then
        local data = self:getDBFBuildDataByIndex(tbl.cityIndex)
        local state = data.state
        local name, stateStr = self.m_configModel:getDBBuildNameAndState(tbl.cityType, state)
        dict:setObject(CCString:create(name), "name")
        dict:setObject(CCString:create(stateStr), "stateStr")
    end
    if newKey == "getCurDBStage" then
        local cfg = self.m_configModel:getStageCfgByNum(self.m_currentStage)
        local stageName = cfg and getLang(cfg.name) or ""
        dict:setObject(CCString:create(stageName), "name")
    end
    if newKey == "checkBuildIsCrystalCenter" then
        local id = self.m_configModel:getDBBuildId(tbl.buildId)
        local have = self.m_dbCrystalCtrl:checkBuildIsCrystalCenter(id)
        dict:setObject(CCBool:create(have), "result")
    end
    if newKey == "getDBBuildStageLock" then
        local data = self:getDBFBuildDataByIndex(tbl.cityIndex)
        if data then
            dict:setObject(CCBool:create(data.stageLock), "stageLock")
        end
    end
    if newKey == "getDBBuildData" then
        local data = self:getDBFBuildDataByIndex(tbl.cityIndex)
        if not table.isNilOrEmpty(data) then
            dict:setObject(CCInteger:create(data.state), "state")
            dict:setObject(CCBool:create(data.stageLock), "stageLock")
            local _time = self:getBuildingUnlockTime(data.buildingId)
            dict:setObject(CCString:create(tostring(_time)), "unlockTime")
        end
    end
    if newKey == "getDBShowOccupyTime" then
        local data = self:getDBFBuildDataByIndex(tbl.cityIndex)
        if not table.isNilOrEmpty(data) then
            local show = data.state == "2"
            dict:setObject(CCBool:create(show), "result")
        end
    end
    if newKey == "checkLandMarkByIndex" then
        local have = self.m_dbCrystalCtrl:checkLandMarkByIndex(tbl, self.m_DBFBuilding)
        dict:setObject(CCBool:create(have), "result")
    end
    if newKey == "db_leaveCKFServer" then
        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then 
            gNotifierCenter:trigger("msg_addDBTip", {stageKey = "Phase_4"})
        end
    end
end

function DragonBattleS13Controller:onDBOccupy(dict)
    local tbl = dictToLuaTable(dict)
    self:updateDBFBuilding(tbl)
end

function DragonBattleS13Controller:onDBBuildOwnerChange(dict)
    local tbl = dictToLuaTable(dict)
    self:updateDBFBuilding(tbl)
end

function DragonBattleS13Controller:getCrystalValue()
    local num = self.m_dbCrystalCtrl:getCrystalValue()
    return num
end

function DragonBattleS13Controller:getCrystalPic()
    local pic = self.m_dbCrystalCtrl:getCrystalPic()
    return pic
end

local CampType = 
{
    Red = 0,
    Blue = 1,
}
-- 0红1蓝
function DragonBattleS13Controller:getCampTypeByAId(allianceId)
    local name = ""
    local campType = -1
    if string.isNilOrEmpty(allianceId) then
		return campType,name
	end
    if GlobalData:call("shared"):getProperty("obing") then
        local blueAID = GlobalData:call("shared"):getProperty("obAId1") 
        local redAID = GlobalData:call("shared"):getProperty("obAId2") 
        campType = allianceId == blueAID and 1 or 0
        name = allianceId == blueAID and _lang("140063") or _lang("140064")
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	    local allianceInfo = playerInfo:getProperty("allianceInfo")
        if GlobalData:call("shared"):getProperty("campType") == CampType.Blue then
            campType = allianceId == allianceInfo:getProperty("uid") and 1 or 0
            name = allianceId == allianceInfo:getProperty("uid") and _lang("140063") or _lang("140064")
        else
            campType = allianceId ~= allianceInfo:getProperty("uid") and 1 or 0
            name = allianceId ~= allianceInfo:getProperty("uid") and _lang("140063") or _lang("140064")
        end
    end
    return campType,name
end

function DragonBattleS13Controller:showUseBuffTip(data)
    local buffCtrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")

    local buffId = data.buffId
	local targetType = atoi(data.targetType) or 0
	local targetId = data.targetId or ""
    local targetStr = ""
	if targetType == buffCtrl.TargetType.Build then
        local buildName,posStr = self:getConfigModel():getDBBuildNameByBuildingId(targetId)
		targetStr = buildName..posStr
    elseif targetType == buffCtrl.TargetType.SelfCampOnePlayer or targetType == buffCtrl.TargetType.EnemyCampOnePlayer then
        targetStr = data.userName or ""
    elseif targetType == buffCtrl.TargetType.SelfCampAllPlayer or targetType == buffCtrl.TargetType.EnemyCampAllPlayer then
		local campType,campname = self:getCampTypeByAId(data.targetId)
        targetStr = campname
	end
	local allianceName = data.allianceName or ""
	local buffCfg = self:getConfigModel():getDragonBuffCfgById(data.buffId)
	local tip = getLang("53139856", allianceName, targetStr, getLang(buffCfg.name))
    return tip
end

function DragonBattleS13Controller:showFlySystemUpdateHint(tip)
    local worldTime = GlobalData:call("shared"):call("getWorldTime") 
    worldTime = worldTime * 1000
    worldTime = GlobalData:call("shared"):call("renewTime", worldTime)
    local time = worldTime + 1000 * 60
    CCCommonUtilsForLua:call("flySystemUpdateHint", time, true, tip, FlyHintType.FLY_HINT_NORMAL)
end

function DragonBattleS13Controller:checkBuildAddBuffUse(buildingId)
    if not CCCommonUtilsForLua:isFunOpenByKey("dragon_buff_button") then
        return false
    end
    local buffCtrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")
    local rankState = buffCtrl.getInstance():checkBuffUnlockOpRank()
    if not rankState then
        return false
    end
    local open = self:checkStageOpenOp(DragonBattleS13Controller.UnlockOpType.BuffUse)
    local unlockList = buffCtrl.getInstance():getUnlockBuffList()
    local temp = {}
    for key, value in pairs(unlockList) do
        local canUse = buffCtrl.getInstance():checkBuildCanUseBuffById(value.buffId, buildingId)
		if canUse then
		    table.insert(temp,value)
        end
	end
    local state = not table.isNilOrEmpty(temp)
    return state
end

return DragonBattleS13Controller
