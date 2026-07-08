-- @Author: yuanjinjuan
-- @Date: 2024-09-24 14:41:37
-- @Last Modified by:   yuanjinjuan
-- @Last Modified time: 2024-09-24 14:41:37
-- 配置相关
local DLSCodeConfigModel = class('DLSCodeConfigModel')

function DLSCodeConfigModel:ctor()
    -- init
    self.m_dragonSpellPage = nil    -- 章节表
    self.m_dragonSpellBase = nil    -- 段落表
    self.m_dragonSpellUp = nil      -- 段落升级表
    self.m_dragonSpellItem = nil    -- 消耗表
    self.m_max_level = 1
end

function DLSCodeConfigModel:getDragonSpellPageById(id)
    local eft = self:initDragonSpellPage()
    return eft[id]
end

function DLSCodeConfigModel:initDragonSpellPage()
    if self.m_dragonSpellPage then
        return self.m_dragonSpellPage
    end
    self.m_dragonSpellPage = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('dragon_spell_page')
	for k,v in pairs(xmlData) do  
        self.m_dragonSpellPage[v.id] = v   
    end
    return self.m_dragonSpellPage
end

function DLSCodeConfigModel:initDragonBaseConfig()
    if self.m_dragonSpellBase then
        return self.m_dragonSpellBase
    end
    self.m_dragonSpellBase = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('dragon_spell_words_base')
	for k,v in pairs(xmlData) do  
        self.m_dragonSpellBase[v.id] = v   
    end
    return self.m_dragonSpellBase
end

function DLSCodeConfigModel:initDragonSpellUp()
    if self.m_dragonSpellUp then
        return self.m_dragonSpellUp
    end
    self.m_dragonSpellUp = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('dragon_spell_words_base_up')
	for k,v in pairs(xmlData) do  
        local id = v.words  
        if self.m_dragonSpellUp[id] then
            table.insert(self.m_dragonSpellUp[id],v)
        else
            self.m_dragonSpellUp[id] = {}
            table.insert(self.m_dragonSpellUp[id],v)
        end
    end
    return self.m_dragonSpellUp
end

function DLSCodeConfigModel:getUpConfigById(id)
    local dsu = self:initDragonSpellUp()
    return dsu[id]
end

function DLSCodeConfigModel:getUpConfigByLevel(id,level)
    local dsu = self:initDragonSpellUp()
    if dsu and dsu[id] then
        for key, v in pairs(dsu[id]) do
            if tonumber(v.level) == level then
                return v
            end
        end
    end
    return nil
end

function DLSCodeConfigModel:getWordsConfigById(id)
    local dbc = self:initDragonBaseConfig()
    return dbc[id]
end

function DLSCodeConfigModel:initSpellItemConfig()
    if self.m_dragonSpellItem then
        return self.m_dragonSpellItem
    end
    self.m_dragonSpellItem = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('dragon_spell_item')
	for k,v in pairs(xmlData) do
        self.m_dragonSpellItem[v.itemId] = v
    end
    return self.m_dragonSpellItem
end

function DLSCodeConfigModel:getSpellItemById(id)
    local config = self:initSpellItemConfig() 
    if config then
        return config[id]
    end
end

function DLSCodeConfigModel:getBuffConfig() -- 这里需要读取表

    if not self.buffConfig then 
        local buffXml =  CCCommonUtilsForLua:getGroupByKey("alliance_v2_famous_city_buff")
        self.buffConfig = {}
        for _ ,value in pairs(buffXml) do 
            local buff = {}
            local buffArr = string.split(value.effects,";")
            local valueArr = string.split(value.value,";")
             
            local vBuff =  DataController.LuaEffectController:getEffectFormatStr(buffArr,valueArr[1],"%d")
              
            buff.name = value.des 
            buff.value = vBuff
            buff.numValue = valueArr[1]
            buff.id  = buffArr[1]
            buff.sortId = value.id
            self.buffConfig[#self.buffConfig+1] = buff
        end 

        table.sort(self.buffConfig,function(a,b)
             return tonumber(a.sortId) < tonumber(b.sortId)
        end)
    end   
    
    return self.buffConfig
end 

return DLSCodeConfigModel