---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报 数据详情模型类
---------------------------------------------------------------------------------------------
-- 成员 : 
--      m_listData   -- 战报详情数据
--      m_mapData    -- 战报详情数据map结构
---------------------------------------------------------------------------------------------
local PveBattleReportModel = class("PveBattleReportModel")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportModel:ctor()
    self.m_listData = {}
    self.m_mapData = {}
    CC_SYNTHESIZE(self, "receiveNewReport", "ReceiveNewReport", false)
end
---------------------------------------------------------------------------------------------
-- setData -- 设置缓存数据
---------------------------------------------------------------------------------------------
function PveBattleReportModel:setData(data)
    self.m_listData = data
    for _,v in ipairs(data) do
        self.m_mapData[v.mailId] = v
    end
end
---------------------------------------------------------------------------------------------
-- setTopData -- 顶部插入一条数据
---------------------------------------------------------------------------------------------
function PveBattleReportModel:setTopData(data)
    table.insert(self.m_listData, 1, data)
    self.m_mapData[data.mailId] = data
end
---------------------------------------------------------------------------------------------
-- getData -- 获取缓存数据
---------------------------------------------------------------------------------------------
function PveBattleReportModel:getData()
    return self.m_listData
end
---------------------------------------------------------------------------------------------
-- getMapData -- 获取缓存map数据
---------------------------------------------------------------------------------------------
function PveBattleReportModel:getMapData()
    return self.m_mapData
end
---------------------------------------------------------------------------------------------
-- clearData -- 清除缓存数据
---------------------------------------------------------------------------------------------
function PveBattleReportModel:clearData()
    self.m_listData = {}
    self.m_mapData = {}
end
---------------------------------------------------------------------------------------------
-- setAllDataRead -- 设置所有数据已读
---------------------------------------------------------------------------------------------
function PveBattleReportModel:setAllDataRead()
    for _,v in ipairs(self.m_listData) do
        if v.status == '0' then
            v.status = '1'
            self.m_mapData[v.mailId].status = '1'
        end
    end
end
return PveBattleReportModel