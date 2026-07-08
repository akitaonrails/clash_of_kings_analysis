---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE战报视图类
---------------------------------------------------------------------------------------------
local PveBattleReportLayer = class("PveBattleReportLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportLayer.ccbi",0,viewSize,true,{
        'onClickAllRead'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:initView()
    self.pveReportMgr = PveReportMgr.getInstance()
    self.m_commond = self.pveReportMgr:getBattleReportCommod()
    self.m_query = self.pveReportMgr:getBattleReportQuery()
    gNotifierCenter:listen(PveBattleReportEvents.ON_BATTLE_REPORT_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveBattleReportEvents.ON_BATTLE_REPORT_DETAIL_BACK, self.refreshView, self)
    self:initTableView()
    -- 52630094=全部已读
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReadAll, getLang('52630094'))
    self.m_commond:reqFightReportList()
    self.m_commond:refreshReceiveNewReport(false)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:refreshView()
    local hadUnRead = self.m_query:checkUnReadBattleReport()
    self.ui.m_btnReadAll:setEnabled(hadUnRead)
    local data = self.m_query:getReportListData()
    self:setTableViewDataSource('m_listView',data)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveReport.View.PveBattleReportCell", 1, 5, "PveBattleReportCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- onClickAllRead -- 点击全部已读
---------------------------------------------------------------------------------------------
function PveBattleReportLayer:onClickAllRead()
    self.m_commond:reqReadAllFightReport()
end
return PveBattleReportLayer