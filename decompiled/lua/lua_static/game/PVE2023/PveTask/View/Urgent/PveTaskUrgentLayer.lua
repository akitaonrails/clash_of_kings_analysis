---------------------------------------------------------------------------------------------
-- 描述 : PVE 任务类型
---------------------------------------------------------------------------------------------
UrgentTaskType = {
    URGENT_TASK_TYPE_0 = 0,              -- 随机紧急任务
    URGENT_TASK_TYPE_1 = 1               -- 建筑紧急任务
}
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 联盟任务视图类
---------------------------------------------------------------------------------------------
local PveTaskUrgentLayer = class("PveTaskUrgentLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:ctor(params)
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskDailyLayer.ccbi",0,viewSize,true,{
    })
	self:initView()
    self.m_parentView = params.parentView
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    self.m_reqTimes = 0 -- 请求次数
    self.data = {}
    self.m_showData = {}
    self:initTableView()
    self.m_commond:reqPveTaskData(3)
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    -- registerScriptObserver(self, self.refreshView, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.requestData, "MSG_UPDATE_PVE_URGENT_TASK")
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:onExit()
    gNotifierCenter:ignoreScope(self)
    -- unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "MSG_UPDATE_PVE_URGENT_TASK")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:refreshView()
    local data = self.m_query:getAchievementData()
    local tbl_0 = {}
    local tbl_1 = {}
    self.data = data
    -- 已经领取的不显示
    for key, v in pairs(data) do
        v.cellType = 1
        if tonumber(v.type) == UrgentTaskType.URGENT_TASK_TYPE_0 then
            table.insert(tbl_0,v)
        elseif v.state ~= '2' and tonumber(v.type) == UrgentTaskType.URGENT_TASK_TYPE_1 then
            table.insert(tbl_1,v)
        end
    end
    if #tbl_1 > 0 then
        table.append(tbl_1,{{cellType=2}})
    end
    table.append(tbl_1,tbl_0)
    self.m_showData = tbl_1
    self:setTableViewDataSource('m_listView', tbl_1)

    local delayRun = function ()
        self.m_reqTimes = 0
    end
    performWithDelay(self, delayRun, 10)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveTask.View.Urgent.PveTaskUrgentCell", 1, 5, "PveTaskUrgentCell")
end

function PveTaskUrgentLayer:cellSizeForTable(table, index)
    if self.m_showData[index+1].cellType == 1 then
        return 640, 200
    end
    return 640,40
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveTaskUrgentLayer:setTableViewDataSource(tvName, data)
    local offset = self.ui.m_listView:getContentOffset()
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_listView:setContentOffset(offset)
    end
end

function PveTaskUrgentLayer:requestData()
    if table.isNilOrEmpty(self.data) then
        return
    end
    if isInPve2023ServerNow() then
        -- 防止不停的刷
        if self.m_reqTimes <= 3 then
            self.m_commond:reqPveTaskData(3)
            self.m_reqTimes = self.m_reqTimes + 1
        end
    end 
end
return PveTaskUrgentLayer