-- @Author: yanwei
-- @Date: 2022-02-21 11:26:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:26:50
-- pve 配置
local DungeonConfigModel = class('DungeonConfigModel')
function DungeonConfigModel:create(  )
	local model = DungeonConfigModel.new()
	model:initModel()
	return model
end

function DungeonConfigModel:initModel(  )
    self.m_dungeon_group_cfg = nil
    self.m_dungeon_main_cfg = nil
    self.m_dungeon_monster_cfg = nil
    self.m_dungeon_event_cfg = nil
    self:initDataConfig()
    self:initSoldierCfg()
end

function DungeonConfigModel:initDataConfig()
    -- 1	克制系数	克制系数，被克制系数，无系数系数
    -- 2	战力系数	random（X~Y）
    -- 3	各种情况的回合数	3种情况的回合数量
    -- 4	血条系数	固定值
    -- 5	掉血系数	random（X~Y）
    local dict = CCCommonUtilsForLua:call("getPropDictByIdGroup", "data_config", 'dungeon_battle')
    local tbl = dictToLuaTable(dict)
    self.m_data_config = tbl
    tbl.k1 = tbl.k1 or '1.3|0.77|1'
    tbl.k1 = string.split(tbl.k1, '|')
    tbl.k2 = tbl.k2 or '0.9|1.1'
    tbl.k2 = string.split(tbl.k2, '|')
    tbl.k3 = tbl.k3 or '1|2|3'
    tbl.k3 = string.split(tbl.k3, '|')
    tbl.k4 = tbl.k4 or '1.01'
    tbl.k5 = tbl.k5 or '-0.1|0.1'
    tbl.k5 = string.split(tbl.k5, '|')
end

function DungeonConfigModel:initSoldierCfg()
    -- 兵种信息
    self.m_soldiers = {
        ['1'] = {
            type = '1',
            name = '2000401',
            icon = 'dungeon_bu',
            restraint = '2',
        },
        ['2'] = {
            type = '2',
            name = '2000402',
            icon = 'dungeon_qi',
            restraint = '3',
        },
        ['3'] = {
            type = '3',
            name = '2000403',
            icon = 'dungeon_gong',
            restraint = '4',
        },
        ['4'] = {
            type = '4',
            name = '2000404',
            icon = 'dungeon_che',
            restraint = '1',
        },
    }
end

function DungeonConfigModel:getDungeonGroupCfg()
    if self.m_dungeon_group_cfg then
        return self.m_dungeon_group_cfg
    end
    local xmlData = luaXmlController:getGroupByKey("luaxml_dungeon_group")
    self.m_dungeon_group_cfg = xmlData
    return self.m_dungeon_group_cfg
end

function DungeonConfigModel:getDungeonMainCfg()
    if self.m_dungeon_main_cfg then
        return self.m_dungeon_main_cfg
    end
    local xmlData = luaXmlController:getGroupByKey("luaxml_dungeon_main")
    self.m_dungeon_main_cfg = xmlData
    return self.m_dungeon_main_cfg
end

function DungeonConfigModel:getDungeonMonsterCfg()
    if self.m_dungeon_monster_cfg then
        return self.m_dungeon_monster_cfg
    end
    local xmlData = luaXmlController:getGroupByKey("luaxml_dungeon_monster")
    self.m_dungeon_monster_cfg = xmlData
    return self.m_dungeon_monster_cfg
end

function DungeonConfigModel:getDungeonEventCfg()
    if self.m_dungeon_event_cfg then
        return self.m_dungeon_event_cfg
    end
    local xmlData = luaXmlController:getGroupByKey("luaxml_dungeon_event")
    self.m_dungeon_event_cfg = xmlData
    return self.m_dungeon_event_cfg
end

function DungeonConfigModel:getDungeonGroupById(id)
    -- 取章节信息
    local dungeon_group = self:getDungeonGroupCfg()
    return dungeon_group[id]
end

function DungeonConfigModel:getDungeonGroupByType(groupType)
    -- 根据类型 取章节信息
    groupType = groupType or '1'
    groupType = tostring(groupType)
    local dungeon_group = self:getDungeonGroupCfg()
    local res = {}
    for k,v in pairs(dungeon_group) do
        if v.type == groupType then
            table.insert(res, v)
        end
    end
    return res
end

function DungeonConfigModel:getDungeonMainById(id)
    -- 根据id取点信息
    local dungeon_main = self:getDungeonMainCfg()
    return dungeon_main[id]
end

function DungeonConfigModel:getDungeonMonsterById(id)
    -- id取怪物配置
    local dungeon_monster = self:getDungeonMonsterCfg()
    return dungeon_monster[id]
end

function DungeonConfigModel:getSoldierCfg()
    return self.m_soldiers
end

function DungeonConfigModel:getSoldierCfgByType(tpe)
    -- 根据兵种类型取兵种信息
    tpe = tpe or '1'
    tpe = tostring(tpe)
    return self.m_soldiers[tpe]
end

function DungeonConfigModel:getDataConfigByKey(key)
    -- 根据key取data_config的值
    return self.m_data_config[key]
end

function DungeonConfigModel:getDungeonEventById(id)
    -- 根据id取事件
    local dungeon_event = self:getDungeonEventCfg();
    return dungeon_event[id]
end

return DungeonConfigModel