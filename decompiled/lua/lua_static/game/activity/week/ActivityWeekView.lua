-- 【周常活动】
-- 【2018.1.22  awen】

local ActivityWeekView = class("ActivityWeekView",
    function()
        return PopupBaseView:create()
    end
)
ActivityWeekView.__index = ActivityWeekView

function ActivityWeekView.create( actId )
	local view = ActivityWeekView.new()
	Drequire("game.activity.week.ActivityWeekView_ui"):create(view, 1)
	if view:initView(actId) == false then
		return nil
	end
  	return view
end

function ActivityWeekView:ctor( )
	require('game.activity.week.ActivityWeekController')
	self.controller = ActivityWeekController.getInstance()
end

function ActivityWeekView:initView( actId )
	Dprint('ActivityWeekView:initView actId ', actId)
	self.actId = actId
	self.obj = ActivityController:call("getInstance"):call("getActObj", actId)

    if not self.obj then
    	Dprint('ActivityWeekView:initView | can not get actId =', actId)
    	return false
    end
	-- 标题
	local name = self.obj:getProperty("name")
	Dprint('ActivityWeekView:initView name ', name)
	if name then
		self:setTitleName(name)
	end

	-- 广告图
	local spr = nil
	local sf = self.obj:getAdFrame()
	if sf ~= nil then
		spr = cc.Sprite:createWithSpriteFrame(sf)
	else
		spr = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
	end
	local nodesize = self.ui.m_picNode:getContentSize()
	local anchorY = CCCommonUtilsForLua:call("getPropById", actId, "anchorY")
	if anchorY == "" then
		anchorY = 0.5
	else
		anchorY = tonumber(anchorY)
		MyPrint("anchorY  ", anchorY)
		if (1 - anchorY) * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = 1 - nodesize.height * 0.5 / spr:getContentSize().height
		elseif anchorY * spr:getContentSize().height < nodesize.height * 0.5 then
			anchorY = nodesize.height * 0.5 / spr:getContentSize().height
		end
	end
	spr:setAnchorPoint(cc.p(0, anchorY))
	spr:setPositionY(nodesize.height * 0.5)

    self.clipNode = CCClipNode:call("create", nodesize.width, nodesize.height)
    local tnode = tolua.cast(self.clipNode, "cc.Node")
    tnode:setAnchorPoint(cc.p(0, 0))
    tnode:addChild(spr)

	self.ui.m_picNode:addChild(tnode)

	-- 页签
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab1, getLang("105847"))	--105847=活动介绍
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tab2, getLang("153765"))	--153765=活动内容

    if self.ui.m_yearNode and (CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")) then
    	local chunjie_1 = CCLoadSprite:createSprite("chunjie_bg_03.png")
    	if chunjie_1 and chunjie_1:getContentSize().width>10 then
    		local winHeight = cc.Director:getInstance():getIFWinSize().height
	    	local yearBgHeight = 0
	    	while yearBgHeight < winHeight do
	    		local yearBgCell = CCLoadSprite:createSprite("chunjie_bg_01.png")
	    		yearBgCell:setAnchorPoint(cc.p(0.5,1))
	    		yearBgCell:setPositionY(-yearBgHeight)
	    		yearBgHeight = yearBgHeight + yearBgCell:getContentSize().height
	    		self.ui.m_yearNode:addChild(yearBgCell)
	    	end

	    	chunjie_1:setAnchorPoint(cc.p(1,1))
	    	chunjie_1:setScale(2.0)
	    	chunjie_1:setFlipX(true)
	    	local chunjie_2 = CCLoadSprite:createSprite("chunjie_bg_03.png")
	    	chunjie_2:setAnchorPoint(cc.p(0,1))
	    	chunjie_2:setScale(2.0)
	    	local chunjie_3 = CCLoadSprite:createSprite("chunjie_bg_04.png")
	    	chunjie_3:setAnchorPoint(cc.p(1,1))
	    	chunjie_3:setScale(2.0)
	    	chunjie_3:setPositionX(320)

	    	local chunjie_4 = CCLoadSprite:createSprite("Recharge_zhuangshi3.png")
	    	chunjie_4:setAnchorPoint(cc.p(0.5,1))
	    	chunjie_4:setScale(4.0)
	    	chunjie_4:setOpacity(180)
	    	chunjie_4:setFlipY(true)
	    	chunjie_4:setColor(cc.c3b(255, 0, 0))

	    	local chunjie_5 = CCLoadSprite:createSprite("technology_11.png")
	    	chunjie_5:setAnchorPoint(cc.p(0.5,1))
	    	chunjie_5:setScaleX(3.0)
	    	chunjie_5:setScaleY(2.0)

	    	self.ui.m_yearNode:addChild(chunjie_1)
	    	self.ui.m_yearNode:addChild(chunjie_2)
	    	self.ui.m_yearNode:addChild(chunjie_3)
	    	self.ui.m_yearNode:addChild(chunjie_4)
	    	self.ui.m_yearNode:addChild(chunjie_5)
    	end
    end

    -- 活动介绍
	self.ui.m_nodeInfo:setVisible(false)
    local story = self.obj:getProperty("story")
	Dprint('ActivityWeekView:initView story', story)
	if story then
	    self.ui.m_instr:setString(getLang(story))

	    local viewSize = self.ui.m_nodeInfo:getContentSize()
	    self.ui.m_instr:setDimensions(viewSize.width, 0)

		local contentHeight = self.ui.m_instr:getContentSize().height;
		if contentHeight > viewSize.height then
			self.ui.m_instr:setVisible(false)

		    local contentText = cc.Label:createWithSystemFont(self.ui.m_instr:getString(), "Helvetica", 22, cc.size(viewSize.width,0))
		    contentText:setColor(self.ui.m_instr:getColor())
		    contentText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
		    contentText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
		    contentText:setAnchorPoint(cc.p(0.5, 0.5))

			local scrollView = cc.ScrollView:create()
		    scrollView:setViewSize(viewSize)
		    scrollView:setPosition(cc.p(0, 0))
		    scrollView:setAnchorPoint(cc.p(0.5, 0.5))
		    scrollView:setDirection(kCCScrollViewDirectionVertical)
		    scrollView:addChild(contentText)
		    self.ui.m_nodeInfo:addChild(scrollView)
		    scrollView:setContentSize(contentText:getContentSize())
		    scrollView:setContentOffset(cc.p(0, viewSize.height - contentText:getContentSize().height));
		end
	end

	-- 活动内容
	self.ui.m_tableView:setVisible(false)
	
	self:refresh()
end

-- 刷新奖励和宝箱
function ActivityWeekView:refresh(  )
	local items = self.controller:getActItems(self.actId)
    -- 宝箱
    local boxReward = self.obj:getProperty("boxReward")
    Dprint('ActivityWeekView:refresh boxReward ', boxReward, type(self.controller.v_allItems), #(self.controller.v_allItems))
    if boxReward and string.len(boxReward)>0 then
    	self.ui.m_nodeChest:setVisible(true)
    	self.ui.m_process:setString(getLang("176035", self.controller.v_boxRewardCur, self.controller.v_boxRewardTarget))
    else
    	self.ui.m_nodeChest:setVisible(false)
    end

	self.ui:setTableViewDataSource('m_tableView', items)
end

function ActivityWeekView:onClickBox(  )
	Dprint('ActivityWeekView:onClickBox')
	-- local state = 0
	-- if self.controller.v_boxRewardCur>=self.controller.v_boxRewardTarget then
	-- 	state = 1
	-- end
	-- local view = Drequire("game.activity.week.ActivityWeekBoxView"):create(self.obj:getProperty("boxReward"), state)
 --  	PopupViewController:call("addPopupView", view)
end

function ActivityWeekView:onClickTab1(  )
	Dprint('ActivityWeekView:onClickTab1')
	self:changeTab(1)
end

function ActivityWeekView:onClickTab2(  )
	Dprint('ActivityWeekView:onClickTab2')
	self:changeTab(2)
end

function ActivityWeekView:changeTab( index )
	if self.tabIndex==index then
		return
	end
	self.tabIndex = index

	self.ui.m_tab1:setEnabled(index ~= 1)
	self.ui.m_tab2:setEnabled(index ~= 2)

	self.ui.m_nodeInfo:setVisible(index == 1)
	self.ui.m_tableView:setVisible(index == 2)
end

function ActivityWeekView:onEnter()
	UIComponent:call("showPopupView", 0)
	self = tolua.cast(self, "PopupBaseView")
	self:call("setModelLayerPosition", self.ui.m_topLayer:getPosition())

	self:changeTab(2)

	local t = tolua.cast(self, "cc.Node")
	local function onRefresh( ref )
		Dprint("ActivityWeekView:onEnter  onRefresh")
		self:refresh()
	end
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "activity_week_refresh")
end

function ActivityWeekView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "activity_week_refresh")
end

return ActivityWeekView