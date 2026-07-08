
-- 模块 : COK - PVE 
-- 描述 : PVE 剧情任务视图类
local PveTaskPlotLayer = class("PveTaskPlotLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

-- ctor -- 构造函数
function PveTaskPlotLayer:ctor(params)
    CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
    local viewSize = params.viewSize
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotLayer.ccbi",0,viewSize,true,{
    })
    self.m_parentView = params.parentView
	self:initView()
end

-- initView -- 初始化视图 
function PveTaskPlotLayer:initView()
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_commond = self.m_pveTaskMgr:getTaskCommod()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
   
    self:initTableView()
end

-- onEnter -- 进入视图 
function PveTaskPlotLayer:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    registerScriptObserver(self, self.refreshView, "MSG_REFRESH_TASK_PLOT")
    self.m_commond:reqPveTaskData(1)
end

-- onExit -- 离开视图  
function PveTaskPlotLayer:onExit()
    gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "MSG_REFRESH_TASK_PLOT")
end

-- onCleanup -- 清理视图 
function PveTaskPlotLayer:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

-- refreshView -- 刷新视图
function PveTaskPlotLayer:refreshView()
    self.m_scrollView:getContainer():removeAllChildren()
    local data = self.m_query:getPlotData()
    self.cellMap = {}
    local height = 0
    self.m_data = {}
    -- 排序
    for k, v in pairs(data) do
        local info = self.m_query:getLocalPveNpcInfo(v.npcId)
		if info then
			local group = {
				data = v,
				info = info
			}
			table.insert(self.m_data, group)
		end
	end
	table.sort(self.m_data, function(d1, d2)
		local data1 = d1.info
		local data2 = d2.info
        return tonumber(data1.order) < tonumber(data2.order) 
    end)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    -- 初始化列表
    for i = #self.m_data, 1, -1 do
		local cell= myRequire("game.PVE2023.PveTask.View.Plot.PveTaskPlotCell").new()
        cell:refreshCell(self.m_data[i].data,i)
        cell:setParentNode(self.m_parentView)
		self.m_scrollView:addChild(cell)
		cell:setPositionY(height)
		height = height+cell:getContentSize().height
		self.cellMap[i] = cell
	end  
	self.m_scrollView:setContentSize(cc.size(self.ui.m_listView:getContentSize().width, height))
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_listView:getContentSize().height - height))
end

-- initTableView -- 初始化tableview
function PveTaskPlotLayer:initTableView()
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

return PveTaskPlotLayer