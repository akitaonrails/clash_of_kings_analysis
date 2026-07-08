-- @Author: yanwei
-- @Date: 2021-07-19 14:28:28
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 14:28:28
-- 宠物的控制类
local FUN_BUILD_WALL_ID = 419000001
local NCPetController = class('NCPetController')
local UnlockController = require("unlock_system.UnlockController")
local _instanceObj = nil
function NCPetController:getInstance()
    if not _instanceObj then
        _instanceObj = NCPetController.new()
        guiCommonGlobal.controllerAutoPurge(_instanceObj)
        _instanceObj:init()
    end
    return _instanceObj
end

function NCPetController:purge()
    _instanceObj = nil
end

function NCPetController:ctor()
    
end

function NCPetController:init()
    local NCPetModel = require('game.NightCity.nightPet.model.NCPetModel')
    local NCPetConfigModel = require('game.NightCity.nightPet.model.NCPetConfigModel')
    local NCPetCmd = require('game.NightCity.nightPet.model.NCPetCmd')

    self.m_petModel = NCPetModel:create()
    self.m_petConfigModel = NCPetConfigModel:create()
    self.m_petCmd = NCPetCmd:create()
    self.m_noticeCenter = NightCityController:getInstance():getNoticeCenter()

    self.m_delayShowPowerLevel = false
end

function NCPetController:getPetModel()
    -- pet list
    return self.m_petModel
end

function NCPetController:getConfigModel()
    -- pet config
    return self.m_petConfigModel
end

function NCPetController:getCmdManager()
    -- pet cmd
    return self.m_petCmd
end

function NCPetController:getNoticeCenter()
    -- notice center
    return self.m_noticeCenter
end

function NCPetController:loadRes()
    -- 加载资源
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
end

function NCPetController:loadPetSkillRes()
    -- 加载技能图标资源
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "science2")
    CCLoadSprite:call("loadDynamicResourceByName", "science3")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTech_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechNight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechAtlantis_face")
    CCLoadSprite:doResourceByCommonIndex(5,true)
    CCLoadSprite:doResourceByCommonIndex(105,true)
    CCLoadSprite:doResourceByCommonIndex(209,true)
end

function NCPetController:isOpen()
    -- 开关
    local open = isFunOpenByKey('night_pet')
    return open
end

function NCPetController:isOpenNCPower()
    -- 宠物之力开关
    local open = isFunOpenByKey('night_pet_power')
    return open
end

function NCPetController:isOpenByLevel(showTip)
    -- 等级开放
    local need = self.m_petConfigModel:getDataConfigByKey('k3')
    need = tonumber(need) or 0
    local now = NCFunBuildController:getInstance():getBuildLevel(FUN_NC_BUILD_MAIN_ID)
    if now<need and showTip then
        --52237391=永夜堡达到{0}级解锁
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52237391", need))
    end
    return now>=need, need, now
end

function NCPetController:isDebug()
    return isFunOpenByKey('night_pet_debug')
end

function NCPetController:isOpenArmySkill()
    -- 军团技能
    local open = isFunOpenByKey('night_pet_armyskill')
    return open
end

function NCPetController:getEffectValueByNum(num)
    -- 作用号
    return self.m_petModel:getEffectValue(num)
end

function NCPetController:checkUsePetSkill(baseId, groupId)
    -- 检查主动技能
    local petObj = self.m_petModel:getPetObjById(baseId)
    if not petObj then
        return
    end
    local petSkillObj = self.m_petModel:getPetSkillObjById(petObj, groupId)
    if not petSkillObj then
        return
    end
    local cfgInfo = self.m_petModel:getPetSkillConfig(petSkillObj)
    local groupConfig = cfgInfo.groupConfig
    if groupConfig.skill_type ~= '2' then
        return
    end

    local skill_check = {
        [30] = function(eft)
            -- 增加XX体力上限，并立即获得XX体力    para_1 , status.id;50     格式：status.id:增加的体力值
            local para_1 = eft.para_1
            para_1 = string.split(para_1, ';')
            if #para_1>=2 then
                local value = tonumber(para_1[2])
                local maxStan = GlobalData:call("shared"):getProperty("MaxStamina")
                if (WorldController:call("getInstance"):getProperty("currentStamine") + value) > maxStan then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("168034"))
                    return
                end
            end
            return true
        end,
        [23] = function (eft)
            -- 获得玩家坐标 
            local view = Drequire("game.NightCity.nightPet.common.NCPetPlayerSearchView"):create(baseId, groupId)
            PopupViewController:addPopupView(view)
            return
        end

    }
    local checkOne = function (eft)
        local tpe = tonumber(eft.type)
        if skill_check[tpe] and not skill_check[tpe](eft) then
            return false
        end
        return true
    end
    local skillEffs = cfgInfo.effects
    for i,eft in ipairs(skillEffs) do
        if not checkOne(eft) then
            return
        end
    end
    return true
end

function NCPetController:addOutPut(resType, sec)
    -- 添加资源产量 资源类型: 0,所有类型资源；1,木材；2，秘银;3,铁矿;4,农田
    local stoneSed = 0
    local ironSed = 0
    local foodSed = 0
    local woodSed = 0

    local tempStone = 0
    local tempIron = 0
    local tempFood = 0
    local tempWood = 0

    local sumSliver = 0
    local sumStone = 0
    local sumIron = 0
    local sumFood = 0
    local sumWood = 0
    local imperialInfo = GlobalData:call("shared"):getProperty("imperialInfo")
    for k, info in pairs (imperialInfo) do
        local state = info:getProperty('state')
        if state == FUN_BUILD_UPING or state == FUN_BUILD_NORMAL then
            local buildType = info:getProperty('type')
            local uuid = info:getProperty('uuid')
            if buildType == FUN_BUILD_SILVER then
                sumSliver = sumSliver + tonumber(info:getProperty('para1'))
            elseif buildType == FUN_BUILD_STONE then
                tempStone = tonumber(info:getProperty('para1'))
                sumStone = sumStone + tempStone
                stoneSed = stoneSed+tempStone*(math.max((100+CCCommonUtilsForLua:call("getEffectValueByNum", 51,true,uuid))*1.0/100, 0))*1.0/3600
            elseif buildType == FUN_BUILD_IRON then
                tempIron = tonumber(info:getProperty('para1'))
                sumIron = sumIron + tempIron
                ironSed = ironSed + tempIron*(math.max((100+CCCommonUtilsForLua:call("getEffectValueByNum", 52,true,uuid))*1.0/100, 0))*1.0/3600
            elseif buildType == FUN_BUILD_FOOD then
                tempFood = tonumber(info:getProperty('para1'))
                sumFood = sumFood + tempFood
                foodSed = foodSed+ tempFood*(math.max((100+CCCommonUtilsForLua:call("getEffectValueByNum", 53,true,uuid))*1.0/100, 0))*1.0/3600
            elseif buildType == FUN_BUILD_WOOD then
                tempWood = tonumber(info:getProperty('para1'))
                sumWood = sumWood + tempWood
                woodSed = woodSed+tempWood*(math.max((100+CCCommonUtilsForLua:call("getEffectValueByNum", 50,true,uuid))*1.0/100, 0))*1.0/3600
            end
        end
    end

    local addStone = stoneSed*sec
    local addWood = woodSed*sec
    local addFood = foodSed*sec
    local addIron = ironSed*sec
    
    local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    if resType == 0 or resType == 1 then
        resourceInfo:setProperty('lWood', resourceInfo:getProperty('lWood')+addWood)
    elseif resType == 0 or resType == 3 then
        resourceInfo:setProperty('lIron', resourceInfo:getProperty('lIron')+addIron)
    elseif resType == 0 or resType == 2 then
        resourceInfo:setProperty('lStone', resourceInfo:getProperty('lStone')+addStone)
    elseif resType == 0 or resType == 4 then
        resourceInfo:setProperty('lFood', resourceInfo:getProperty('lFood')+addFood)
    end
    --GlobalData::shared()->resourceInfo.lMoney += addSliver;
    postNotification(MSG_CITY_RESOURCES_UPDATE)
end

function NCPetController:dealUsePetSkill(baseId, groupId, skillEffts)
    -- 使用后处理主动技能
    skillEffts = skillEffts or {}
    local petObj = self.m_petModel:getPetObjById(baseId)
    if not petObj then
        return
    end
    local petSkillObj = self.m_petModel:getPetSkillObjById(petObj, groupId)
    if not petSkillObj then
        return
    end
    local cfgInfo = self.m_petModel:getPetSkillConfig(petSkillObj)

    local skill_deal = {
        [42] = function(eft)
            -- 使用后立即获得资源产量
            -- para_1, 格式：资源类型;产量(单位:分钟)    资源类型: 0,所有类型资源；1,木材；2，秘银;3,铁矿;4,农田     0;21 就是立即获得21分钟的所有类型资源
            local para_1 = eft.para_1
            para_1 = string.split(para_1, ';')
            if #para_1>=2 then
                local tpe = tonumber(para_1[1])
                local time = tonumber(para_1[2])*60
                self:addOutPut(tpe, time)
            end
        end,
        [43] = function (eft, eftObj)
            -- 增加城防值
            -- local defValue = tonumber(eft.para_1) or 0
            -- local buildInfo = FunBuildController:call("getFunbuildForLua", FUN_BUILD_WALL_ID)
            -- local buildValue = buildInfo:getProperty('para2')
            -- local scienceValue = CCCommonUtilsForLua:call("getEffectValueByNum",125)
            -- local cityDefMax = buildValue + scienceValue
            -- defValue = defValue + GlobalData:call("shared"):getProperty("cityDefenseVal")
            -- defValue = math.min(defValue, cityDefMax)
            -- GlobalData:call("shared"):setProperty("cityDefenseVal", defValue)
            -- 服务端下发吧
            if eftObj.cityDefValue then
                GlobalData:call("shared"):setProperty("cityDefenseVal", tonumber(eftObj.cityDefValue))
            end
            if eftObj.lastCityDefTime then
                GlobalData:call("shared"):setProperty("cityLastUpdateDefenseStamp", tonumber(eftObj.lastCityDefTime))
                GlobalData:call("shared"):setProperty("cityStartFireStamp", WorldController:call("getInstance"):call("getTime"))
            end
        end
    }
    local dealOne = function (eft, eftObj)
        local tpe = tonumber(eft.type)
        if skill_deal[tpe]then
            skill_deal[tpe](eft, eftObj)
        end
    end
    for i,eftObj in ipairs(skillEffts) do
        local eft = self.m_petConfigModel:getNightPetSkillEffectById(eftObj.effectId)
        dealOne(eft, eftObj)
    end
end

function NCPetController:formatLeftTime(time)
    -- 格式化剩余时间 1d5h30min5s
    time = tonumber(time) or 0
    local d = math.floor(time/(24*3600))
    time = time - d*24*3600
    local h = math.floor(time/3600)
    time = time - h*3600
    local min = math.floor(time/60)
    time = time - min*60
    local s = math.floor(time)

    local values = {d,h,min,s}
    local keys = {'%dd', '%dh', '%dmin', '%ds'}

    local _values = {}
    local _keys = {}
    for i,v in ipairs(values) do
        if v>0 then
            table.insert(_values, values[i])
            table.insert(_keys, keys[i])
        end
    end
    if #_values == 0 then
        table.insert(_values, 0)
        table.insert(_keys, keys[#keys])
    end
    return string.format(table.concat(_keys, ''), unpack(_values))
end

function NCPetController:handlePushedMsg(msg, tbl)
    -- 处理推送消息
    if msg == 'push.nightPet.power' then
        if not self:isOpenNCPower() then
            return
        end
        self.m_petModel:dealPetPower(tbl.power)
        self:getNoticeCenter():trigger(NightCityEvents.NightPetOnPower, tbl)
        -- check level change
        if not self.m_delayShowPowerLevel then
            self:showPowerLevel()
        end
    elseif msg == 'push.night.pet.unbind.general' then
        --英雄被抓
        self.m_petModel:dealPetUnbindGeneral(tbl)
        self:getNoticeCenter():trigger(NightCityEvents.NightPetOnUnbindHero)
    end
end

function NCPetController:showPowerLevel()
    -- 宠物之力升级
    local canPop = self.m_petModel:haveChangePetPowerLevel()
    if canPop then
        local view = Drequire('game.NightCity.nightPet.view.NCPetPowerUp'):create()
        PopupViewController:addPopupView(view)
    end
    self.m_petModel:showPetPowerLevelEnd()
end

function NCPetController:setDelayShowPowerLevel(state)
    self.m_delayShowPowerLevel = state
end

function NCPetController:checkFirstPowerUp()
    if not self:isOpenNCPower() then
        return
    end
    local power = self.m_petModel:getPetPower()
    if power.isFirst=='1' and tonumber(power.level)>0 then
        power.isFirst = '0'
        local view = Drequire('game.NightCity.nightPet.view.NCPetPowerUp'):create(0)
        PopupViewController:addPopupView(view)
        self.m_petModel:showPetPowerLevelEnd()
    end
end

function NCPetController:canOperateHero(heroId)
    -- 是否可操作英雄 空闲、驻守、官职情况可操作
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if heroInfo then
        local includes = {
            [HeroState.Free] = true, 
            [HeroState.Garrison] = true,
            [HeroState.Office] = true,
        }
        if includes[heroInfo.state] then
            return true
        end
    end
    -- 671837=该英雄出征中，无法执行此操作。
    -- 671838=该英雄被俘虏中，无法执行此操作。
    -- 671839=该英雄已死亡，无法执行此操作。
    -- 671771=该护身符在使用中，无法分解或卸下
    local dialog = '164373' --164373=不满足条件，无法进行此操作
    local excludes = {
        [HeroState.March] = '671837', -- 出征
        [HeroState.Captured] = '671838', -- 被俘虏
        [HeroState.Dead] = '671839', -- 死亡
    }
    dialog = excludes[heroInfo.state] or dialog
    CCCommonUtilsForLua:call("flyHint","","",getLang(dialog))
end

-- 单个魔宠技能战力
function NCPetController:getSingleNightPetSkillPower(nightPetInfo)
    local power = 0
    if nightPetInfo == nil then
        return power
    end

	local summary = PowerCtrl:getInstance():getSummary("SingleNightSkillPet")
    for k, v in ipairs(nightPetInfo.skill or {}) do
        power = power + summary:summaryPower(v.groupId, v.level)
    end
    
	return power
end

-- 单个魔宠等级战力
function NCPetController:getSingleNightPetLevelPower(nightPetInfo)
    local power = 0
    if nightPetInfo == nil then
        return power
    end

	local summary = PowerCtrl:getInstance():getSummary("SingleNightLevelPet")
    local type = nightPetInfo.baseConfig and nightPetInfo.baseConfig.value or "0"
	power = summary:summaryPower(type, nightPetInfo.level)
	return power
end

--单个魔宠总战力(技能+等级)
function NCPetController:getSingleNightPetPower(nightPetInfo)
    local power = 0
    if nightPetInfo == nil then
        return power
    end

    if not self.summarynightPetInfo_nightPet_data then
        self.summary_nightPet_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Single_NightPet", "formulaIds")
    end

    local summary_data_ids = string.split(self.summary_nightPet_data, ";") 
    if summary_data_ids == "" then
        return power
    end
    
    local power1 = 0
    local power2 = 0
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_NightPetLv" then
            power1 = NCPetController:getSingleNightPetLevelPower(nightPetInfo)
        elseif value == "Single_NightPetSkill" then
            power2 = NCPetController:getSingleNightPetSkillPower(nightPetInfo)
        end
    end
    power = power1 + power2;
    return power;
end

--获取全部魔宠战力
function NCPetController:getAllNightPetPower()
    local power = 0

    local dataList, dataAll = self.m_petModel:getPetList(0)
    if dataList == nil then
        return power
    end

    if not self.summary_allNightPet_data then
        self.summary_allNightPet_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "All_NightPet", "formulaIds")
    end

    local summary_data_ids = string.split(self.summary_allNightPet_data, ";") 
    if summary_data_ids == "" then
        return power
    end
    
    local HaveMerge = 2
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_NightPet" then
            for k,v in ipairs(dataList) do
                for k1,v1 in ipairs(v.data or {}) do
                    if v1.state == HaveMerge then
                        power = power + NCPetController:getSingleNightPetPower(v1)
                    end
                end
            end
        end
    end
    
    return power;
end

-- 魔宠解锁函数
function NCPetController:shouldShowPet(baseId)
    if not UnlockController.isUnlockConditionEnabled() then
        return true
    end
    local spec = UnlockController.fetchUnlockScatter(baseId, "night_pet")
    if spec == "" then
        return true
    end
    local passed = UnlockController.getInstance():checkWithDetail({
        scatter_spec_detail = spec,
    })
    return passed == true
end

-- 魔宠之石解锁函数
function NCPetController:shouldShowStone(baseId, xmlName)
    xmlName = xmlName or "night_pet_recipe"
    return self:getStoneUnlockInfo(baseId, xmlName).passed
end

-- 获取魔宠之石的解锁结果：
-- 1. 根据 night_pet_recipe.unlock_condition 判断当前是否显示该石头
-- 2. 带上 feature_key 走首次解锁缓存，供契约界面在第一次解锁时播放特效
function NCPetController:getStoneUnlockInfo(baseId,xmlName)
    local ret = {
        passed = true,
        spec = "",
        isFirstUnlock = false,
        full = nil,
        failed = nil,
        featureKey = nil,
    }
    if not UnlockController.isUnlockConditionEnabled() then
        return ret
    end
    local spec = UnlockController.fetchUnlockScatter(baseId, xmlName)
    ret.spec = spec
    if spec == "" then
        return ret
    end
    local featureKey = xmlName.."." .. tostring(baseId)
    ret.featureKey = featureKey
    local passed, failed, full, isFirstUnlock = UnlockController.getInstance():checkWithDetail({
        feature_key = featureKey,
        scatter_spec_detail = spec,
    })
    ret.passed = passed == true
    ret.failed = failed
    ret.full = full
    ret.isFirstUnlock = isFirstUnlock == true
    return ret
end

return NCPetController
