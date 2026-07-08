---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 查找类
---------------------------------------------------------------------------------------------
local CombatPowerVerificationQuery = class("CombatPowerVerificationQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:ctor()
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.config = self.mgrIns:getMonsterConfig()
end
---------------------------------------------------------------------------------------------
-- checkOpen -- 检测是否开启
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:checkOpen()
    return isFunOpenByKey('power_verify')
    -- return true
end
---------------------------------------------------------------------------------------------
-- getSelectLevel -- 设置怪物难度
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSelectLevel()
    -- local curSelectLevel = self.mgrIns:getModel():getSelectLevel()
    -- if curSelectLevel <= 0 then
    --     local key = self:getSaveMonsterDiffLevelLocalKey()
    --     curSelectLevel = CCUserDefault:sharedUserDefault():getIntegerForKey(key, 0)
    -- end
    -- return curSelectLevel
    return self.mgrIns:getModel():getSelectLevel()
end
---------------------------------------------------------------------------------------------
-- getSelectType -- 设置怪物类型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSelectType()
    -- local curSelectType = self.mgrIns:getModel():getSelectType()
    -- if curSelectType <= 0 then
    --     local key = self:getSaveMonsterIndexTypeLocalKey()
    --     curSelectType = CCUserDefault:sharedUserDefault():getIntegerForKey(key, 0)
    -- end
    -- return curSelectType
    return self.mgrIns:getModel():getSelectType()
end
---------------------------------------------------------------------------------------------
-- getMonsterCurLevel -- 获取怪物当前难度
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getMonsterCurLevel()
    local curLevel = self.mgrIns:getModel():getCurLevel()
    if curLevel <= 0 then
        local key = self:getSaveMonsterDiffLevelLocalKey()
        curLevel = CCUserDefault:sharedUserDefault():getIntegerForKey(key, 0)
    end
    return curLevel
end
---------------------------------------------------------------------------------------------
-- getMonsterCurType -- 获取怪物当前类型
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getMonsterCurType()
    local curType = self.mgrIns:getModel():getCurType()
    if curType <= 0 then
        local key = self:getSaveMonsterIndexTypeLocalKey()
        curType = CCUserDefault:sharedUserDefault():getIntegerForKey(key, 0)
    end
    return curType
end
---------------------------------------------------------------------------------------------
-- getArmyScope -- 获取出征上限
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getArmyScope()
    -- return 1000
    return self.mgrIns:getModel():getArmyScope()
end
---------------------------------------------------------------------------------------------
-- getArmyTmpArray -- 获取士兵数组
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getArmyTmpArray()
    TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})
    local armyScope = self:getArmyScope()
    local tmpArray = {}
    local b_14_anyway = isFunOpenByKey("14army_attack_anyway")
    local b_angel_army = b_14_anyway == false and isFunOpenByKey("angel_army")
    local armyId_14 = {}
    if b_angel_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmy(1)
        if not string.isNilOrEmpty(self.angelArmyId_format) then
            armyId_14[self.angelArmyId_format] = true
            if self.angelArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.angelArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end
    local b_night_army = b_14_anyway == false and isFunOpenByKey("night_army")
    if b_night_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmyByGroup(1, SpecialArmyGroup.NIGHT_ARMY)
        if not string.isNilOrEmpty(self.nightArmyId_format) then
            armyId_14[self.nightArmyId_format] = true
            if self.nightArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.nightArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end
    local armyList = GlobalData:call("shared"):getProperty("armyList") 
    for key, value in pairs(armyList) do
        local free = value:getProperty("free")
        local armyLevel = value:getProperty("armyLevel")
        if free > 0 and value:getProperty("isArmy") then
            local isAdd14Army = true
            if b_angel_army or b_night_army then
                if value:getProperty("armyLevel") == 13 then
                    if not armyId_14[key] then
                        isAdd14Army = false
                    end
                end
            end
            if isAdd14Army then
                local tmpFreeSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpFreeSoldiers")
                local tmpConfSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")
                tmpFreeSoldiers[key] = armyScope
                tmpConfSoldiers[key] = armyScope
                TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", tmpFreeSoldiers)
                TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", tmpConfSoldiers)
                local addFlag = false
                for tmp_index, tmp_value in ipairs(tmpArray) do
                    local armyId = tmp_value
                    local armyLevel = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId, "level"))
                    if armyLevel - 1 < value:getProperty("armyLevel") then
                        table.insert(tmpArray, tmp_index, key)
                        addFlag = true
                        break
                    end
                end
                if not addFlag then
                    table.insert(tmpArray, key)
                end
            end
        end
    end
    return tmpArray
end
---------------------------------------------------------------------------------------------
-- getFormatStrAndSum -- 获取士兵格式化数据与总数
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getFormatStrAndSum()
    local soldierDict = dictToLuaTable(TroopsController:call("getInstance"):call("saveBattle"))
    local formatStr = ""
    local sumFormat = 0
    for key, value in pairs(soldierDict) do
        local id = CC_ITOA(key)
        local num = CC_ITOA(value)
        if formatStr == "" then
            formatStr = string.join(",", id, num)
        else
            formatStr = string.format("%s|%s,%s", formatStr, id, num)
        end
        sumFormat = sumFormat + atoi(key)
    end
    return formatStr, sumFormat
end
---------------------------------------------------------------------------------------------
-- getSaveLocalKey -- 获取本地配置缓存key
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSaveLocalKey()
    return "lastCombatPowerFormation" .. GlobalDataCtr.getUuid()
end
---------------------------------------------------------------------------------------------
-- getSaveMonsterDiffLevelLocalKey -- 获取怪物难度本地配置缓存key
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSaveMonsterDiffLevelLocalKey()
    return "CombatPowerVerificationDiffLevel" .. GlobalDataCtr.getUuid()
end
---------------------------------------------------------------------------------------------
-- getSaveMonsterIndexTypeLocalKey -- 获取怪物类型本地配置缓存key
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSaveMonsterIndexTypeLocalKey()
    return "CombatPowerVerificationIndexType" .. GlobalDataCtr.getUuid()
end
---------------------------------------------------------------------------------------------
-- getMonsterWithPower -- 根据战力获取怪物
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getMonsterWithPower(power)
    local mapData = self.config:getAllData()
    if table.isNilOrEmpty(mapData) then
        return
    end
    local diff_level = 0
    local index_type = 0
    for k,v in pairs(mapData) do
        diff_level = k
        for index, value in pairs(v) do
            index_type = index
            if power < atoi(value.power) then
                break
            end
        end
    end
    return self:getMonsterWithDiffIndex(diff_level, index_type), diff_level, index_type
end
---------------------------------------------------------------------------------------------
-- getMonsterWithDiffIndex -- 根据难度和类型获取怪物
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getMonsterWithDiffIndex(diff, index)
    local mapData = self.config:getAllData()
    if table.isNilOrEmpty(mapData) then
        return
    end
    diff = atoi(diff)
    index = atoi(index)
    return mapData[diff] and mapData[diff][index] or {}
end
---------------------------------------------------------------------------------------------
-- getCurSelectMonster -- 获取当前怪物
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getCurSelectMonster()
    local diff_level = self:getMonsterCurLevel()
    local index_type = self:getMonsterCurType()
    if diff_level > 0 and index_type > 0 then
        return self:getMonsterWithDiffIndex(diff_level, index_type)
    else
        local player_Power = self:getPlayerPower()
        return self:getMonsterWithPower(player_Power)
    end
end
---------------------------------------------------------------------------------------------
-- getSelectMonster -- 获取已选怪物
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSelectMonster()
    local diff_level = self:getSelectLevel()
    local index_type = self:getSelectType()
    if diff_level > 0 and index_type > 0 then
        return self:getMonsterWithDiffIndex(diff_level, index_type)
    end
end
---------------------------------------------------------------------------------------------
-- getPlayerPower -- 获取玩家战力
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getPlayerPower()
    return self.mgrIns:getModel():getPlayerPower()
end
---------------------------------------------------------------------------------------------
-- getMonsterModelData -- 获取怪物配置数据
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getMonsterModelData(config_id)
    local monsterData = self.config:getAllModelData()
    return monsterData and monsterData[tostring(config_id)] or ""
end
---------------------------------------------------------------------------------------------
-- isDebug -- debug设置怪物位置缩放模式
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:isDebug()
    return isFunOpenByKey('power_verify_debug')
    -- return true
end
---------------------------------------------------------------------------------------------
-- getPetAnimation -- 获取动画
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getPetAnimation(config)
    local rootNode = cc.Node:create()
    local aniNode = nil
    if config then
        local type = config.type
        local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
        if type == '1' then
            aniNode = NCPetBaseInfo:createAnimationMonster(config)
        elseif type == '2' then
            aniNode = NCPetBaseInfo:createAnimationSkin(config)
        end
    end
    if aniNode then
        rootNode:addChild(aniNode)
    end
    -- pos and scale
    local zoom = tonumber(config.zoom) or 1
    rootNode:setScale(zoom)
    local effect_offset = config.effect_offset or ''
    effect_offset = string.split(effect_offset, ';')
    if #effect_offset>=2 then
        rootNode:setPosition(ccp(tonumber(effect_offset[1]), tonumber(effect_offset[2])))
    end
    return rootNode
end
---------------------------------------------------------------------------------------------
-- getLastFormation -- 获取本地缓存
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getLastFormation()
    local key = self:getSaveLocalKey()
    local lastFormatStr = CCUserDefault:sharedUserDefault():getStringForKey(key, "")
    if not string.isNilOrEmpty(lastFormatStr) then
        local lastFormatJson = utils.jsonDecode(lastFormatStr)
        return lastFormatJson
    end
end
---------------------------------------------------------------------------------------------
-- getLastBattleResult -- 获取上次战斗结果
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getLastBattleResult()
    return self.mgrIns:getModel():getBattleResult()
end
---------------------------------------------------------------------------------------------
-- getLastestMail -- 获取上次战斗报告
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getLastestMail()
    local mailUuid = MailController:call("getLatestMailByChannelListType", 34)
    if not string.isNilOrEmpty(mailUuid) then
        local mailInfo = MailController:call("getMailInfoByMailUid", mailUuid)
        return mailInfo
    end
end
---------------------------------------------------------------------------------------------
-- getSelectLevelDes -- 获取选择难度描述
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSelectLevelDes(level)
    local LevelTxtTbl = { '52660302', '52660303', '52660304', '52660305', '52660306' }
    return getLang(LevelTxtTbl[level])
end
---------------------------------------------------------------------------------------------
-- getSelectTypeDes -- 获取选择类型描述
---------------------------------------------------------------------------------------------
function CombatPowerVerificationQuery:getSelectTypeDes(type)
    local TypeTxtTbl = { '52660308', '52660309', '52660310', '52660311' }
    return getLang(TypeTxtTbl[type])
end
return CombatPowerVerificationQuery