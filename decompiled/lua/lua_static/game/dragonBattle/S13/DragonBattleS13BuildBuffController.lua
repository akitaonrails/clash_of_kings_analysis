-- 巨龙建筑buff控制类
local DragonBattleS13BuildBuffController = class("DragonBattleS13BuildBuffController")
local _instance = _instance or nil
local DragonBattleS13Controller =  require("game.dragonBattle.S13.DragonBattleS13Controller")

-- buff作用对象类型
local TargetType = {
    Build                   = 1,--1 建筑
    SelfCampAllPlayer       = 2,--2 本方阵营所有玩家
    SelfCampOnePlayer       = 3,--3 本方阵营单一玩家
    EnemyCampAllPlayer      = 4,--4 敌方阵营所有玩家
    EnemyCampOnePlayer      = 5,--5 敌方阵营单一玩家
}
DragonBattleS13BuildBuffController.TargetType = TargetType

-- buff作用对象类型
local SkillType = {
    SupportInvalid                  = 1,--1 援助失效
    SpeedUpInvalid                  = 2,--2 加速失效
    SuperRally                      = 3,--3 超级集结
    TroopBack                       = 4,--4 部队返回
    MarchSpeedUp                    = 5,--5 行军加速
    RallySpeedUp                    = 6,--6 集结加速
    AttackCityStrength              = 7,--7 攻城强化
    CityDefenseStrength             = 8,--8 守城强化
    UnableToMoveCity                = 9,--9 无法迁城
    UnableToMarch                   = 10,--10 无法出征
    HealInjury                      = 11,--11 伤病治愈
    SuperAttackCity                 = 12,--12 超级攻城
    SuperCityDefense                = 13,--13 超级守城
}
DragonBattleS13BuildBuffController.SkillType = SkillType

function DragonBattleS13BuildBuffController.getInstance()
    if not _instance then
        _instance = DragonBattleS13BuildBuffController.new()
    end
    return _instance
end

function DragonBattleS13BuildBuffController:ctor()
    self.m_unlockBuffData = {}
    self.m_unlockBuffMap = {}
    self.m_DBFBuildingEffectBuffInfo = {} -- 建筑的buff信息
    self.m_DBEffectBuffAIdMap = {} -- 联盟作用的buffs
    self.m_effectBuffUserIdMap = {} -- 作用于玩家的buffs
    self.m_effectBuffAllianceIdMap = {} -- 作用于联盟的buffs
end

function DragonBattleS13BuildBuffController:createUIIcon()
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        local funOpen = CCCommonUtilsForLua:isFunOpenByKey("dragon_S8")
        local resOk = DynamicResourceController2:call("checkDynamicResource", "DragonBattleS13_face")
        if resOk and funOpen and FunOpenController:isShow("ui_dragons8") then
            self:tryCreateIcon()
            self:tryCreateIconUnlock()
        end
    end
end

function DragonBattleS13BuildBuffController:getIconConfigUnlock()
	return { iconName = "game.dragonBattle.S13.DragonBattleS13BuildBuffUnlockIcon", iconType = 5,order = 1}
end

function DragonBattleS13BuildBuffController:tryCreateIconUnlock()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfigUnlock(), eventType = "create"})
end

function DragonBattleS13BuildBuffController:getIconConfig()
	return { iconName = "game.dragonBattle.S13.DragonBattleS13BuildBuffUseIcon", iconType = 5, order = 2}
end

function DragonBattleS13BuildBuffController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function DragonBattleS13BuildBuffController:purge()
end

function DragonBattleS13BuildBuffController:getDragonBuffLevelAndIndexById(id)
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local dragonBuffIdLevelMap = configModel:getDragonBuffIdLevelMap()
    local data = dragonBuffIdLevelMap and dragonBuffIdLevelMap[id] or nil
    local levelNum = data and data.level or nil
    local index = data and data.index or nil
    local levelData = self.m_unlockBuffMap[levelNum] or {}
    local unlockNum = #levelData + 1
    return levelNum, unlockNum, index
end

-- 是否有buff解锁权限
function DragonBattleS13BuildBuffController:checkBuffUnlockOpRank()
    local rank = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k2")
    local allianceInfo = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo")
	local memberRank   = allianceInfo:getProperty("rank")
    local state = memberRank >= atoi(rank)
    return state,rank
end

-- 是否有buff使用权限
function DragonBattleS13BuildBuffController:checkBuffUseOpRank()
    local num = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k3")
    local allianceInfo = GlobalData:call("getPlayerInfo"):getProperty("allianceInfo")
	local memberRank   = allianceInfo:getProperty("rank")
    local state = memberRank >= atoi(rank)
    return state,rank
end

function DragonBattleS13BuildBuffController:reqUnlockBuff(id)
    local param = {{"buffId",CCString:create(id)}}
    utils.requestServer("dragonBattleS13.unlockBuff",param,nil,function ( tbl,dict )
        self:updDBFBuffData(tbl)
    end)
end

function DragonBattleS13BuildBuffController:reqUseBuff(targetId, id)
    local param = {{"targetId",CCString:create(targetId)}}
    if id then
        param = {{"targetId",CCString:create(targetId)},{"buffId",CCString:create(id)}}
    end
    utils.requestServer("dragonBattleS13.useBuff",param,nil,function ( tbl,dict )
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53139912"))
        CCSafeNotificationCenter:postNotification("msg_DBS13UseBuff", dict)
    end)
end

function DragonBattleS13BuildBuffController:getDealShowData(_list, maxPerRow)
    local temp = {}
    local currentGroup = {}
    for i, v in ipairs(_list) do
        table.insert(currentGroup, v)
        if #currentGroup == maxPerRow or i == #_list then
            table.insert(temp, {list = currentGroup})
            currentGroup = {}
        end
    end
    return temp
end

-- 已解锁buff
function DragonBattleS13BuildBuffController:initDBFBuffData(data)
    for key, value in pairs(data or {}) do
        self.m_unlockBuffData[value.buffId] = value
        local level = self:getDragonBuffLevelAndIndexById(value.buffId)
        if not self.m_unlockBuffMap[level] then
            self.m_unlockBuffMap[level] = {}
        end
        self.m_unlockBuffMap[level][value.buffId] = value
    end
end

function DragonBattleS13BuildBuffController:getUnlockBuffData()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")
    local unlockData = self.m_unlockBuffData--[selfAllianceId]
    return unlockData or {}
end

function DragonBattleS13BuildBuffController:getUnlockBuffList()
    self.m_unlockBuffList = {}
    local list = self:getUnlockBuffData()
    for key, value in pairs(list) do
        table.insert(self.m_unlockBuffList,value)
    end
    return self.m_unlockBuffList
end

-- 更新已解锁buff
function DragonBattleS13BuildBuffController:updDBFBuffData(data, fromStr)
    if fromStr == "unlock" then
        local level, num = self:getDragonBuffLevelAndIndexById(data.buffId)
        gNotifierCenter:trigger("msg_addDBTip", {stageKey = "Skill",allianceName=data.allianceName, level=level, num=num})
    end
    if require("game.dragonBattle.DragonBattleOBController").getInstance():isNewOBOpen() then
		return
	end
    local aid = data.allianceId
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
    if fromStr == "unlock" and aid ~= selfAllianceId then
        CCSafeNotificationCenter:postNotification("msg_DBS13UnlockBuff")
        return
    end

    local one = self.m_unlockBuffData[data.buffId] or {}
    if data.buffId then
        one.buffId = data.buffId
    end
    if data.cdEndTime then
        one.cdEndTime = data.cdEndTime
    end
    self.m_unlockBuffData[data.buffId] = one

    local level = self:getDragonBuffLevelAndIndexById(data.buffId)
    if not self.m_unlockBuffMap[level] then
        self.m_unlockBuffMap[level] = {}
    end
    self.m_unlockBuffMap[level][data.buffId] = data

    CCSafeNotificationCenter:postNotification("msg_DBS13UnlockBuff")
end

-- 检查buff是否已解锁
function DragonBattleS13BuildBuffController:checkIsUnlockBuffById(id)
    local one = self.m_unlockBuffData[id]
    local isUnLock = not table.isNilOrEmpty(one)
    return isUnLock
end

-- 检查Levelbuff可解锁
function DragonBattleS13BuildBuffController:checkCanUnlockLevelBuffById(id)
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local level = self:getDragonBuffLevelAndIndexById(id)
    local levelUnockCfg = configModel:getDragonBuffUnlockCfgByLevel(level)
    local num = levelUnockCfg and tonumber(levelUnockCfg.num) or 1
    local count = self:getUnlockBuffCountByLevel(level)
    local state = num > count
    return state
end

function DragonBattleS13BuildBuffController:getUnlockBuffCountByLevel(level)
    local levelData = self.m_unlockBuffMap[level] or {}
    local count = 0
    for key, value in pairs(levelData) do
        count = count + 1
    end
    return count
end

function DragonBattleS13BuildBuffController:getDBBuildBuffsNode(effectBuffInfo, maxRowCount)
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local node = cc.Node:create()
	local _list = {}
	for key, value in pairs(effectBuffInfo) do
		table.insert(_list, value)
	end
    local configHeight = 0
    local _maxRowCount = maxRowCount or 4
    local showData = self:getDealShowData(_list, _maxRowCount)
    local node = cc.Node:create()
    for rowIndex, rowValue in ipairs(showData) do
        local scaleNum = 1
        for index, value in ipairs(rowValue.list or {}) do
            local buffCfg = configModel:getDragonBuffCfgById(value.buffId)
            if buffCfg then
                local size = cc.size(40, 40)
                local itemNode = cc.Node:create()
                local iconSpr = getSafeSprite(buffCfg.icon..".png", "db_bufficon_1.png")
                CCCommonUtilsForLua:call("setSpriteMaxSize", iconSpr, 40, true)
                itemNode:addChild(iconSpr)
                local campType = DragonBattleS13Controller.getInstance():getCampTypeByAId(value.allianceId)
                if campType ~= -1 then
                    local campPic = campType == 1 and "db_buff_kuang_lan" or "db_buff_kuang_hong"
                    local campBg = CCLoadSprite:call('createSprite', campPic..".png")
                    itemNode:addChild(campBg)
                end
                itemNode:setContentSize(size)
            
                local startX = -size.width
                local posY = 0 + (rowIndex-1)*size.height*scaleNum-- -size.height*0.5
                local count = math.min(#rowValue.list, _maxRowCount)
                local posX = -(size.width*scaleNum*count*0.5) + (index-1)*size.width*scaleNum
                itemNode:setScale(scaleNum)
                itemNode:setPosition(ccp(posX,posY))
                node:addChild(itemNode)
            end
        end
    end
    return node
end

function DragonBattleS13BuildBuffController:getCurUnlockLevel()
    local unlockList = self:getUnlockBuffList()
    local curLevel = 0
	for key, value in pairs(unlockList) do
		local levelNum = self:getDragonBuffLevelAndIndexById(value.buffId)
		if levelNum and levelNum > curLevel then
			curLevel = levelNum
		end
	end
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
	local maxLv = configModel:getMaxLv()
	local nextUnlockLevel = math.min(curLevel+1,maxLv)
	nextUnlockLevel = math.min(nextUnlockLevel,maxLv)
	if table.isNilOrEmpty(unlockList) then
		nextUnlockLevel = 1
	end
    return nextUnlockLevel, curLevel
end

------------------------------ buff start ------------------------------
function DragonBattleS13BuildBuffController:initDBFPlayerBuff(tbl)
    -- dump(tbl,"initDBFPlayerBuff tbl")
    if tbl.effectBuffInfo then
        for key, value in pairs(tbl.effectBuffInfo or {}) do
            self:updatePlayerEffectBuffId(value)
        end
    end
end

function DragonBattleS13BuildBuffController:initDBFAllianceBuff(tbl)
    if tbl.effectBuffInfo then
        for key, value in pairs(tbl.effectBuffInfo or {}) do
            self:updatePlayerEffectBuffId(value)
        end
    end
end

function DragonBattleS13BuildBuffController:onDBEffectBuffUpdate(dict)
    local tbl = dictToLuaTable(dict)
    self:updateOneDBFEffectBuff(tbl)
end

function DragonBattleS13BuildBuffController:updateDBFBuildingBuff(data, _buildingId)
    for index, value in ipairs(data.effectBuffInfo or {}) do
        self:updateOneDBFEffectBuff(value,data.id,_buildingId)
    end
end

function DragonBattleS13BuildBuffController:updateOneDBFEffectBuff(tbl,pointIndex,_buildingId)
    if tbl.allianceId == nil then
        Dprint("serverdata error,allianceId is nil")
        return
    end
    if tbl.targetType ~= "1" then
        self:updatePlayerEffectBuffId(tbl)
        return
    end

    local buildingId = _buildingId or tbl.targetId
    if pointIndex == nil then
        if GlobalData:call("shared"):getProperty("obing") then
            local obCtrl = require("game.dragonBattle.DragonBattleOBController").getInstance()
            local buildId = obCtrl:getBuildId(buildingId)
            pointIndex = obCtrl:getBuildingIndex(buildingId)
        else
            pointIndex = DragonBattleS13Controller.getInstance():getBuildingIndex(buildingId)
        end
    end
    local effectBuffList = self.m_DBFBuildingEffectBuffInfo[pointIndex] or {}
    local _buffInfo = effectBuffList[tbl.buffId] or {}
    local buffInfo = self:getOneBuff(tbl, _buffInfo)
    effectBuffList[tbl.buffId] = buffInfo
    if pointIndex == nil then
        Dprint("serverdata error")
        return
    end
    self.m_DBFBuildingEffectBuffInfo[pointIndex] = effectBuffList

    self:updateOneEffectBuffAId(buffInfo)

    tbl.cityIndex = pointIndex
    local dict = luaTableToDict(tbl)
    CCSafeNotificationCenter:call("postNotification", "msg_EffectBuff_update", dict)
end

function DragonBattleS13BuildBuffController:updatePlayerEffectBuffId(tbl)
    local buffId = tbl.buffId
	local targetType = atoi(tbl.targetType) or 0
	local targetId = tbl.targetId or "" --被作用的id
    local allianceId = tbl.allianceId or "" --使用者
    local buffInfo = {}
    if targetType == TargetType.SelfCampOnePlayer or targetType == TargetType.EnemyCampOnePlayer then
        if not self.m_effectBuffUserIdMap[targetId] then--targetId 玩家id
            self.m_effectBuffUserIdMap[targetId] = {}
        end
        local playerBuffList = self.m_effectBuffUserIdMap[targetId]
        buffInfo = self:getOneBuff(tbl, playerBuffList[buffId])
        self.m_effectBuffUserIdMap[targetId][buffId] = buffInfo
    elseif targetType == TargetType.SelfCampAllPlayer or targetType == TargetType.EnemyCampAllPlayer then
		if not self.m_effectBuffAllianceIdMap[targetId] then --targetId 联盟id
            self.m_effectBuffAllianceIdMap[targetId] = {}
        end
        local allianceBuffList = self.m_effectBuffAllianceIdMap[targetId]
        buffInfo = self:getOneBuff(tbl, allianceBuffList[buffId])
        self.m_effectBuffAllianceIdMap[targetId][buffId] = buffInfo
	end

    self:updateOneEffectBuffAId(buffInfo)

    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local _cfg = configModel:getDragonBuffCfgById(buffId)
    local uid = PlayerInfoController:getUid()
    if _cfg and atoi(_cfg.skill_type) == SkillType.SuperRally and (targetId == uid) then--超级集结
        local num = atoi(tbl.effectMaxCount) - atoi(tbl.effectCount)
        WorldController:call("getInstance"):setProperty("superRallyDBAddCnt", num)
    end

    local dict = luaTableToDict(tbl)
    CCSafeNotificationCenter:postNotification("msg_EffectBuff_update", dict)
end

function DragonBattleS13BuildBuffController:updateOneEffectBuffAId(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    local buffData = clone(tbl)
    local allianceId = buffData.allianceId
    local buffId = buffData.buffId
    if string.isNilOrEmpty(allianceId) then
        Dprint("serverdata error,allianceId is nil")
        return
    end
    local targetType = atoi(buffData.targetType) or 0
    local targetId = buffData.targetId
    --对盟作用失效
    for _aid,_list in pairs(self.m_DBEffectBuffAIdMap) do 
        if _aid ~= allianceId then
            local _typeList = _list[targetId] or {}
            if _typeList[buffId] then
                _typeList[buffId].effectEndTime = 0
            end
        end
    end
    if not string.isNilOrEmpty(buffId) then
        if not self.m_DBEffectBuffAIdMap[allianceId] then
            self.m_DBEffectBuffAIdMap[allianceId] = {}
        end
        if not self.m_DBEffectBuffAIdMap[allianceId][targetId] then
            self.m_DBEffectBuffAIdMap[allianceId][targetId] = {}
        end
        if not self.m_DBEffectBuffAIdMap[allianceId][targetId][buffId] then
            self.m_DBEffectBuffAIdMap[allianceId][targetId][buffId] = {}
        end
        self.m_DBEffectBuffAIdMap[allianceId][targetId][buffId] = buffData
    end
end

function DragonBattleS13BuildBuffController:getOneBuff(tbl,_buffInfo)
    local buffInfo = _buffInfo or {}
    buffInfo.allianceId = tbl.allianceId
    buffInfo.buffId = tbl.buffId
    buffInfo.effectEndTime = tbl.effectEndTime
    buffInfo.effectStartTime = tbl.effectStartTime
    buffInfo.effectAllTime = tbl.effectAllTime
    buffInfo.effectType = tbl.effectType
    buffInfo.targetId = tbl.targetId
    buffInfo.targetType = tbl.targetType
    if tbl.effectCount then
        buffInfo.effectCount = tbl.effectCount
    end
    if tbl.effectMaxCount then
        buffInfo.effectMaxCount = tbl.effectMaxCount
    end
    buffInfo.userName = tbl.userName
    return buffInfo
end

-- _type1建筑2玩家3联盟
function DragonBattleS13BuildBuffController:getBuildingEffectBuffInfo(_type, _targetId, filter, allianceId)
    local data = {}
    if _type == 1 then
        data = self.m_DBFBuildingEffectBuffInfo[_targetId] or {}
    elseif _type == 2 then
        data = self.m_effectBuffUserIdMap[_targetId] or {}
    elseif _type == 3 then
        data = self.m_effectBuffAllianceIdMap[_targetId] or {}
    end
    local temp = {}
    for _, v in pairs(data) do
        if filter then
            local nowWorldTime = GlobalData:call("getWorldTime")
            local effectEndTime = GlobalDataCtr.changeTime(atoi(v.effectEndTime)/1000)
            local leftTime = effectEndTime - nowWorldTime
            if leftTime > 0 then
                if _type == 1 then
                    if not string.isNilOrEmpty(allianceId) and allianceId == v.allianceId then
                        table.insert(temp, v)
                    else
                        table.insert(temp, v)
                    end
                else
                    if v.targetId == _targetId then
                        table.insert(temp, v)
                    end
                end
            end
        else
            table.insert(temp, v)
        end
    end
    return temp
end

-- 获取某个联盟作用的信息
function DragonBattleS13BuildBuffController:getAllianceEffsByAid(aId, filter)
    local data = self.m_DBEffectBuffAIdMap[aId] or {}
    local temp = {}
    for _targetId,_list in pairs(data) do
        for k,v in pairs(_list) do
            if filter then
                local nowWorldTime = GlobalData:call("getWorldTime")
                local effectEndTime = GlobalDataCtr.changeTime(atoi(v.effectEndTime)/1000)
                local leftTime = effectEndTime - nowWorldTime
                if leftTime > 0 then
                    table.insert(temp, v)
                end
            else
                table.insert(temp, v)
            end
        end
    end
    return temp
end

-- 通过类型检测生效中的作用号
function DragonBattleS13BuildBuffController:checkEffectBuff(params)
    local state = false
    local extraParams = {}
    local skillType = params.skillType
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local buffCfg = configModel:getDragonBuffCfgBySkillType(skillType)
    local targetType = buffCfg and atoi(buffCfg.target) or 0
    local targetId = params.targetId
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local selfAllianceId = playerInfo:call("getAllianceId")
    local function getStateBySkillType(tempList)
        local _state = false
         for index, value in ipairs(tempList) do
            local _cfg = configModel:getDragonBuffCfgById(value.buffId)
            if _cfg and atoi(_cfg.skill_type) == skillType then
                _state = true
            end
        end
        return _state
    end
    if targetType == TargetType.Build then
        if skillType == SkillType.SupportInvalid then
            local buildEffectBuffList = self:getBuildingEffectBuffInfo(1, tostring(params.cityIndex), true, selfAllianceId)
            --or skillType == SkillType.TroopBack or skillType == SkillType.AttackCityStrength  or skillType == SkillType.CityDefenseStrength 
            -- or skillType == SkillType.SuperAttackCity or skillType == SkillType.SuperCityDefense
            state = getStateBySkillType(buildEffectBuffList)
        end
        if skillType == SkillType.SpeedUpInvalid then
            local buildEffectBuffListE = self:getBuildingEffectBuffInfo(1, tostring(params.endPointIndex), true, selfAllianceId)
            local stateE = getStateBySkillType(buildEffectBuffListE)
            local buildEffectBuffListS = self:getBuildingEffectBuffInfo(1, tostring(params.startPointIndex), true, selfAllianceId)
            local stateS = getStateBySkillType(buildEffectBuffListS)
            if stateE or stateS then
                state = true
            end
        end
    elseif targetType == TargetType.SelfCampOnePlayer or targetType == TargetType.EnemyCampOnePlayer then
        local effectBuffList = self:getBuildingEffectBuffInfo(2, params.uid, true)
        state = getStateBySkillType(effectBuffList)
        if skillType == SkillType.SuperRally then
        elseif skillType == SkillType.HealInjury then
        end
    elseif targetType == TargetType.SelfCampAllPlayer or targetType == TargetType.EnemyCampAllPlayer then
        local allianceEffectBuffInfo = self:getBuildingEffectBuffInfo(3, targetId, true)
        state = getStateBySkillType(allianceEffectBuffInfo)
        if skillType == SkillType.MarchSpeedUp or skillType == SkillType.RallySpeedUp then
            extraParams.time = atoi(buffCfg.skill_params)
        elseif skillType == SkillType.UnableToMoveCity then
        elseif skillType == SkillType.UnableToMarch then
        end
    end
    return state,extraParams
end

function DragonBattleS13BuildBuffController:checkBuildCanUseBuffById(buffId,_buildingId)
    if string.isNilOrEmpty(_buildingId) then
        return false
    end
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    local buffCfg = configModel:getDragonBuffCfgById(buffId)
    local targetType = buffCfg and atoi(buffCfg.target) or 0
    if targetType ~= TargetType.Build then return false end
    local str = buffCfg.building
    if string.isNilOrEmpty(str) then return false end
    str = str.."|"
    local targetStr = _buildingId.."|"
    local pos1, pos2 = string.find(str, targetStr)
    if pos1 then
        return true
    end
    return false
end

------------------------------ buff end ------------------------------
function DragonBattleS13BuildBuffController:fireCommonEvent(dict, newKey)
    local tbl = dictToLuaTable(dict)
    if newKey == "checkDBEffectBuff" then
        local have = self:checkEffectBuff(tbl)
        dict:setObject(CCBool:create(have), "result")
    end
end

return DragonBattleS13BuildBuffController