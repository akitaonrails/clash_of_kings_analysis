---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 日志 查询类  
---------------------------------------------------------------------------------------------
local PveDailyRecordQuery = class("PveDailyRecordQuery")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:ctor()
    self.pveReportMgr = PveReportMgr.getInstance()
end
---------------------------------------------------------------------------------------------
-- getDailyRecordData -- 获取当前缓存中 日志详情数据
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:getDailyRecordData()
    return self.pveReportMgr:getDailyRecordModel():getData()
end
---------------------------------------------------------------------------------------------
-- getNewestDailyRecordData -- 获取最新一个日志
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:getNewestDailyRecordData()
    local data = self:getDailyRecordData()
    return data and data[1] or {}
end
---------------------------------------------------------------------------------------------
-- checkShowInGameUI -- 是否主页面展示
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:checkShowInGameUI(type)
    return not (type == PveDailyRecordType.FIGHT_FAIL 
        or type == PveDailyRecordType.KICKED_ASSEMBLY
        or type == PveDailyRecordType.FALL_EXPECTED_POSITION)
end
---------------------------------------------------------------------------------------------
-- checkReceiveNewDailyRecord -- 检查是否获得新日志
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:checkReceiveNewDailyRecord()
    return self.pveReportMgr:getDailyRecordModel():getReceiveNewDailyRecord()
end
---------------------------------------------------------------------------------------------
-- getShowInGameUIData -- 获取主页面最新一个日志
---------------------------------------------------------------------------------------------
function PveDailyRecordQuery:getShowInGameUIData()
    local data = self:getDailyRecordData()
    local info = table.find(data, function(cur)
        local logType = atoi(cur.logType)
        return self:checkShowInGameUI(logType)
    end)
    return info or {}
end
return PveDailyRecordQuery