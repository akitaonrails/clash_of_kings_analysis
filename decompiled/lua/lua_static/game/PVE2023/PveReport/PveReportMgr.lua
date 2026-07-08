---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报&日志 管理类
---------------------------------------------------------------------------------------------
local PveReportMgr = class("PveReportMgr")
---------------------------------------------------------------------------------------------
-- getInstance -- 获取单例
---------------------------------------------------------------------------------------------
local _instance = nil 
function PveReportMgr.getInstance(  )
	if nil == _instance then
		_instance = PveReportMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end
---------------------------------------------------------------------------------------------
-- ctor -- 初始化
---------------------------------------------------------------------------------------------
function PveReportMgr:ctor()
    require("game.PVE2023.PveReport.PveBattleReportEvents")
end
---------------------------------------------------------------------------------------------
-- purge -- 数据回收  
---------------------------------------------------------------------------------------------
function PveReportMgr:purge()
    self.reportModel = nil
    self.reportDetailModel = nil
    self.m_dailyRecordModel = nil
end
---------------------------------------------------------------------------------------------
-- getBattleReportCommod -- 获取战报命令对象          
---------------------------------------------------------------------------------------------
function PveReportMgr:getBattleReportCommod()
    return Drequire("game.PVE2023.PveReport.Commond.PveBattleReportCommond"):create()
end

---------------------------------------------------------------------------------------------
-- getBattleReportQuery -- 获取战报命令对象          
---------------------------------------------------------------------------------------------
function PveReportMgr:getBattleReportQuery()
    return Drequire("game.PVE2023.PveReport.Query.PveBattleReportQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getReportListModel -- 获取战报列表模型对象         
---------------------------------------------------------------------------------------------
function PveReportMgr:getReportListModel()
    if not self.reportModel then
        self.reportModel = require("game.PVE2023.PveReport.Model.PveBattleReportModel"):create()
    end
    return self.reportModel
end
---------------------------------------------------------------------------------------------
-- getCacheDetailModel -- 获取日志模型对象         
---------------------------------------------------------------------------------------------
function PveReportMgr:getReportDetailModel()
    if not self.reportDetailModel then
        self.reportDetailModel = require("game.PVE2023.PveReport.Model.PveBattleReportDetailModel"):create()
    end
    return self.reportDetailModel
end
---------------------------------------------------------------------------------------------
-- getDailyRecordCommod -- 获取日志命令对象          
---------------------------------------------------------------------------------------------
function PveReportMgr:getDailyRecordCommod()
    return Drequire("game.PVE2023.PveReport.Commond.PveDailyRecordCommond"):create()
end
---------------------------------------------------------------------------------------------
-- getDailyRecordQuery -- 获取日志命令对象          
---------------------------------------------------------------------------------------------
function PveReportMgr:getDailyRecordQuery()
    return Drequire("game.PVE2023.PveReport.Query.PveDailyRecordQuery"):create()
end
---------------------------------------------------------------------------------------------
-- getCacheDetailModel -- 获取日志模型对象         
---------------------------------------------------------------------------------------------
function PveReportMgr:getDailyRecordModel()
    if not self.m_dailyRecordModel then
        self.m_dailyRecordModel = require("game.PVE2023.PveReport.Model.PveDailyRecordModel"):create()
    end
    return self.m_dailyRecordModel
end
---------------------------------------------------------------------------------------------
-- getDailyRecordHandler -- 获取日志命令对象          
---------------------------------------------------------------------------------------------
function PveReportMgr:getDailyRecordHandler()
    return Drequire("game.PVE2023.PveReport.Handler.PveDailyRecordHandler")
end
---------------------------------------------------------------------------------------------
-- showBattleReportView -- 展示战报日志页面
---------------------------------------------------------------------------------------------
function PveReportMgr:showBattleReportView(logTab)
	local view = Drequire("game.PVE2023.PveReport.View.PveReportView"):create(logTab)
	PopupViewController:addPopupInView(view)
end
---------------------------------------------------------------------------------------------
-- showBattleReportDetailView -- 展示战报日志详情页面
---------------------------------------------------------------------------------------------
function PveReportMgr:showBattleReportDetailView(mailUid)
	local view = Drequire("game.PVE2023.PveReport.View.PveBattleReportDetailView"):create(mailUid)
	PopupViewController:addPopupInView(view)
end
return PveReportMgr