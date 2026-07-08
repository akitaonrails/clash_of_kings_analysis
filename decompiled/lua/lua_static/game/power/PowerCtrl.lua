PowerCtrl = class("PowerCtrl")

local _instance = nil

function PowerCtrl.getInstance()
    if _instance == nil then
        _instance = PowerCtrl.new();
        _instance:init()
    end
    return _instance;
end

function PowerCtrl.purge()
	_instance = nil
end

function PowerCtrl:init()
    self.m_summary_map = {}
    self.m_formula_map = {}
end

function PowerCtrl:getSummary(key)
    if self.m_summary_map[key] then
        return self.m_summary_map[key]
    end
    local summary
    if PowerCtrl["createSummary_"..key] then
        summary = PowerCtrl["createSummary_"..key](key)
    else
        local AbstractSummary = Drequire("game.power.AbstractSummary")
        summary = AbstractSummary.new(key)
    end
    self.m_summary_map[key] = summary
    return summary
end

function PowerCtrl:getFormula(key, data)
    if self.m_formula_map[key] then
        return self.m_formula_map[key]
    end
    local formula
    if PowerCtrl["create"..key] then
        formula = PowerCtrl["createFormula_"..key](data)
    else
        local AbstractFormula = Drequire("game.power.AbstractFormula")
        formula = AbstractFormula.new(data)
    end
    self.m_formula_map[key] = formula
    return formula
end

---------飘战斗力动画----------
function PowerCtrl:showPowerAni(nodeParent, power, pos, cfgKey)
    if power == 0 then
        return
    end

    if nodeParent == nil then
        nodeParent = cc.Director:sharedDirector():getRunningScene()
    end

    if cfgKey ~= nil and cfgKey ~= "" then
        local isShow = self:getShowPowerAniCfg(cfgKey)
        if not isShow then
            return
        end
    end

    if nodeParent:getChildByTag(20251103) then
        nodeParent:removeChildByTag(20251103)
    end

	if power ~= 0 then
		local view = Drequire("game.power.PowerFly"):create(power)
        view:setTag(20251103)
        if pos ~= nil then
            view:setPosition(ccp(pos.x, pos.y))
        else
		    local winSize = cc.Director:sharedDirector():getIFWinSize()
		    view:setPosition(ccp(winSize.width/2, winSize.height/2))
        end
		nodeParent:addChild(view)
	end
end

function PowerCtrl:showPowerAniGreen(nodeParent, power, pos, cfgKey)
    if power == 0 then
        return
    end

    if nodeParent == nil then
        nodeParent = cc.Director:sharedDirector():getRunningScene()
    end

    if cfgKey ~= nil and cfgKey ~= "" then
        local isShow = self:getShowPowerAniCfg(cfgKey)
        if not isShow then
            return
        end
    end

    if nodeParent:getChildByTag(20251103) then
        nodeParent:removeChildByTag(20251103)
    end

	if power ~= 0 then
		local view = Drequire("game.power.PowerFlyGreen"):create(power)
        view:setTag(20251103)
        if pos ~= nil then
            view:setPosition(ccp(pos.x, pos.y))
        else
		    local winSize = cc.Director:sharedDirector():getIFWinSize()
		    view:setPosition(ccp(winSize.width/2, winSize.height/2))
        end
		nodeParent:addChild(view)
	end
end

--获取是否更新总战力的配置
function PowerCtrl:getUpdatePowerCfg(key)
    local isUpdate = false
    if self.funOnCfg == nil then
        self.funOnCfg = luaXmlController:getGroupByKey('luaxml_power_update')
    end

    if not table.isNilOrEmpty(self.funOnCfg) then
        local cfgOne = self.funOnCfg[key]
        if cfgOne ~= nil then
            local type = cfgOne["type"]
            -- if type == "1" then --1.前端控制  2.后端控制
                if cfgOne.total_power_update == "1" then
                    isUpdate = true
                end
            -- end
        end
    end
    return isUpdate
end

--获取是否显示战力动画的配置
function PowerCtrl:getShowPowerAniCfg(key)
    local isShow = true
    if self.funOnCfg == nil then
        self.funOnCfg = luaXmlController:getGroupByKey('luaxml_power_update')
    end

    if not table.isNilOrEmpty(self.funOnCfg) then
        local cfgOne = self.funOnCfg[key]
        if cfgOne ~= nil then
            local type = cfgOne["type"]
            -- if type == "1" then --1.前端控制  2.后端控制
                if cfgOne.power_update_tip ~= "1" then
                    isShow = false
                end
            -- end
        end
    end
    return isShow
end

--更新总战力，并刷新UI上的总战力显示
function PowerCtrl:updateTotalPower(newPower)
    newPower = math.max(newPower, 0)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("totalPower", newPower)

    --更新UI上的总战力
    UIComponent:call("setUserData")
end

--更新基础战力
function PowerCtrl:updateBasePower(newPower)
    newPower = math.max(newPower, 0)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("basicPower", newPower)
end

--更新士兵总战力
function PowerCtrl:updateAllArmsPower(newPower)
    newPower = math.max(newPower, 0)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("allArmsPower", newPower)
end

--通过战力变化，更新总战力，并刷新UI上的总战力显示
function PowerCtrl:updateTotalPowerByChangedPower(subPower)
    if subPower == 0 then
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local curPower = playerInfo:getProperty("totalPower") + subPower
    curPower = math.max(curPower, 0)
    playerInfo:setProperty("totalPower", curPower)

    --更新UI上的总战力
    UIComponent:call("setUserData")
end

--通过战力变化，更新基础战力
function PowerCtrl:updateBasePowerByChangedPower(subPower)
    if subPower == 0 then
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local curPower = playerInfo:getProperty("basicPower") + subPower
    curPower = math.max(curPower, 0)
    playerInfo:setProperty("basicPower", curPower)
end

--通过战力变化，更新士兵总战力
function PowerCtrl:updateAllArmsPowerByChangedPower(subPower)
    if subPower == 0 then
        return
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local curPower = playerInfo:getProperty("allArmsPower") + subPower
    curPower = math.max(curPower, 0)
    playerInfo:setProperty("allArmsPower", curPower)
end

function PowerCtrl:updateNewPower(params)
    if not params then return end

  	local newPower = params:objectForKey("new_power_data_push")
    if newPower then
        local newPowerTable = dictToLuaTable(newPower)
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if newPowerTable.Total_Power and newPowerTable.Total_Power ~= "" then
            playerInfo:setProperty("totalPower", tonumber(newPowerTable.Total_Power))
        end
        if newPowerTable.Basic_Power and newPowerTable.Basic_Power ~= "" then
            playerInfo:setProperty("basicPower", tonumber(newPowerTable.Basic_Power))
        end
        if newPowerTable.All_Arms and newPowerTable.All_Arms ~= "" then
            playerInfo:setProperty("allArmsPower", tonumber(newPowerTable.All_Arms))
        end
        -- UIComponent:call("setUserData")
    end
end

----------开关----------
function PowerCtrl:isOpenEquipGemPower()
    local isOpen = isFunOpenByKey("power_show_Gem")
    return isOpen
end

function PowerCtrl:isOpenEquipNewPower()
    local isOpen = isFunOpenByKey("power_show_Equip")
    return isOpen
end

function PowerCtrl:isOpenBadgePower()
    local isOpen = isFunOpenByKey("power_show_Badge")
    return isOpen
end

function PowerCtrl:isOpenDragonPower()
    local isOpen = isFunOpenByKey("power_show_Dragon")
    return isOpen
end

function PowerCtrl:isOpenAtkPower()
    local isOpen = isFunOpenByKey("power_show_Team_Atk")
    return isOpen
end

--魔宠战力开关
function PowerCtrl:isOpenNightPetPower()
    local isOpen = isFunOpenByKey("power_show_night_pet")
    return isOpen
end

--天空家园战力开关
function PowerCtrl:isOpenSkyCityPower()
    local isOpen = isFunOpenByKey("power_show_sky_city_science")
    return isOpen
end

--战力飘窗开关
function PowerCtrl:isOpenUpgradeFlyPower()
    local isOpen = isFunOpenByKey("power_show_science_etc")
    return isOpen
end

--新战力推送(处理造兵、科技等战力提升后总战力不变化的问题)
function PowerCtrl:isOpenPushNewPower()
    local isOpen = isFunOpenByKey("new_power_data_push")
    return isOpen
end

------------工厂方法，创建各模块的计算对象----------------------
--列王传
function PowerCtrl.createSummary_All_Biography(key)
    local AllBiographySummary = Drequire("game.power.AllBiographySummary")
    local summary = AllBiographySummary:new()
    return summary
end

--外来文明
function PowerCtrl.createSummary_All_ForeignCivi(key)
    local ForeignCiviTechSummary = Drequire("game.power.ForeignCiviTechSummary")
    local summary = ForeignCiviTechSummary:new()
    return summary
end

--科技研究
function PowerCtrl.createSummary_All_Science(key)
    local ForeignCiviTechSummary = Drequire("game.power.ScienceSummary")
    local summary = ForeignCiviTechSummary:new()
    return summary
end

--先祖之魂
function PowerCtrl.createSummary_All_ScienceRace(key)
    local ForeignCiviTechSummary = Drequire("game.power.ScienceRaceSummary")
    local summary = ForeignCiviTechSummary:new()
    return summary
end

--龙语秘典
function PowerCtrl.createSummary_WithDragon_DragonSpell(key)
    local DLSCodeSummary = Drequire("game.power.DLSCodeSummary")
    local summary = DLSCodeSummary:new()
    return summary
end

--新龙晶
function PowerCtrl.createSummary_WithLord_DragonCrystalNew(key)
    local DLSCodeSummary = Drequire("game.power.DragonCrystalSummaryNew")
    local summary = DLSCodeSummary:new()
    return summary
end

--旧龙晶
function PowerCtrl.createSummary_WithLord_DragonCrystal(key)
    local DLSCodeSummary = Drequire("game.power.DragonCrystalSummary")
    local summary = DLSCodeSummary:new()
    return summary
end

--龙技能
function PowerCtrl.createSummary_Single_DragonSkill(key)
    local DragonSkillSummary = Drequire("game.power.DragonSkillSummary")
    local summary = DragonSkillSummary:new()
    return summary
end

--装备基础战力（单纯装备的战力）
function PowerCtrl.createSummary_WithHero_EquipBase(key)
    local summaryClass = Drequire("game.power.EquipmentBaseSummary")
    local summary = summaryClass:new()
    return summary
end

--装备特殊属性战力
function PowerCtrl.createSummary_WithHero_EquipAttr(key)
    local summaryClass = Drequire("game.power.EquipmentAttrSummary")
    local summary = summaryClass:new()
    return summary
end

--装备宝石战力
function PowerCtrl.createSummary_WithEquip_Gem(key)
    local summaryClass = Drequire("game.power.EquipmentGemSummary")
    local summary = summaryClass:new()
    return summary
end

--装备套装战力
function PowerCtrl.createSummary_WithEquip_Suit(key)
    local summaryClass = Drequire("game.power.EquipmentSuitSummary")
    local summary = summaryClass:new()
    return summary
end

--装备随机属性战力
function PowerCtrl.createSummary_WithHero_EquipRandom(key)
    local summaryClass = Drequire("game.power.EquipmentRandomSummary")
    local summary = summaryClass:new()
    return summary
end

--单个护身符等级战力
function PowerCtrl.createSummary_WithHero_BadgeLv(key)
    local summaryClass = Drequire("game.power.HeroBadgeLvSummary")
    local summary = summaryClass:new()
    return summary
end

--单个护身符净化战力
function PowerCtrl.createSummary_WithHero_BadgeRandom(key)
    local summaryClass = Drequire("game.power.HeroBadgeRandomSummary")
    local summary = summaryClass:new()
    return summary
end

--战技书战力
function PowerCtrl.createSummary_WithHero_TacticsBook(key)
    local summaryClass = Drequire("game.power.TacticsBookSummary")
    local summary = summaryClass:new()
    return summary
end

--冒险岛地图战力
function PowerCtrl.createSummary_Single_maple_group(key)
    local summaryClass = Drequire("game.power.SingleMapleGroupSummary")
    local summary = summaryClass:new()
    return summary
end

--冒险岛宝藏战力
function PowerCtrl.createSummary_Single_maple_treasure(key)
    local summaryClass = Drequire("game.power.SingleMapleTreasureSummary")
    local summary = summaryClass:new()
    return summary
end

--建筑战力
function PowerCtrl.createSummary_All_Building(key)
    local summaryClass = Drequire("game.power.BuildingSummary")
    local summary = summaryClass:new()
    return summary
end

--神器战力
function PowerCtrl.createSummary_Single_ImperialCrown(key)
    local summaryClass = Drequire("game.power.SingleImperialCrownSummary")
    local summary = summaryClass:new()
    return summary
end

--英雄等级战力
function PowerCtrl.createSummary_Single_HeroLv(key)
    local summaryClass = Drequire("game.power.SingleHeroLevelSummary")
    local summary = summaryClass:new()
    return summary
end

--英雄技能战力
function PowerCtrl.createSummary_Single_HeroStar(key)
    local summaryClass = Drequire("game.power.SingleHeroStarSummary")
    local summary = summaryClass:new()
    return summary
end

--英雄身上装备套装战力（和装备一样，只不过多写了一套同样的配置）
function PowerCtrl.createSummary_WithHero_Suit(key)
    local summaryClass = Drequire("game.power.HeroSuitSummary")
    local summary = summaryClass:new()
    return summary
end

--英雄身上装备宝石战力（和装备一样，只不过多写了一套同样的配置）
function PowerCtrl.createSummary_WithHero_Gem(key)
    local summaryClass = Drequire("game.power.HeroGemSummary")
    local summary = summaryClass:new()
    return summary
end

--单兵种
function PowerCtrl.createSummary_Atk_Arms(key)
    local summaryClass = Drequire("game.power.AtkArmsSummary")
    local summary = summaryClass:new()
    return summary
end

--单兵种（因为要用配置只能多写一份）
function PowerCtrl.createSummary_All_Arms(key)
    local summaryClass = Drequire("game.power.AllArmsSummary")
    local summary = summaryClass:new()
    return summary
end

--单本战技书战力(通用)
function PowerCtrl.createSummary_SingleTacticsBook(key)
    local summaryClass = Drequire("game.power.SingleTacticsBookSummary")
    local summary = summaryClass:new()
    return summary
end

--单个魔宠等级战力
function PowerCtrl.createSummary_SingleNightLevelPet(key)
    local summaryClass = Drequire("game.power.SingleNightPetLevelSummary")
    local summary = summaryClass:new()
    return summary
end

--单个魔宠技能战力
function PowerCtrl.createSummary_SingleNightSkillPet(key)
    local summaryClass = Drequire("game.power.SingleNightPetSkillSummary")
    local summary = summaryClass:new()
    return summary
end

--单个天空家园科技战力
function PowerCtrl.createSummary_SingleSkyCityScience(key)
    local summaryClass = Drequire("game.power.SingleSkyCityScienceSummary")
    local summary = summaryClass:new()
    return summary
end

--单个阿卡姆房间战力
function PowerCtrl.createSummary_SingleArkham(key)
    local summaryClass = Drequire("game.power.SingleArkhamSummary")
    local summary = summaryClass:new()
    return summary
end

--贤者之塔之书技能球战力
function PowerCtrl.createSummary_SingleSaga(key)
    local summaryClass = Drequire("game.power.SingleSagaSummary")
    local summary = summaryClass:new()
    return summary
end

--新神器战力
function PowerCtrl.createSummary_MagicWeapon(key)
    local summaryClass = Drequire("game.power.MagicWeaponSummary")
    local summary = summaryClass:new()
    return summary
end

return PowerCtrl

