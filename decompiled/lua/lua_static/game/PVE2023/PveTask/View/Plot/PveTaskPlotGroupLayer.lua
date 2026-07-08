---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 剧情任务Npc详情描述Cell
---------------------------------------------------------------------------------------------
local TaskHeadCell = class("TaskHeadCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function TaskHeadCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotHeadCell.ccbi",0,viewSize,true,{
        'onClickGet'
    })
    self.m_pveTaskMgr = PveTaskMgr.getInstance()
    self.m_query = self.m_pveTaskMgr:getTaskQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function TaskHeadCell:refreshCell(info)
	self.m_info = info
	-- 设置颜色
	self.ui.m_nameTxt:setColor(cc.c3b(255,227,131))
	self.ui.m_levelTxt:setColor(cc.c3b(255,255,254))
	self.ui.m_proTxt:setColor(cc.c3b(255,255,254))
    -- 头像、 名字、level、 exp
    local localPveNpcInfo = self.m_query:getLocalPveNpcInfo(info.npcId)
    if localPveNpcInfo then
        self.ui.m_nameTxt:setString(getLang(localPveNpcInfo.name))
        self.ui.m_headSp:setSpriteFrame(CCLoadSprite:call("loadResource", localPveNpcInfo.icon..".png"))
    end
    self.ui.m_levelTxt:setString("Lv."..info.level)
    local pveNpcLvInfo = self.m_query:getLocalPveNpcLvInfo(localPveNpcInfo.level_groupid,info.level)
    if pveNpcLvInfo and pveNpcLvInfo.exp then
        local scale = tonumber(info.exp) / tonumber(pveNpcLvInfo.exp)
        if scale < 0 then scale = 0 end
        if scale > 1 then scale = 1 end
        self.ui.m_progressBar:setScaleX(scale)
        self.ui.m_proTxt:setString(info.exp.."/"..pveNpcLvInfo.exp)
    end
	if pveNpcLvInfo.max_level then
        self.ui.m_proTxt:setString(getLang("260015"))
    end
end

---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE Npc任务组展示视图
---------------------------------------------------------------------------------------------
local PveTaskPlotGroupLayer = class("PveTaskPlotGroupLayer", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:ctor(data)
    -- utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotGroupLayer.ccbi",0,nil,true,{
    --     'onClickClose','onReturnButtonClick'
    -- })
	utils.getExtendClass( "Template_ui" ):create(self,"PveTaskPlotGroupLayer.ccbi",0,nil,true,{
        'onClickClose','onReturnButtonClick'
    })
	self.m_pveTaskMgr = PveTaskMgr.getInstance()
	self.m_query = self.m_pveTaskMgr:getTaskQuery()
	self.m_npcId = data.npcId
	self:initView()
	gNotifierCenter:listen(PveTaskEvents.ON_TASK_DATA_BACK, self.initView, self)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:initView()
	self.m_currentData = {}	--当前需要完成数据
	self.m_storyData = {} -- 历史完成数据
	local data = self.m_query:getPlotNpcInfo(self.m_npcId)
	self.m_info = data
	self.m_data = data.npcTask
	local localGroupData = {}
	local maxGroupId = 0
	for k, v in pairs(self.m_data) do
		local info = self.m_query:getLocalTaskStoryInfo(v.taskId)
		if info then
			if tonumber(info.groupid) > maxGroupId then
				maxGroupId = tonumber(info.groupid)
			end
			local group = {
				data = v,
				info = info
			}
			table.insert(localGroupData, group)
		end
	end
	table.sort(localGroupData, function(d1, d2)
		local data1 = d1.info
		local data2 = d2.info
        return tonumber(data1.groupid) > tonumber(data2.groupid) 
    end)
	for k, v in pairs(localGroupData) do
		local info = v.info
		if tonumber(info.groupid) == maxGroupId then
			table.insert(self.m_currentData, v)
		else
			table.insert(self.m_storyData, v)
		end
	end
	self:sortCurrentData()
	self:sortStoryData()
	self:initTableView()
	self:refreshView()
	--self:refreshTaskRedDot()
    return true
end
-- 当前任务排序  -- 0未完成 1 已完成 2已领取 3未解锁
function PveTaskPlotGroupLayer:sortCurrentData()
	table.sort(self.m_currentData, function(d1, d2)
		local data1 = d1.data
		local data2 = d2.data
		local info1 = d1.info
		local info2 = d2.info
		-- 排序顺序（已完成》未完成》未解锁》已领奖）临时改变状态未了排序
		local state1 = tonumber(data1.state)
		local state2 = tonumber(data2.state)
		if data1.state == "1" then
			state1 = -1
		end
		if data2.state == "1" then
			state2 = -1
		end
		if data1.state == "2" then
			state1 = 4
		end
		if data2.state == "2" then
			state2 = 4
		end
		-- -- 计算完成的任务数量(state状态服务器有时候更新不及时 需要自己计算下)
		-- local taskStateNum = 0
		-- for k, v in pairs(data1.taskList) do
		-- 	 local state = v.state
		-- 	 if state == "1" then
		-- 		 taskStateNum = taskStateNum + 1
		-- 	 end
		-- end
		-- if taskStateNum == #data1.taskList then
		-- 	state1 = -1
		-- end
		-- taskStateNum = 0
		-- for k, v in pairs(data2.taskList) do
		-- 	local state = v.state
		-- 	if state == "1" then
		-- 		taskStateNum = taskStateNum + 1
		-- 	end
		-- end
		-- if taskStateNum == #data2.taskList then
		-- 	state2 = -1
		-- end
        if state1 ~= state2 then
            return state1 < state2
        elseif tonumber(info1.order) ~=  tonumber(info2.order) then
            return tonumber(info1.order) <  tonumber(info2.order)
		end
		return false
    end)
end
-- 历史人物排序  -- 0未完成 1 已完成 2已领取 3未解锁
function PveTaskPlotGroupLayer:sortStoryData()
	table.sort(self.m_storyData, function(d1, d2)
		local data1 = d1.data
		local data2 = d2.data
		local info1 = d1.info
		local info2 = d2.info
		-- 排序顺序（已完成》未完成》未解锁》已领奖）临时改变状态未了排序
		local state1 = tonumber(data1.state)
		local state2 = tonumber(data2.state)
		if data1.state == "1" then
			state1 = -1
		end
		if data2.state == "1" then
			state2 = -1
		end
		if data1.state == "2" then
			state1 = 4
		end
		if data2.state == "2" then
			state2 = 4
		end
        if state1 ~= state2 then
            return state1 < state2
        elseif tonumber(info1.order) ~=  tonumber(info2.order) then
            return tonumber(info1.order) >  tonumber(info2.order)
		end
		return false
    end)
end
-- refreshView -- 刷新视图
function PveTaskPlotGroupLayer:refreshView()
	if self.m_scrollView == nil then
		return
	end
	self.m_scrollView:getContainer():removeAllChildren()
    self.cellMap = {}
    local height = 0
	-- 任务列表
	for i = #self.m_storyData, 1, -1 do
		local cell= myRequire("game.PVE2023.PveTask.View.Plot.PveTaskPlotGroupCell").new()
        cell:refreshCell(self.m_storyData[i],i)
		self.m_scrollView:addChild(cell)
		cell:setPositionY(height)
		height = height+cell:getContentSize().height
	end
	for i = #self.m_currentData, 1, -1 do
		local cell= myRequire("game.PVE2023.PveTask.View.Plot.PveTaskPlotGroupCell").new()
        cell:refreshCell(self.m_currentData[i],i)
		self.m_scrollView:addChild(cell)
		cell:setPositionY(height)
		height = height+cell:getContentSize().height
	end
	-- 不可领取的提示
	local getTaskInfo = self.m_query:checkGetTaskRewardByType('1')
	if getTaskInfo.get == "0" then
		self:showTips(height,getTaskInfo.des)
		height = height + 80
    end
	-- npc详情
	local cell = TaskHeadCell:create()
	cell:refreshCell(self.m_info)
	self.m_scrollView:addChild(cell)
	cell:setPositionY(height)
	height = height+cell:getContentSize().height
	
	if self.ui.m_listView:isVisible() then
		self.m_scrollView:setContentSize(cc.size(self.ui.m_listView:getContentSize().width, height))
		self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_listView:getContentSize().height - height))
	end
end
-- initTableView -- 初始化tableview
function PveTaskPlotGroupLayer:initTableView()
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
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:onEnter()
    self.ui.m_titleTxt:setString(getLang('4249107'))
	gNotifierCenter:listen(PveTaskEvents.ON_TASK_REWARD_BACK, self.refreshView, self)
    UIComponent:call("showPopupView", 5)
	--self = tolua.cast(self, "PopupBaseView")
   -- self:call("showCloseBtn", true)
end
-- onExit -- 离开视图  
function PveTaskPlotGroupLayer:onExit()
	gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, PveTaskEvents.ON_TASK_REWARD_BACK)
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 退出视图
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:onClickClose()
    PopupViewController:call("removeAllPopupView")
end
---------------------------------------------------------------------------------------------
-- onReturnButtonClick -- 左上角 返回按钮 点击响应函数    
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:onReturnButtonClick( )
	PopupViewController:call("goBackPopupView")
end
---------------------------------------------------------------------------------------------
-- showTips -- 不可领取的提示    
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:showTips(height,des)
	local spr = CCLoadSprite:call("createSprite", "BattleReportBG_fengexian.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(self:getContentSize().width / 2 - spr:getContentSize().width/2, height + 18))
	self.m_scrollView:addChild(spr)

	
	local label = CCLabelIF:call("create1","")
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(150,137,109))
    label:setAnchorPoint(ccp(0.5, 0))
	label:call("setDimensions", cc.size(620,50))
	label:call("setHorizontalAlignment", cc.TEXT_ALIGNMENT_CENTER)
    label:call("setVerticalAlignment", cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    label:setPosition(0,height + 30)
	--self.m_scrollView:addChild(label)

	self.ui.m_tips:setString(getLang(des))
	self.ui.m_tips:removeFromParent()
	self.m_scrollView:addChild(self.ui.m_tips)
	self.ui.m_tips:setColor(cc.c3b(150,137,109))
	self.ui.m_tips:setPosition(self.m_scrollView:getContentSize().width/2 - self.ui.m_tips:getContentSize().width/2,height + 30)
end
---------------------------------------------------------------------------------------------
-- refreshTaskRedDot -- 刷新红点 
---------------------------------------------------------------------------------------------
function PveTaskPlotGroupLayer:refreshTaskRedDot()
	local taskQuery = PveTaskMgr.getInstance():getTaskQuery()
	if taskQuery:checkRedDot() then
    	self.ui.m_redDotRoot:setVisible(true)
		local cnt_tab = #self.m_switchNames
		for i = 1, cnt_tab do
			local redSpr = self.ui['m_redDot' .. i]
			redSpr:setVisible(taskQuery:checkRedDotWithType(i))
		end
	else
		self.ui.m_redDotRoot:setVisible(false)
	end
end
return PveTaskPlotGroupLayer
