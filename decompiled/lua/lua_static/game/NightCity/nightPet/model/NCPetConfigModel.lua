-- @Author: yanwei
-- @Date: 2021-07-19 14:41:37
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 14:41:37
-- 配置相关
local NCPetConfigModel = class('NCPetConfigModel')

function NCPetConfigModel:ctor()
    -- init
    self.m_night_pet = nil
    self.m_night_pet_exp = nil
    self.m_night_pet_stage_exp = nil
    self.m_night_pet_res = nil
    self.m_night_pet_power = nil
    --skill
    self.m_night_pet_skill_group = nil
    self.m_night_pet_skill_base = nil
    self.m_night_pet_skill_base_groupLv = nil
    self.m_night_pet_skill_effect = nil
    self.m_night_pet_attribute_show = nil
    self.m_night_pet_attribute_show_effect = nil
    self.m_night_pet_attribute_show_title = nil
    --armyskill
    self.m_night_pet_armyskill_rule = nil
end

function NCPetConfigModel:initNightPetConfig()
    if self.m_night_pet then
        return self.m_night_pet
    end
    local night_pet_testshow = isFunOpenByKey('night_pet_testshow')
    self.m_night_pet = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet')
	for k,v in pairs(xmlData) do
        local open = v.visible == '1'
        if v.testshow=='1' then
            open = open and night_pet_testshow
        end
        if open then -- 宠物开发
            self.m_night_pet[v.id] = v
        end
    end
    return self.m_night_pet
end

function NCPetConfigModel:initNightPetExpConfig()
    if self.m_night_pet_exp then
        return self.m_night_pet_exp
    end
    self.m_night_pet_exp = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_exp')
	for k,v in pairs(xmlData) do
        self.m_night_pet_exp[v.level] = v
    end
    return self.m_night_pet_exp
end

function NCPetConfigModel:initNightPetStageExpConfig()
    if self.m_night_pet_stage_exp then
        return self.m_night_pet_stage_exp
    end
    self.m_night_pet_stage_exp = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_stage_exp')
	for k,v in pairs(xmlData) do
        self.m_night_pet_stage_exp[v.stage_level] = v
    end
    return self.m_night_pet_stage_exp
end

function NCPetConfigModel:initNightPetResConfig()
    if self.m_night_pet_res then
        return self.m_night_pet_res
    end
    self.m_night_pet_res = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_res')
	for k,v in pairs(xmlData) do
        self.m_night_pet_res[v.id] = v
    end
    return self.m_night_pet_res
end

function NCPetConfigModel:initNightPetPowerConfig()
    if self.m_night_pet_power then
        return self.m_night_pet_power
    end
    self.m_night_pet_power = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_power')
	for k,v in pairs(xmlData) do
        self.m_night_pet_power[v.level] = v
        -- 解析
        local des = string.split(v.des or '', '|')
        local showvalue = string.split(v.showvalue or '', '|')
        local data = {}
        v.data = data
        for i = 1, #des do
            if not string.isNilOrEmpty(des[i]) then
                data[i] = {des = des[i], showvalue = showvalue[i]}
            end
        end
    end
    -- deal change
    for k,v in pairs(self.m_night_pet_power) do
        local lastLevel = tostring(tonumber(v.level)-1)
        local lastCfg = self.m_night_pet_power[lastLevel]
        if lastCfg then
            local data = v.data
            local lastData = lastCfg.data
            for i, info in ipairs(data) do
                local lastInfo = lastData[i]
                if not lastInfo then
                    info.isNew = true -- 新增属性
                elseif info.showvalue~=lastInfo.showvalue then
                    info.isAdd = true -- 变化属性
                end
            end
        end
    end
    return self.m_night_pet_power
end

function NCPetConfigModel:initNightPetSkillGroupConfig()
    if self.m_night_pet_skill_group then
        return self.m_night_pet_skill_group
    end
    self.m_night_pet_skill_group = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_skill_group')
	for k,v in pairs(xmlData) do
        self.m_night_pet_skill_group[v.id] = v
    end
    return self.m_night_pet_skill_group
end

function NCPetConfigModel:initNightPetSkillBaseConfig()
    if self.m_night_pet_skill_base then
        return self.m_night_pet_skill_base
    end
    self.m_night_pet_skill_base = {}
    self.m_night_pet_skill_base_groupLv = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_skill_base')
	for k,v in pairs(xmlData) do
        self.m_night_pet_skill_base[v.id] = v
        local key = v.skill_group_id..'_'..v.level
        self.m_night_pet_skill_base_groupLv[key] = v
    end
    return self.m_night_pet_skill_base
end

function NCPetConfigModel:initNightPetSkillEffectConfig()
    if self.m_night_pet_skill_effect then
        return self.m_night_pet_skill_effect
    end
    self.m_night_pet_skill_effect = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_skill_effect')
	for k,v in pairs(xmlData) do
        self.m_night_pet_skill_effect[v.id] = v
    end
    return self.m_night_pet_skill_effect
end

function NCPetConfigModel:initNightPetAttributeConfig()
    -- 宠物技能属性
    if self.m_night_pet_attribute_show then
        return self.m_night_pet_attribute_show
    end
    self.m_night_pet_attribute_show = {}
    self.m_night_pet_attribute_show_effect = {}
    self.m_night_pet_attribute_show_title = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_attribute_show')
	for k,v in pairs(xmlData) do
        self.m_night_pet_attribute_show[v.id] = v
        
        local title = v.title
        local effect = v.effect
        if title == '1' then
            self.m_night_pet_attribute_show_title[v.area] = v
        elseif not string.isNilOrEmpty(effect) then
            effect = string.split(effect, '|')
            for i,eft in ipairs(effect) do
                local tbl = self.m_night_pet_attribute_show_effect[eft] or {}
                self.m_night_pet_attribute_show_effect[eft] = tbl
                table.insert(tbl, v.id)
            end
        end
    end
    return self.m_night_pet_attribute_show
end

function NCPetConfigModel:initNightPetArmySkillRuleConfig()
    -- 军团技能升级规则
    if self.m_night_pet_armyskill_rule then
        return self.m_night_pet_armyskill_rule
    end
    self.m_night_pet_armyskill_rule = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('night_pet_armyskill_rule')
	for k,v in pairs(xmlData) do
        local stage = v.stage_level
        local value = v.value
        local key = value..'_'..stage
        self.m_night_pet_armyskill_rule[key] = v
    end
    return self.m_night_pet_armyskill_rule
end

function NCPetConfigModel:getNightPetAttributeConfigById(id)
    -- 根据id取技能属性
    local eft = self:initNightPetAttributeConfig()
    return eft[id]
end

function NCPetConfigModel:getNightPetAttributeConfig()
    -- 宠物属性
    local eft = self:initNightPetAttributeConfig()
    return eft
end

function NCPetConfigModel:getNightPetAttributeConfigEffects()
    -- 键为effectId 值为attributeId数组
    self:initNightPetAttributeConfig()
    return self.m_night_pet_attribute_show_effect
end

function NCPetConfigModel:getNightPetAttributeConfigTitle()
    -- 属性标题配置
    self:initNightPetAttributeConfig()
    return self.m_night_pet_attribute_show_title
end

function NCPetConfigModel:getNightPetAttributeConfigByArea(area)
    -- 根据area取配置
    area = tostring(area)
    self:initNightPetAttributeConfig()
    return self.m_night_pet_attribute_show_title[area]
end

function NCPetConfigModel:getNightPetConfigById(id)
    -- 根据id取宠物表的配置
    local nightpet = self:initNightPetConfig()
    return nightpet[id]
end

function NCPetConfigModel:getNightPetExpConfigByLevel(level)
    -- 根据等级取升级配置
    level = tostring(level)
    local night_pet_exp = self:initNightPetExpConfig()
    return night_pet_exp[level]
end

function NCPetConfigModel:getNightPetStageExpConfigByStage(stage)
    -- 根据阶段取阶段的配置
    stage = tostring(stage)
    local night_pet_stage_exp = self:initNightPetStageExpConfig()
    return night_pet_stage_exp[stage]
end

function NCPetConfigModel:getNightPetResConfigById(id)
    -- 宠物模型资源
    local night_pet_res = self:initNightPetResConfig()
    return night_pet_res[id]
end

function NCPetConfigModel:getTotalExpByLevel(fromLv, toLv, rarity)
    -- 获取从from 到 end 的经验值总和 rarity是稀有度
    toLv = tonumber(toLv)-1
    local total = 0
    for i = fromLv, toLv do
        local lvConfig = self:getNightPetExpConfigByLevel(i)
        if lvConfig and lvConfig['exp'..rarity] then
            total = total+tonumber(lvConfig['exp'..rarity])
        end
    end
    return total
end

function NCPetConfigModel:getNightPetPowerByLevel(level)
    -- 根据等级取配置
    level = tostring(level)
    self:initNightPetPowerConfig()
    return self.m_night_pet_power[level]
end

function NCPetConfigModel:getDataConfigByKey(key)
    -- 宠物的data_config
    return CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "night_pet", key) or ""
end

function NCPetConfigModel:getUpPetItems()
    -- 宠物升级的道具
    return self:getDataConfigByKey('k1')
end

function NCPetConfigModel:getUpPetGiftId()
    -- 宠物升级道具礼包ID
    return self:getDataConfigByKey('k4')
end

function NCPetConfigModel:getNightPetSkillGroupById(id)
    -- 根据ID取宠物技能组表
    local night_pet_skill_group = self:initNightPetSkillGroupConfig()
    return night_pet_skill_group[id]
end

function NCPetConfigModel:getNightPetSkillBaseById(id)
    -- 根据ID取宠物技能升级表
    local night_pet_skill_base = self:initNightPetSkillBaseConfig()
    return night_pet_skill_base[id]
end

function NCPetConfigModel:getNightPetSkillBaseByGroupLv(group, lv)
    -- 根据ID取宠物技能升级表
    self:initNightPetSkillBaseConfig()
    local key = group..'_'..lv
    return self.m_night_pet_skill_base_groupLv[key]
end

function NCPetConfigModel:getNightPetSkillEffectById(id)
    -- 根据ID取宠物技能effect表
    local night_pet_skill_effect = self:initNightPetSkillEffectConfig()
    return night_pet_skill_effect[id]
end

function NCPetConfigModel:getArmySkillRuleConfigByStageValue(stage, value)
    -- 根据品阶稀有度取军团技能规则表
    local key = value..'_'..stage
    local config = self:initNightPetArmySkillRuleConfig()
    return config[key]
end

return NCPetConfigModel