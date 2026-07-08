---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 成就任务视图类
---------------------------------------------------------------------------------------------
local PveTaskAchievementLayer = class("PveTaskAchievementLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskDailyLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
    self.m_parentView = params.parentView
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    self:initTableView()
    self.m_commond:reqPveTaskData(3)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:onExit()
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:refreshView()
    local data = self.m_query:getAchievementData()
    self:setTableViewDataSource('m_listView', data)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveTask.View.Achievement.PveTaskAchievementCell", 1, 5, "PveTaskDailyCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveTaskAchievementLayer:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
        local info = table.find(data, function(cur)
            return cur.state == '1'
        end)
        self.m_parentView.ui.m_redDot3:setVisible(not not info)
    end
end
return PveTaskAchievementLayer