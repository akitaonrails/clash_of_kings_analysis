
----------------------------
-- Author: Elex
-- Date: 2023-10-25 Wednesday
-- Description: 奖励界面
----------------------------
local DigTreasureRewardView = class("DigTreasureRewardView", function( )
	  return PopupBaseView:create()
end)

function DigTreasureRewardView:ctor(data, ccb_ui)
	self.ctrl = require("game.activity.DigTreasure.DigTreasureController").getInstance()
end

function DigTreasureRewardView:create(data, ccb_ui)
	local view = DigTreasureRewardView.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.activity.DigTreasure.DigTreasureRewardView_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function DigTreasureRewardView:initNode( )
    registerTouchHandler(self)	  
	if self.data and  self.data.title then
		self.ui.m_lbDesc:setString(self.data.title)
	end

	self.ui.m_nodeList:removeAllChildren()
    self.m_scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_nodeList:getContentSize()
    self.m_scrollView:setViewSize(self.viewSize)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(self.m_scrollView) 
	self.ctrl:reqRewardData()
	self.ctrl.m_bigReward = {}
	self.ctrl.m_reward = {}
	-- -------------- 测试数据----------
	-- for i = 1, 4 do
	-- 	local data = {
	-- 		quiz = 1,
	-- 		type = 7,
	-- 		num = 500000,
	-- 		itemId = 212069
	-- 	}
	-- 	table.insert(self.ctrl.m_bigReward,data)		
	-- end
	-- for i = 1, 10 do
	-- 	local data = {
	-- 		quiz = 1,
	-- 		type = 7,
	-- 		num = 500000,
	-- 		itemId = 212069
	-- 	}
	-- 	table.insert(self.ctrl.m_reward,data)		
	-- end
	-- self:refreshView()
	-- --------------------------
	return true
end

function DigTreasureRewardView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeList, x, y) then
		return true
	end
	return false
end

function DigTreasureRewardView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeList, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function DigTreasureRewardView:onClickCloseBtn( ... )
	PopupViewController:call("removePopupView", self)
end 

function DigTreasureRewardView:onClickOKBtn( ... )
	      PopupViewController:call("removePopupView", self)
end 

function DigTreasureRewardView:onEnter( ... )
	registerScriptObserver(self, self.refreshView, 'MSG_GET_REWARD_BACK')   
end

function DigTreasureRewardView:onExit( ... )
	 registerScriptObserver(self, 'MSG_GET_REWARD_BACK')
end

function DigTreasureRewardView:refreshView()
	local bigReward = self.ctrl.m_bigReward
	local reward = self.ctrl.m_reward
    local height = 600
	local _height = height
	_height = self:createReward(bigReward,"52666710",_height-40)   -- 大奖
	_height  = self:createReward(reward,"52666704",_height - 30)		-- 普通奖励
    self.m_scrollView:setContentSize(CCSize(self.viewSize.width,height))
    self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
end

function DigTreasureRewardView:createReward(list,labName,sizeHeight)
	-- title背景
	local titleSp = CCLoadSprite:call("createScale9Sprite", "Common666_BG_danse07-toumingdu70%.png")
	titleSp:setContentSize(cc.size(438, 38))
	titleSp:setAnchorPoint(ccp(0, 0))
	self.m_scrollView:addChild(titleSp)
	titleSp:setPosition(5,sizeHeight)
	-- 标题
	local label = CCLabelIF:call("create1", getLang(labName))
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(184,172,132))
    label:setPosition(10,sizeHeight + 8)
	label:setAnchorPoint(ccp(0, 0))
	self.m_scrollView:addChild(label)
	-- 奖励
	local count = 4
	local offset_x = 20
	local viewWidth = self.ui.m_nodeList:getContentSize().width - offset_x*2 - 86*1.5 + offset_x/2
	local offset_width = viewWidth/(count-1)
	sizeHeight = sizeHeight - 15 -- title跟奖励的 y 距离
	local len = #list
	for index = 1, len do
		local i = len - index + 1
		local item = Drequire("game.activity.DigTreasure.DigTreasureRewardCell"):create()
		if item then
			item:refreshCell(list[i])
			item:setAnchorPoint(0, 1)
			local idx = (index - 1) % count	
			local x = offset_x + (idx) * (offset_width)
			if idx== 0 then
				sizeHeight = sizeHeight - item:getContentSize().height - titleSp:getContentSize().height
			end
			item:setPosition(x,sizeHeight)
			self.m_scrollView:addChild(item)
		end
	end
	return sizeHeight
end
return DigTreasureRewardView