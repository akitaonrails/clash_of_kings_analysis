---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 任务展示视图
---------------------------------------------------------------------------------------------
local fontColor_unselect = cc.c3b(166, 171, 176)
local fontColor_select = cc.c3b(251, 235, 187)

local PveTaskView = class("PveTaskView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveTaskView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PveBattleReport_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PveEntrance_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_1_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PVES2Monster2_face")
	CCLoadSprite:call("loadDynamicResourceByName", "PVEMonsterIcon")
    utils.getExtendClass( "Template_ui" ):create(self,"PveTaskView.ccbi",0,nil,true,{
        'onClickClose','onReturnButtonClick'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveTaskView:initView()
	-- 子页的父结点
	self.m_contentNodes = {}
	-- 子页实例
	self.m_contentRoots = {}
	-- 创建子页实例的类路径
	self.m_contentRootNames = {}
	-- 获取子页创建的数据
	self.m_contentDatas = {}

	self.m_typeForIdx = {}
	local taskQuery = PveTaskMgr.getInstance():getTaskQuery()
	local tabData = taskQuery:getPveTaskTab()
	-- 初始化页签数据
	self.m_switchNames = {}
	for k, v in pairs(tabData) do
		local isShow = true
		if isInPve2023ServerNow() then
			isShow = v.pveShow
		else
			isShow = v.cokShow
		end
		if isShow == "1" then
			table.insert(self.m_switchNames,getLang(v.name))
			table.insert(self.m_typeForIdx,tonumber(v.type))
			local type = tonumber(v.type)
			if tonumber(v.type) == PveTaskType.PVETASK_PLOT then
				self.m_contentRootNames[tonumber(v.type)] = "game.PVE2023.PveTask.View.Plot.PveTaskPlotLayer"
				self.m_contentNodes[tonumber(v.type)] = self.ui.m_content1
				self.m_contentDatas[tonumber(v.type)] = handler(self,self.getPlotTaskData)
			elseif tonumber(v.type) == PveTaskType.PVETASK_URGENT then
				self.m_contentRootNames[tonumber(v.type)] = "game.PVE2023.PveTask.View.Urgent.PveTaskUrgentLayer"
				self.m_contentNodes[tonumber(v.type)] = self.ui.m_content2
				self.m_contentDatas[tonumber(v.type)] = handler(self,self.getAchievementTaskData)
			elseif tonumber(v.type) == PveTaskType.PVETASK_SEASON then
				self.m_contentRootNames[tonumber(v.type)] = "game.PVE2023.PveTask.View.Season.PveTaskSeasonLayer"
				self.m_contentNodes[tonumber(v.type)] = self.ui.m_content3
				self.m_contentDatas[tonumber(v.type)] = handler(self,self.getAllianceTaskData)
			elseif tonumber(v.type) == PveTaskType.PVETASK_PERSONAL then
				self.m_contentRootNames[tonumber(v.type)] = "game.PVE2023.PveTask.View.Personal.PveTaskPersonalLayer"
				self.m_contentNodes[tonumber(v.type)] = self.ui.m_content4
				self.m_contentDatas[tonumber(v.type)] = handler(self,self.getPersonalTaskData)
			end
		end	
	end
    self.m_curIdx = 1
    self:setSwitch()
	self:refreshTaskRedDot()
    return true
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveTaskView:onEnter()
	registerScriptObserver(self, self.refreshTaskRedDot, "ON_TASK_REWARD_BACK")
    self.ui.m_titleTxt:setString(getLang('4249107'))
    UIComponent:call("showPopupView", 5)
end
-- onExit -- 离开视图  
function PveTaskView:onExit()
	unregisterScriptObserver(self, "ON_TASK_REWARD_BACK")
    --gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveTaskView:setSwitch(  )
	local touchGroup = self.m_touchGroup

	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.nodeccb:getContentSize().width
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="PveTaskView",fc_cfg = {fontColor_unselect,20}},handler(self,self.toggleIdx))
			
        self.ui.m_switchroot:addChild(touchGroup)
		self.m_touchGroup = touchGroup
		self:setTouchGroupFontColor(1)
	end
end
---------------------------------------------------------------------------------------------
-- toggleIdx -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function PveTaskView:toggleIdx( switchIdx )
	self:setTouchGroupFontColor(switchIdx)
	switchIdx = self.m_typeForIdx[switchIdx]
	local t_data = self.m_contentDatas[switchIdx]()
	if not t_data then
		self.m_touchGroup:highLight(self.m_curIdx or 1)
		return
	end
	self.m_curIdx = switchIdx
	for i,v in pairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
		local content = self.m_contentRoots[i]
		if content and content.onSwitchChanged then
			content:onSwitchChanged(i == switchIdx)
		end
	end
	local content_node = self.m_contentRoots[switchIdx]
	if not content_node then
		content_node = Drequire(self.m_contentRootNames[switchIdx]):create(t_data)
		self.m_contentRoots[switchIdx] = content_node
		content_node:setScale(1)
		self.m_contentNodes[switchIdx]:addChild(content_node)
	end
end
function PveTaskView:setTouchGroupFontColor( idx )
	if not self.m_touchGroup then
		return
	end
    for i,v in ipairs(self.m_touchGroup.m_btns) do
        local txt = v.m_btnTxt
        if txt then
            txt:setColor(idx == i and fontColor_select or fontColor_unselect)
        end
    end
end
---------------------------------------------------------------------------------------------
-- getPlotTaskData -- 获取剧情任务数据
---------------------------------------------------------------------------------------------
function PveTaskView:getPlotTaskData(  )
	local v_sz = self.m_contentNodes[1]:getContentSize()
	return {viewSize = v_sz, parentView = self}
end
---------------------------------------------------------------------------------------------
-- getAllianceTaskData -- 获取联盟任务数据
---------------------------------------------------------------------------------------------
function PveTaskView:getAllianceTaskData(  )
	local v_sz = self.m_contentNodes[2]:getContentSize()
	return {viewSize = v_sz, parentView = self}
end
---------------------------------------------------------------------------------------------
-- getAchievementTaskData -- 获取联盟任务数据
---------------------------------------------------------------------------------------------
function PveTaskView:getAchievementTaskData(  )
	local v_sz = self.m_contentNodes[3]:getContentSize()
	return {viewSize = v_sz, parentView = self}
end
---------------------------------------------------------------------------------------------
-- getPersonalTaskData -- 获取个人成就任务数据
---------------------------------------------------------------------------------------------
function PveTaskView:getPersonalTaskData(  )
	local v_sz = self.m_contentNodes[4]:getContentSize()
	return {viewSize = v_sz, parentView = self}
end
---------------------------------------------------------------------------------------------
-- getContentRoottNames -- 获取layer目录
---------------------------------------------------------------------------------------------
function PveTaskView:getContentRoottNames(  )
	return {
		
	}
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 退出视图
---------------------------------------------------------------------------------------------
function PveTaskView:onClickClose()
    PopupViewController:call("removeAllPopupView")
end
---------------------------------------------------------------------------------------------
-- onReturnButtonClick -- 左上角 返回按钮 点击响应函数    
---------------------------------------------------------------------------------------------
function PveTaskView:onReturnButtonClick( )
	PopupViewController:call("goBackPopupView")
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveTaskView:onCleanup()
	PveTaskMgr.getInstance():getTaskCommod():reqPveTaskTypeFinish()
	gNotifierCenter:printEvents()
end
---------------------------------------------------------------------------------------------
-- refreshTaskRedDot -- 刷新红点 
---------------------------------------------------------------------------------------------
function PveTaskView:refreshTaskRedDot()
	local taskQuery = PveTaskMgr.getInstance():getTaskQuery()
	local cnt_tab = #self.m_switchNames
	local btns = self.m_touchGroup:getBtns()
	for i = 1, #btns do
		if btns[i]:getChildByName("red") then
			btns[i]:getChildByName("red"):removeFromParent()
		end
		local type = self.m_typeForIdx[i]
		if taskQuery:checkRedDotByType(type) > 0 then
			local redSpr = CCLoadSprite:call("createSprite", "mail_unread_Icon.png")
			redSpr:setName("red")
			redSpr:setScale(0.5)
			redSpr:setPosition(cc.p(btns[i]:getContentSize().width - redSpr:getContentSize().width/2,btns[i]:getContentSize().height -redSpr:getContentSize().height/2 ))
			btns[i]:addChild(redSpr)
		end
	end
end
return PveTaskView
