-- @Author: yanwei
-- @Date: 2022-12-20 16:23:39
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-20 16:23:39
-- 锻造的配置
local EquipForgeConfig = class('EquipForgeConfig')

function EquipForgeConfig:ctor()
    self.m_equipment_newforge_cfg = nil
    self.m_equipment_collection_cfg = nil
    self.m_suit_group_cfg = nil
    self.m_suit_group_cfg_atlas = nil
    self.m_equip_suit_cfg = nil
    self.m_equip_suit_cfg_atlas = nil 
end

-- 锻造配置
function EquipForgeConfig:getEquipmentNewForgeCfg()
    if not self.m_equipment_newforge_cfg then
        local xmlData = luaXmlController:getGroupByKey("luaxml_equipment_newforge_2023")
        self.m_equipment_newforge_cfg = xmlData
    end
    return self.m_equipment_newforge_cfg
end

-- 通过锻造id获取配置
function EquipForgeConfig:getEquipmentNewForgeCfgById(forgeId)
    local cfg = self:getEquipmentNewForgeCfg()
    return cfg[forgeId] or {}
end

-- 图鉴配置
function EquipForgeConfig:getEquipmentCollectionCfg()
    if not self.m_equipment_collection_cfg then
        local xmlData = luaXmlController:getGroupByKey("luaxml_equipment_collection_2023")
        self.m_equipment_collection_cfg = xmlData
    end
    return self.m_equipment_collection_cfg
end


-- 套装组配置
function EquipForgeConfig:getSuitGroupCfgAtlas()
    if not self.m_suit_group_cfg_atlas then
        self.m_suit_group_cfg_atlas = {}
        local suitData = EquipmentController:getSuitXmlDataByType(-2)
        for i,v in ipairs(suitData) do
            local suit_group = v.suit_group
            local arr = self.m_suit_group_cfg_atlas[suit_group] or {}
            self.m_suit_group_cfg_atlas[suit_group] = arr
            table.insert(arr, v)
        end
    end
    return self.m_suit_group_cfg_atlas
end
-- 套装组配置
function EquipForgeConfig:getSuitGroupCfg()
    if not self.m_suit_group_cfg then
        self.m_suit_group_cfg = {}
        local suitData = EquipmentController:getSuitXmlDataByType()
        for i,v in ipairs(suitData) do
            local suit_group = v.suit_group
            local arr = self.m_suit_group_cfg[suit_group] or {}
            self.m_suit_group_cfg[suit_group] = arr
            table.insert(arr, v)
        end
    end
    return self.m_suit_group_cfg
end
-- 根据套装组id取套装
function EquipForgeConfig:getSuitGroupCfgByGroup(suit_group)
    suit_group = tostring(suit_group)
    local cfg = self:getSuitGroupCfg()
    return cfg[suit_group] or {}
end

-- 根据套装组id取套装 图鉴专用，后续如果废除no_forge 可删除这个方法
function EquipForgeConfig:getSuitGroupCfgByGroupAtlas(suit_group)
    suit_group = tostring(suit_group)
    local cfg = self:getSuitGroupCfgAtlas()
    return cfg[suit_group] or {}
end


--根据套装id对应装备
function EquipForgeConfig:getEquipSuitCfgAtlas()
    if not self.m_equip_suit_cfg_atlas then
        self.m_equip_suit_cfg_atlas = {}
        local equipData = EquipmentController:getEquipXmlDataByType(-2)
        for i,v in ipairs(equipData) do
            local suit_id = v.suit_id
            if not string.isNilOrEmpty(suit_id) then
                local arr = self.m_equip_suit_cfg_atlas[suit_id] or {}
                self.m_equip_suit_cfg_atlas[suit_id] = arr
                table.insert(arr, v)
            end
        end
    end
    return self.m_equip_suit_cfg_atlas
end

--根据套装id对应装备
function EquipForgeConfig:getEquipSuitCfg()
    if not self.m_equip_suit_cfg then
        self.m_equip_suit_cfg = {}
        local equipData = EquipmentController:getEquipXmlDataByType(-1)
        for i,v in ipairs(equipData) do
            local suit_id = v.suit_id
            if not string.isNilOrEmpty(suit_id) then
                local arr = self.m_equip_suit_cfg[suit_id] or {}
                self.m_equip_suit_cfg[suit_id] = arr
                table.insert(arr, v)
            end
        end
    end
    return self.m_equip_suit_cfg
end
--根据套装id取装备
function EquipForgeConfig:getEquipsBySuitId(suitId)
    suitId = tostring(suitId)
    local config = self:getEquipSuitCfg()
    local res = config[suitId] or {}
    table.sort(res, function(a,b)
        return tonumber(a.site)<tonumber(b.site)
    end)
    return res
end


--根据套装id取装备
function EquipForgeConfig:getEquipsAtlasBySuitId(suitId)
    suitId = tostring(suitId)
    local config = self:getEquipSuitCfgAtlas()
    local res = config[suitId] or {}
    table.sort(res, function(a,b)
        return tonumber(a.site)<tonumber(b.site)
    end)
    return res
end

return EquipForgeConfig