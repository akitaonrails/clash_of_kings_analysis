---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 命令类
---------------------------------------------------------------------------------------------
local CombatPowerVerificationCommand = class("CombatPowerVerificationCommand")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:ctor()
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.query = self.mgrIns:getQuery()
end
---------------------------------------------------------------------------------------------
-- reqPowerVerifyPageData -- 战力数据访问
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:reqPowerVerifyPageData()
    local requestParam = {	}
    utils.requestServer("powerVerify.open",requestParam,nil,function ( tbl )
        self:parsePageData(tbl)
        gNotifierCenter:trigger(Events.OnCPVPageDataBack)
    end)
end
---------------------------------------------------------------------------------------------
-- parsePageData -- 解析页面返回数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:parsePageData(data)
    self.mgrIns:getModel():setArmyScope(atoi(data.maxSoldiers))
    self.mgrIns:getModel():setPlayerPower(atoi(data.power))
end
---------------------------------------------------------------------------------------------
-- reqMarchForPowerVerify -- 战力验证出征
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:reqMarchForPowerVerify(params)
    local requestParam = {
        {"targetId",CCString:create(params.targetId)},
		{"petDragonUid",CCString:create(params.formatDragonUUid)},
        {"formationTrainPage",CCString:create(atoi(params.formatAormation))},
		{"generalId",CCString:create(params.formatHeroId)},
        {"tacticsBookId",CCString:create(params.battleBookUuid)},
		{"soldiers",params.soldiers},
	}
    utils.requestServer("powerVerify.fight",requestParam,nil,function ( tbl )
        self:parseBattleData(tbl)
        gNotifierCenter:trigger(Events.OnCPVMarchDataBack)
    end)
end
---------------------------------------------------------------------------------------------
-- parseBattleData -- 解析战斗返回数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:parseBattleData(data)
    self.mgrIns:getModel():setBattleResult(data.result == '1')
end
---------------------------------------------------------------------------------------------
-- reqSelectLevel -- 重新设置怪物难度
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:reqSelectLevel(level)
    self:setSelectLevel(level)
    gNotifierCenter:trigger(Events.OnCPVSelectMonster)
end
---------------------------------------------------------------------------------------------
-- setSelectLevel -- 设置怪物难度
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:setSelectLevel(level)
    self.mgrIns:getModel():setSelectLevel(level)
end
---------------------------------------------------------------------------------------------
-- setMonsterCurLevel -- 设置当前怪物难度
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:setMonsterCurLevel(level)
    self.mgrIns:getModel():setCurLevel(level)
    local key = self.query:getSaveMonsterDiffLevelLocalKey()
    CCUserDefault:sharedUserDefault():setIntegerForKey(key, level)
end
---------------------------------------------------------------------------------------------
-- reqSelectType -- 重新设置怪物类型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:reqSelectType(arm_type)
    self:setSelectType(arm_type)
    gNotifierCenter:trigger(Events.OnCPVSelectMonster)
end
---------------------------------------------------------------------------------------------
-- setSelectType -- 设置怪物类型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:setSelectType(arm_type)
    self.mgrIns:getModel():setSelectType(arm_type)
end
---------------------------------------------------------------------------------------------
-- setMonsterCurType -- 设置当前怪物类型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:setMonsterCurType(arm_type)
    self.mgrIns:getModel():setCurType(arm_type)
    local key = self.query:getSaveMonsterIndexTypeLocalKey()
    CCUserDefault:sharedUserDefault():setIntegerForKey(key, arm_type)
end
---------------------------------------------------------------------------------------------
-- saveLastFormation -- 设置本地缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:saveLastFormation(lastFormat)
    local json = require("CommonLib.dkjson")
    local lastFormatStr = json.encode(lastFormat)
    local key = self.query:getSaveLocalKey()
    CCUserDefault:sharedUserDefault():setStringForKey(key, lastFormatStr)
end

---------------------------------------------------------------------------------------------
-- setDefaultArmy -- 设置士兵默认数量
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:setDefaultArmy()
    local tmpArray = self.query:getArmyTmpArray()
    local maxForceNum = self.query:getArmyScope()
    for index, value in ipairs(tmpArray) do
        local soldierId = tostring(value)
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false);
    end
    if (#tmpArray > 0) then
        local soldierIdCnt = #tmpArray <= 8 and #tmpArray or 8
        local preSoldierNum = math.ceil(maxForceNum/soldierIdCnt)
        local _tmpLastNum = maxForceNum
        local tmpQuickNum = {}
        for index, value in ipairs(tmpArray) do
            local soldierId = value
            local tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[soldierId] or 0
            tmpCntNum = tmpCntNum > preSoldierNum and preSoldierNum or tmpCntNum
            tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum
            table.insert(tmpQuickNum, tmpCntNum)
            _tmpLastNum = _tmpLastNum - tmpCntNum
            if (index >= soldierIdCnt) then
                break
            end
        end
        if (_tmpLastNum >= 0) then
            for index, value in ipairs(tmpArray) do
                local soldierId = value
                local tmpCntNum = 0
                local sendNum = 0
                tmpCntNum = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")[soldierId] or 0
                if (index <= #tmpQuickNum) then
                    tmpCntNum = tmpCntNum - tmpQuickNum[index]
                    tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum
                    tmpQuickNum[index] = tmpQuickNum[index] + tmpCntNum
                    sendNum = tmpQuickNum[index]
                    _tmpLastNum = _tmpLastNum - tmpCntNum
                else
                    tmpCntNum = tmpCntNum > _tmpLastNum and _tmpLastNum or tmpCntNum;
                    sendNum = tmpCntNum;
                    _tmpLastNum = _tmpLastNum - tmpCntNum;
                end
                local armType = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", soldierId, "arm"))
                TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, sendNum, soldierId, false)
                if (_tmpLastNum <= 0 and index >= soldierIdCnt) then
                    break
                end
            end
        end
    end
end
---------------------------------------------------------------------------------------------
-- saveHeroInfo -- 设置英雄本地缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:saveHeroInfo(heroId)
    local lastFormat = self.query:getLastFormation()
    if table.isNilOrEmpty(lastFormat) then
        self:setDefaultArmy()
        local formatStr, sumFormat = self.query:getFormatStrAndSum()
        local lastFormat = {
            formatStr = formatStr,
            formatMode = 0,
            formatHeroId = heroId,
            formatDragonUUid = '',
            formatAormation = '',
            battleBookUuid = '',
            sumFormat = sumFormat,
        }
        self:saveLastFormation(lastFormat)
    else
        lastFormat.formatHeroId = heroId
        self:saveLastFormation(lastFormat)
    end
end
---------------------------------------------------------------------------------------------
-- saveGragonInfo -- 设置龙本地缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:saveGragonInfo(dragonIndex)
    local dragonUuid = ""
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByIndex", dragonIndex)
    if dragonInfo ~= nil then
        dragonUuid = dragonInfo:call("getUuid")
    end
    local lastFormat = self.query:getLastFormation()
    if table.isNilOrEmpty(lastFormat) then
        self:setDefaultArmy()
        local formatStr, sumFormat = self.query:getFormatStrAndSum()
        local lastFormat = {
            formatStr = formatStr,
            formatMode = 0,
            formatHeroId = '',
            formatDragonUUid = dragonUuid,
            formatAormation = '',
            battleBookUuid = '',
            sumFormat = sumFormat,
        }
        self:saveLastFormation(lastFormat)
    else
        lastFormat.formatDragonUUid = dragonUuid
        self:saveLastFormation(lastFormat)
    end
end
---------------------------------------------------------------------------------------------
-- saveAormationInfo -- 设置阵法缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:saveAormationInfo(aormationId)
    local lastFormat = self.query:getLastFormation()
    if table.isNilOrEmpty(lastFormat) then
        self:setDefaultArmy()
        local formatStr, sumFormat = self.query:getFormatStrAndSum()
        local lastFormat = {
            formatStr = formatStr,
            formatMode = 0,
            formatHeroId = '',
            formatDragonUUid = '',
            formatAormation = aormationId,
            battleBookUuid = '',
            sumFormat = sumFormat,
        }
        self:saveLastFormation(lastFormat)
    else
        lastFormat.battleBookUuid = ''
        lastFormat.formatAormation = aormationId
        self:saveLastFormation(lastFormat)
    end
end
---------------------------------------------------------------------------------------------
-- saveBattleBookUuid -- 设置战技书缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:saveBattleBookUuid(battleBookUuid)
    local lastFormat = self.query:getLastFormation()
    if table.isNilOrEmpty(lastFormat) then
        self:setDefaultArmy()
        local formatStr, sumFormat = self.query:getFormatStrAndSum()
        local lastFormat = {
            formatStr = formatStr,
            formatMode = 0,
            formatHeroId = '',
            formatDragonUUid = '',
            formatAormation = '',
            battleBookUuid = battleBookUuid,
            sumFormat = sumFormat,
        }
        self:saveLastFormation(lastFormat)
    else
        lastFormat.formatAormation = ''
        lastFormat.battleBookUuid = battleBookUuid
        self:saveLastFormation(lastFormat)
    end
end
---------------------------------------------------------------------------------------------
-- generateMarchData -- 生成出征数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:generateMarchData()
    local tmpArray = self.query:getArmyTmpArray()
    for index, value in ipairs(tmpArray) do
        local soldierId = tostring(value)
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false);
    end
    local lastFormat = self.query:getLastFormation()
    local formatStr = lastFormat.formatStr
    if not string.isNilOrEmpty(formatStr) then
        local armyData = string.splitNSep(formatStr, "|,")
        for _,v in ipairs(armyData) do
            TroopsController:call("getInstance"):call("updateTmpBattleData", v[1], atoi(v[2]), v[1], false)
        end
    end
    return lastFormat
end
---------------------------------------------------------------------------------------------
-- marchForPowerVerify -- 出征
---------------------------------------------------------------------------------------------
function CombatPowerVerificationCommand:marchForPowerVerify(targetId)
    local params = self:generateMarchData()
    local soldierDict = TroopsController:call("getInstance"):call("saveBattle")
    params.soldiers = soldierDict
    params.targetId = targetId
    self:reqMarchForPowerVerify(params)
end
return CombatPowerVerificationCommand