local AtkPowerController = class('AtkPowerController')
local instance = nil

function AtkPowerController:getInstance()
    if not instance then
        instance = AtkPowerController.new()
        instance:init()
    end
    return instance
end

function AtkPowerController:purge()
    instance = nil
end

function AtkPowerController:ctor()
    
end

function AtkPowerController:init()
    self.heroPowerControl = require('game.hero.HeroPowerController'):getInstance()
end

--出征总战力（不含士兵数）
function AtkPowerController:getAtkTotalPower_NoArms(heroId, bookInfo, dragonInfo)
    local totalPower = 0
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if not heroInfo or not heroInfo.obtain then
        return totalPower
    end

    if self.atkSummaryData == nil then
        self.atkSummaryData = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Team_Atk_WithArms", "formulaIds")
    end

    if self.atkSummaryData == "" then
        return 0
    end
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local summary_data_ids = string.split(self.atkSummaryData, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_Hero" then --出征英雄战力
            power1 = self.heroPowerControl:getHeroTotalPower(heroId) 
        elseif value == "Single_Dragon" then --出征龙战力
            power2 = DragonController:getSingleDragonPower(dragonInfo)
        elseif value == "Single_TacticsBook" then --出征战技书
            power3 = BattleBookCtl.getInstance():getBookPower(bookInfo)
        end
    end

    totalPower = power1 + power2 + power3
    return totalPower
end

--出征总战力
function AtkPowerController:getAtkTotalPower(heroId, bookInfo, dragonInfo)
    local power1 = self:getAtkTotalPower_NoArms(heroId, bookInfo, dragonInfo)
    local power2 = self:getAtkArmsPower()
    local totalPower = power1 + power2
    return totalPower
end

function AtkPowerController:getAtkTotalPowerByPower(heroPower, dragonPower, BattleBookPower, armsPower)
    local totalPower = 0
    if self.atkSummaryData == nil then
        self.atkSummaryData = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Team_Atk_WithArms", "formulaIds")
    end

    if self.atkSummaryData == "" then
        return totalPower
    end
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local power4 = 0
    local summary_data_ids = string.split(self.atkSummaryData, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_Hero" then --出征英雄战力
            power1 = heroPower
        elseif value == "Single_Dragon" then --出征龙战力
            power2 = dragonPower
        elseif value == "Single_TacticsBook" then --出征战技书
            power3 = BattleBookPower
        elseif value == "Atk_Arms" then --出征士兵
            power4 = armsPower
        end
    end
    
    totalPower = power1 + power2 + power3 + power4
    return totalPower
end

function AtkPowerController:getAtkTotalNoArmsPowerByPower(heroPower, dragonPower, BattleBookPower)
    local totalPower = 0
    if self.atkNoArmsSummaryData == nil then
        self.atkNoArmsSummaryData = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Team_Atk_NoArms", "formulaIds")
    end

    if self.atkNoArmsSummaryData == "" then
        return totalPower
    end
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local summary_data_ids = string.split(self.atkNoArmsSummaryData, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_Hero" then --出征英雄战力
            power1 = heroPower
        elseif value == "Single_Dragon" then --出征龙战力
            power2 = dragonPower
        elseif value == "Single_TacticsBook" then --出征战技书
            power3 = BattleBookPower
        end
    end

    totalPower = power1 + power2 + power3
    return totalPower
end

--获取士兵总战斗力（非伤病之外的士兵，空闲、出征、驻守等）
function AtkPowerController:getAllArmsPower()
    local power1 = self:getAllFreeArmsPower()
    local power2 = self:getAllMarchArmsPower()
    local totalPower = power1 + power2
    return totalPower
end

--空闲兵种总战力
function AtkPowerController:getAllFreeArmsPower()
    local power = 0
    local armylist = GlobalData:call("shared"):getProperty("armyList")
    for k,v in ipairs4ScatteredT(armylist) do      
        local type = v:getProperty("armType")
        local isArmy = v:getProperty("isArmy")
        if isArmy then
            local value = v:getProperty("free")
            if value > 0 then
                power = power + self:getSingleArmsPower1(k, value)
            end
        end
    end
    return power
end

--驻守等非空闲兵种总战力
function AtkPowerController:getAllMarchArmsPower()
    local power = 0
    local armylist = GlobalData:call("shared"):getProperty("armyList")
    for k,v in ipairs4ScatteredT(armylist) do  
        local type = v:getProperty("armType")
        local isArmy = v:getProperty("isArmy")
        if isArmy then
            local num = v:getProperty("march")    
            if num > 0 then
                power = power + self:getSingleArmsPower1(k, num)
            end
        end
    end
    return power
end

--训练状态兵种总战力
function AtkPowerController:getAllTrainArmsPower()
    local power = 0
    local armylist = GlobalData:call("shared"):getProperty("armyList")
    for k,v in ipairs4ScatteredT(armylist) do  
        local type = v:getProperty("armType")
        local isArmy = v:getProperty("isArmy")
        if isArmy then
            local num = v:getProperty("train")    
            if num > 0 then
                power = power + self:getSingleArmsPower(k, num)
            end
        end
    end
    return power
end

--出征总兵种战力
function AtkPowerController:getAtkArmsPower()
    local power = 0
    local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
    if battleInfos then
        for key, value in pairs(battleInfos) do
            if (value > 0) then
                power = power + self:getSingleArmsPower(key, value)
            end
        end
    end
    return power
end

--单个兵种战力
function AtkPowerController:getSingleArmsPower(id, num)
    local value = "0"
    if self.armCfg == nil then
        self.armCfg = luaXmlController:getGroupByKey('luaxml_power_common_arms')
    end

    local key = "arms;"..id
    if not table.isNilOrEmpty(self.armCfg) then
        local cfgOne = self.armCfg[key]
        if cfgOne ~= nil then
            value = cfgOne.value
        end
    end

    local summary = PowerCtrl:getInstance():getSummary("Atk_Arms")
    local power = summary:summaryPower(id, num, value)
    return power
end

--单个兵种战力(因为非要使用配置做壳不得不多写一份)
function AtkPowerController:getSingleArmsPower1(id, num)
    local value = "0"
    if self.armCfg == nil then
        self.armCfg = luaXmlController:getGroupByKey('luaxml_power_common_arms')
    end

    local key = "arms;"..id
    if not table.isNilOrEmpty(self.armCfg) then
        local cfgOne = self.armCfg[key]
        if cfgOne ~= nil then
            value = cfgOne.value
        end
    end

    local summary = PowerCtrl:getInstance():getSummary("All_Arms")
    local power = summary:summaryPower(id, num, value)
    return power
end

return AtkPowerController
