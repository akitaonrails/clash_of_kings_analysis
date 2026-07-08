---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE日志 命令类
---------------------------------------------------------------------------------------------
local PveDailyRecordCommond = class("PveDailyRecordCommond")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveDailyRecordCommond:ctor()
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_query = self.pveReportMgr:getDailyRecordQuery()
end
---------------------------------------------------------------------------------------------
-- reqDailyRecord -- 获取pve日志
-- 协议：crosspve.aliLogs联盟日志                              
---------------------------------------------------------------------------------------------
-- 协议返参： 
--      logs         array
--          aid          联盟id
--          logType      日志类型
--          uid          玩家id
--          time         时间
--          params       扩展参数  array  string
---------------------------------------------------------------------------------------------                                                  
function PveDailyRecordCommond:reqDailyRecord()
    local cmd = 'crosspve.aliLogs'
    local params = {}
    utils.requestServer( cmd, params, nil, function ( tbl )
        self:parseData(tbl.logs)
        gNotifierCenter:trigger(PveBattleReportEvents.ON_DAILY_RECORD_DATA_BACK)
    end )
end
---------------------------------------------------------------------------------------------
--  parseData -- 解析日志数据
---------------------------------------------------------------------------------------------
function PveDailyRecordCommond:parseData(data)
    table.sort(data, function(a,b)
        return atoi(a.time) > atoi(b.time)
    end)
    self.pveReportMgr:getDailyRecordModel():setData(data)
end
---------------------------------------------------------------------------------------------
--  onHandlePushDailyRecord -- 获取推送日志信息
---------------------------------------------------------------------------------------------
function PveDailyRecordCommond:onHandlePushDailyRecord(data)
    local listModel = self.pveReportMgr:getDailyRecordModel()
    listModel:setTopData(data)
    local logType = atoi(data.logType)
    if self.m_query:checkShowInGameUI(logType) then
        self:refreshReceiveNewDailyRecord(true)
    end
    gNotifierCenter:trigger(PveBattleReportEvents.ON_DAILY_RECORD_DATA_BACK)
end
---------------------------------------------------------------------------------------------
-- refreshReceiveNewDailyRecord -- 设置是否获得新日志
---------------------------------------------------------------------------------------------
function PveDailyRecordCommond:refreshReceiveNewDailyRecord(receive_new)
    self.pveReportMgr:getDailyRecordModel():setReceiveNewDailyRecord(receive_new)
end
return PveDailyRecordCommond