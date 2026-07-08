---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 怪物配置类
---------------------------------------------------------------------------------------------
local CPVMonsterConfig = class("CPVMonsterConfig")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CPVMonsterConfig:ctor()
    self:initData()
end
---------------------------------------------------------------------------------------------
-- initData -- 初始化缓存数据
---------------------------------------------------------------------------------------------
function CPVMonsterConfig:initData()
    if not self.m_mapData then
        local data = luaXmlController:getGroupByKey('luaxml_power_verify')
        self.m_xmlData = data
        self.m_mapData = {}
        for k,v in ipairs4ScatteredT(data) do
            local diff = atoi(v.diff)
            local index = atoi(v.index)
            self.m_mapData[diff] = self.m_mapData[diff] or {}
            self.m_mapData[diff][index] = v
        end
    end
    if not self.m_modelData then
        self.m_modelData = luaXmlController:getGroupByKey('luaxml_power_verify_model')
    end
end
---------------------------------------------------------------------------------------------
-- getAllData -- 获取配置数据
---------------------------------------------------------------------------------------------
function CPVMonsterConfig:getAllData()
    return self.m_mapData
end
---------------------------------------------------------------------------------------------
-- getAllModelData -- 获取所有怪物配置数据
---------------------------------------------------------------------------------------------
function CPVMonsterConfig:getAllModelData()
    return self.m_modelData
end
return CPVMonsterConfig