
-- 模块 : COK - PVE 
-- 描述 : PVE 个人成就任务视图类
local PveTaskPersonalLayer = class("PveTaskPersonalLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

-- ctor -- 构造函数
function PveTaskPersonalLayer:ctor(params)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPersonalLayer.ccbi",0,viewSize,true,{
    })
    self.m_parentView = params.parentView
	self:initView()
end

-- initView -- 初始化视图 
function PveTaskPersonalLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
    self.getTaskInfo = self.m_query:checkGetTaskRewardByType('4')
    self.ui.m_lblDes:setString(getLang(self.getTaskInfo.des))
    self:initTableView()
end

-- onEnter -- 进入视图 
function PveTaskPersonalLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    registerScriptObserver(self, self.refreshView, "MSG_REFRESH_TASK_PLOT")
    self.m_commond:reqPveTaskData(4)
end

-- onExit -- 离开视图  
function PveTaskPersonalLayer:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "MSG_REFRESH_TASK_PLOT")
end

-- onCleanup -- 清理视图 
function PveTaskPersonalLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

-- refreshView -- 刷新视图
function PveTaskPersonalLayer:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()
    self.cellMap = {}
    local height = 0
    local data = self.m_query:getPersonalData()
    self.m_data = {}
    -- -- 排序
    for k, v in pairs(data) do
        for key, value in ipairs(v.task or {}) do
            local info = self.m_query:getLocalPveTaskPersonalInfo(value.taskId)

            -- 先状态：可领取>进行中>已领取
            -- 再以order为准，小的在前面。
            local taskStateNum = 0
            for k, v in ipairs(value.taskList or {}) do
                local state = v.state
                if state == "1" then
                    taskStateNum = taskStateNum + 1
                end
            end

            if value.state == '1' or (value.state == '0' and taskStateNum >= #value.taskList) then --可以领取 
                value.orderState = 2
   
            elseif value.state == '2' then -- 已领取
                value.orderState = 0
            else -- 进行中
                value.orderState = 1 
            end
            if info then
                local group = {
                    data = value,
                    info = info
                }
                table.insert(self.m_data, group)
            end
        end
	end
	table.sort(self.m_data, function(d1, d2)
		local info1 = d1.info
		local info2 = d2.info
        local data1 = d1.data
        local data2 = d2.data
        if data1.orderState == data2.orderState then
            return tonumber(info1.order) < tonumber(info2.order) 
        else
            return tonumber(data1.orderState) > tonumber(data2.orderState) 
        end
    end)
    if table.isNilOrEmpty(self.m_data) then
        return
    end

    -- 初始化列表
    for i = #self.m_data, 1, -1 do
		local cell= myRequire("game.PVE2023.PveTask.View.Personal.PveTaskPersonalGroupCell").new()
        cell:refreshCell(self.m_data[i],i)
		self.m_scrollView:addChild(cell)
		cell:setPositionY(height)
		height = height+cell:getContentSize().height
		self.cellMap[i] = cell
	end  
	self.m_scrollView:setContentSize(cc.size(self.ui.m_listView:getContentSize().width, height))
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_listView:getContentSize().height - height))
end

-- initTableView -- 初始化tableview
function PveTaskPersonalLayer:initTableView()
    self.ui.m_listView:removeAllChildren()
    self.m_scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_listView:getContentSize()
    self.m_scrollView:setViewSize(self.viewSize)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_listView:addChild(self.m_scrollView) 
end

return PveTaskPersonalLayer