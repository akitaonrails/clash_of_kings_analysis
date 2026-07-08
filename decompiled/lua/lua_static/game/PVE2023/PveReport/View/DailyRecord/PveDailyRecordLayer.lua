---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE日志视图类-预留
---------------------------------------------------------------------------------------------
local PveDailyRecordLayer = class("PveDailyRecordLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveDailyRecordLayer.ccbi",0,viewSize,true,{
        "onClickSelect"
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:initView()
    self.m_pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.m_pveReportMgr:getDailyRecordCommod()
    self.m_query = self.m_pveReportMgr:getDailyRecordQuery()
    gNotifierCenter:listen(PveBattleReportEvents.ON_DAILY_RECORD_DATA_BACK, self.refreshView, self)
    self.ui.m_selectTxt:setString(getLang("52630064"))  --52630064=只看自己
    self:initTableView()
    self.m_commond:refreshReceiveNewDailyRecord(false)
    self.m_commond:reqDailyRecord()
    -- self:refreshView()
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:refreshView()
    local data = self.m_query:getDailyRecordData()
    if not data then
        return
    end
    self.ui.m_selectSpr:setVisible(not not self.m_selectOnlySelf)
    if self.m_selectOnlySelf then
        local cellData = {}
        for _,logData in ipairs(data) do
            if self:checkShow(logData) then
                table.insert(cellData, logData)
            end
        end
        self:setTableViewDataSource('m_listView', cellData)
    else
        self:setTableViewDataSource('m_listView', data)
    end
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 点击只看自己
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:onClickSelect()
    self.m_selectOnlySelf = not self.m_selectOnlySelf
    self:refreshView()
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 点击只看自己
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:checkShow(logData)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local puid = playerInfo:getProperty("puid")
    return logData.uid == puid
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveReport.View.DailyRecord.PveDailyRecordCell", 1, 5, "PveDailyRecordCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview
---------------------------------------------------------------------------------------------
function PveDailyRecordLayer:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end
return PveDailyRecordLayer