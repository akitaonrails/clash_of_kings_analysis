---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类
---------------------------------------------------------------------------------------------
local PveTaskAllianceLayer = class("PveTaskAllianceLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskDailyLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
    self.m_parentView = params.parentView
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    self:initTableView()
    self.m_commond:reqPveTaskData(2)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:refreshView()
    local data = self.m_query:getDailyAllianceData()
    self:setTableViewDataSource('m_listView', data)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveTask.View.Alliance.PveTaskAllianceCell", 1, 5, "PveTaskDailyCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveTaskAllianceLayer:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
        local info = table.find(data, function(cur)
            return cur.state == '1'
        end)
        self.m_parentView.ui.m_redDot2:setVisible(not not info)
    end
end
return PveTaskAllianceLayer