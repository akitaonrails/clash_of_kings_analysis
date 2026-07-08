
----------------------------
-- Author: Elex
-- Date: 2023-10-25 Wednesday
-- Description: 奖励界面
----------------------------
local DigTreasureRecordCell = class("DigTreasureRecordCell", cc.TableViewCell)

local DigTreasureRecordView = class("DigTreasureRecordView", function( )
	  return PopupBaseView:create()
end)

function DigTreasureRecordView:ctor()
	self.ctrl = require("game.activity.DigTreasure.DigTreasureController").getInstance()
end

function DigTreasureRecordView:create(data, ccb_ui)
	local view = DigTreasureRecordView.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.activity.DigTreasure.DigTreasureRecordView_ui"
	Drequire(ccb_ui):create(view, 0)

	if view:initNode() then return view end
end

function DigTreasureRecordView:initNode( )
    registerTouchHandler(self)	  
	if self.data and  self.data.title then
		self.ui.m_lbDesc:setString(self.data.title)
	end

	self.ui.m_title:setString(getLang("52666716"))
	self.ui.m_nodeList:removeAllChildren()
    self.m_scrollView = cc.ScrollView:create()
    self.viewSize = self.ui.m_nodeList:getContentSize()
    self.m_scrollView:setViewSize(self.viewSize)
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setClippingToBounds(true)
    self.m_scrollView:setBounceable(true)
    self.ui.m_nodeList:addChild(self.m_scrollView) 
	self.m_bigReward = {}
	self.m_reward = {}
	self.m_data = {}
	registerScriptObserver(self, self.refreshView, "MSG_GET_RECORD_BACK")  
	utils.requestServer("treasureDigging.rewardLog",{},nil,function(tbl)
        self.m_data = tbl
		
        CCSafeNotificationCenter:postNotification("MSG_GET_RECORD_BACK")
    end
    )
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

function DigTreasureRecordView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeList, x, y) then
		return true
	end
	return false
end

function DigTreasureRecordView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeList, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function DigTreasureRecordView:onClickCloseBtn( ... )
	PopupViewController:call("removePopupView", self)
end 

function DigTreasureRecordView:onClickOKBtn( ... )
	      PopupViewController:call("removePopupView", self)
end 

function DigTreasureRecordView:onEnter( ... )
	
	 
end

function DigTreasureRecordView:onExit( ... )
	 registerScriptObserver(self, 'MSG_GET_REWARD_BACK')
end

function DigTreasureRecordView:refreshView()
	if #self.m_data.bigReward == 0 and #self.m_data.reward == 0 then
		self.ui.m_tips:setString(getLang("138130"))
		return
	end
	local bigReward = self.m_data.bigReward
	local reward = self.m_data.reward
    local height = 40 * 2 + 40 + 90 * (#bigReward + #reward)
	local _height = height
	-- 大奖
	if #self.m_data.bigReward ~= 0 then
		_height = self:createReward(bigReward,"52666717",_height - 40)       -- 大奖
		-- 大奖图标
		local titleSp = CCLoadSprite:call("createSprite", "wabao_dajiang2.png")
		titleSp:setAnchorPoint(ccp(0, 1))
		self.m_scrollView:addChild(titleSp)
		titleSp:setPosition(-10,_height - 35)
		local label = CCLabelIF:call("create1", "大奖")
		label:call("setFontSize", 16)
		label:call("setColor",cc.c3b(251,235,187))
		label:setPosition(titleSp:getContentSize().width/2,titleSp:getContentSize().height/2 + 5)
		label:setAnchorPoint(ccp(0.5, 0.5))
		titleSp:addChild(label)
	end
	-- 普通奖励
	if self.m_data.reward ~= 0 then
		_height = _height - 40
		local des = #self.m_data.bigReward ~= 0 and "" or getLang("52666717")
		_height  = self:createReward(reward,des,_height - 30)		
		self.m_scrollView:setContentSize(CCSize(self.viewSize.width,height))
		self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
	end
	
end

function DigTreasureRecordView:createReward(list,labName,sizeHeight)
	-- title背景
	local titleSp = CCLoadSprite:call("createScale9Sprite", "Common666_BG_danse07-toumingdu70%.png")
	titleSp:setContentSize(cc.size(405, 38))
	titleSp:setAnchorPoint(ccp(0, 0))
	self.m_scrollView:addChild(titleSp)
	titleSp:setPosition(19,sizeHeight)
	-- 标题
	local label = CCLabelIF:call("create1", getLang(labName))
    label:call("setFontSize", 18)
    label:call("setColor",cc.c3b(184,172,132))
    label:setPosition(30,sizeHeight + 8)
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
		local item = DigTreasureRecordCell:create()
		if item then
			item:refreshCell(list[i])
			item:setAnchorPoint(0, 1)
			local idx = (index - 1) % count	
			--local x = offset_x + (idx) * (offset_width)
			--if idx== 0 then
				sizeHeight = sizeHeight - item:getContentSize().height + 5
			--end
			item:setPosition(15,sizeHeight)
			self.m_scrollView:addChild(item)
		end
	end
	return sizeHeight
end

---------------------------- DigTreasureRecordCell -----------------------

function DigTreasureRecordCell:create()
	local view = DigTreasureRecordCell.new()
	Drequire("game.activity.DigTreasure.DigTreasureRecordCell_ui"):create(view, 0)
	--view.orgPosy = view.ui.m_rwdNode:getPositionY()
	--view.orgScale = view:getScale()
	return view
end

function DigTreasureRecordCell:ctor()
end

function DigTreasureRecordCell:refreshCell(info, idx)
	self.ui.m_iconNode:removeAllChildren()
	if info then 
		local itemData = {}
		itemData.type = 0
		itemData.itemId = info.itemId
		itemData.desScale = 1
		itemData.num = 0
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconNode, 66, nil, nil, nil, true)
		--self.ui.m_numSpr:setVisible(false)
	end
	-- 数量
	self.ui.m_numLab:setString(info.num)
end

return DigTreasureRecordView