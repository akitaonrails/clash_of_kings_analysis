-- @Author: yanwei
-- @Date: 2022-01-05 11:27:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-05 11:27:18
-- 装备改造 配置
local EquipRetrofitConfig = class('EquipRetrofitConfig')

function EquipRetrofitConfig:ctor()
    -- 特殊改造套装列表
    self.retrofit_show_cfg = nil
    self.retrofit_show_list = nil
    -- 槽位升级
    self.equip_attribute_level_cfg = nil
    self.equip_attribute_level_tab = nil
    -- 槽位属性
    self.equip_attribute_effect_cfg = nil
    -- 改造套装
    self.retrofit_suit_cfg = nil
    self.retrofit_suit_cfg_itemId = nil
    self.retrofit_suit_cfg_tab = nil
end

function EquipRetrofitConfig:getSuitDataById(suitId)
    -- 根据套装id取套装配置
    suitId = tostring(suitId)
    return EquipmentController:getSuitDataById(suitId)
end

function EquipRetrofitConfig:getEquipDataById(equipId)
    -- 根据装备id取装备配置
    equipId = tostring(equipId)
    return EquipmentController:getEquipDataById(equipId)
end

function EquipRetrofitConfig:initRetrofitShowCfg()
    if self.retrofit_show_cfg then
        return self.retrofit_show_cfg
    end
    self.retrofit_show_cfg = {}
    self.retrofit_show_list = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('retrofit_show')
    for k,v in pairs(xmlData) do
        self.retrofit_show_cfg[v.id] = v
        table.insert(self.retrofit_show_list, v)
    end
    return self.retrofit_show_cfg
end

function EquipRetrofitConfig:initAttributeLevelCfg()
    if self.equip_attribute_level_cfg then
        return self.equip_attribute_level_cfg
    end
    self.equip_attribute_level_cfg = {}
    self.equip_attribute_level_tab = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('equip_attribute_level')
    for k,v in pairs(xmlData) do
        self.equip_attribute_level_cfg[v.id] = v
        local key = v.attribute_id..'_'..v.attribute_level
        self.equip_attribute_level_tab[key] = v
    end
    return self.equip_attribute_level_cfg
end

function EquipRetrofitConfig:initAttributeEffectCfg()
    if self.equip_attribute_effect_cfg then
        return self.equip_attribute_effect_cfg
    end
    self.equip_attribute_effect_cfg = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('equip_attribute_effect')
    for k,v in pairs(xmlData) do
        self.equip_attribute_effect_cfg[v.id] = v
    end
    return self.equip_attribute_effect_cfg
end

function EquipRetrofitConfig:initRetrofitSuitCfg()
    if self.retrofit_suit_cfg then
        return self.retrofit_suit_cfg
    end
    self.retrofit_suit_cfg = {}
    self.retrofit_suit_cfg_itemId = {}
    self.retrofit_suit_cfg_tab = {}
    self.retrofit_suit_cfg_tab.all = {}
    self.retrofit_suit_cfg_tab.equips = {}
    local all = self.retrofit_suit_cfg_tab.all
    local equips = self.retrofit_suit_cfg_tab.equips
    local xmlData = CCCommonUtilsForLua:getGroupByKey('retrofit_suit')
    for k,v in pairs(xmlData) do
        self.retrofit_suit_cfg[v.id] = v
        self.retrofit_suit_cfg_itemId[v.item_id] = v
        local equip_id = v.equip_id
        if string.isNilOrEmpty(equip_id) then
            table.insert(all, v)
        else
            equip_id = string.split(equip_id, ';')
            for i,eId in ipairs(equip_id) do
                equips[eId] = equips[eId] or {}
                table.insert(equips[eId], v)
            end
        end
    end
    return self.retrofit_suit_cfg
end

function EquipRetrofitConfig:getRetrofitShowList()
    -- 特殊改造套装列表
    self:initRetrofitShowCfg()
    return self.retrofit_show_list
end

function EquipRetrofitConfig:getRetrofitShowById(id)
    -- 根据id取retrofit_show
    local config = self:initRetrofitShowCfg()
    return config[id]
end

function EquipRetrofitConfig:getAttributeLevelByIdAndLevel(attribute_id, attribute_level)
    -- 根据id、level取槽位配置
    local key = attribute_id..'_'..attribute_level
    self:initAttributeLevelCfg()
    return self.equip_attribute_level_tab[key]
end

--
function EquipRetrofitConfig:getEffectValueByFun(attributeCfg)

    local onFun = CCCommonUtilsForLua:isFunOpenByKey("equip_attribute_new")

    if onFun and attributeCfg.equip_attribute_new and attributeCfg.equip_attribute_new~= "" then 
        return attributeCfg.equip_attribute_new
    end 

    return attributeCfg.effect_value
end 

function EquipRetrofitConfig:getEffectValue(attribute_id, attribute_level, effectId)
    -- 根据属性id，属性等级，作用号表Id获取当前值
    local attributeCfg = self:getAttributeLevelByIdAndLevel(attribute_id, attribute_level)
    if not attributeCfg then
        return nil
    end
    local value = 0

    
    local effect_value = string.split(self:getEffectValueByFun(attributeCfg), '|')
    for i2,v2 in ipairs(effect_value) do
        v2 = string.split(v2, ';')
        if v2[1] == effectId then
            value = v2[2] -- 属性值
        end
    end
    return value
end

function EquipRetrofitConfig:getAttributeEffectById(id)
    -- 根据id取槽位属性表配置
    local cfg = self:initAttributeEffectCfg()
    return cfg[id]
end

function EquipRetrofitConfig:getRetrofitSuitByItemId(itemId)
    -- 根据道具id取套装宝石配置
    local cfg = self:initRetrofitSuitCfg()
    return self.retrofit_suit_cfg_itemId[itemId]
end

function EquipRetrofitConfig:getRetrofitSuitById(id)
    -- 根据id取套装宝石配置
    local cfg = self:initRetrofitSuitCfg()
    return cfg[id]
end

function EquipRetrofitConfig:getRetrofitSuitByEquipId(equipId)
    -- 根据装备id获取相关宝石
    equipId = tostring(equipId)
    self:initRetrofitSuitCfg()
    local all = self.retrofit_suit_cfg_tab.all
    local equips = self.retrofit_suit_cfg_tab.equips
    local cfgs = equips[equipId] or {}
    local ret = {}
    for i,v in ipairs(all) do
        table.insert(ret, v)
    end
    for i,v in ipairs(cfgs) do
        table.insert(ret, v)
    end
    -- sort
    table.sort(ret, function (a,b)
        return a.item_id<b.item_id
    end)
    return ret
end

return EquipRetrofitConfig