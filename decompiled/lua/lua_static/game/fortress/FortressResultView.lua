--远征结算界面
local FortressResultView = class("FortressResultView", function( ) return PopupBaseView:create() end)

function FortressResultView:ctor(actId)
	CCLoadSprite:call("loadDynamicResourceByName", "fortress_face")
	Drequire("game.fortress.FortressResultView_ui"):create(self, 0)
	self.controller = require("game.fortress.FortressController").getInstance()
	self.actId = actId
end

function FortressResultView.create(actId)
	local view = FortressResultView.new(actId)
	view:initNode()
	return view
end

function FortressResultView:initNode( )
	self.controller:reqResultData(self.actId)

	local listViewSize = self.ui.m_nodeList:getContentSize()
	self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(listViewSize)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setClippingToBounds(true)
    self.scrollView:setBounceable(true)
	self.ui.m_nodeList:addChild(self.scrollView)

    self.nodeRoot = cc.Node:create()
	self.scrollView:addChild(self.nodeRoot)
end

function FortressResultView:refreshUI()
	self.nodeRoot:removeAllChildren()
	local height = 0
	if table.isNilOrEmpty(self.controller.rankData) == false then
		for index = #self.controller.rankData, 1, -1 do
			local node = Drequire("game.fortress.FortressResultRankCell"):create()
			node:refreshCell(self.controller.rankData[index], index)
			node:setPositionY(height)
			height = height + node:getHeight()
			self.nodeRoot:addChild(node)
		end
	
		-- 标题
		local sprTitle = CCLoadSprite:createSprite("fortress_5.png")
		sprTitle:setPositionY(height)
		sprTitle:setAnchorPoint(ccp(0, 0))
		self.nodeRoot:addChild(sprTitle)

		local labelTitle = cc.Label:createWithSystemFont(getLang("52022012"), "Helvetica", 22, cc.size(0.0,0))
		labelTitle:setColor(cc.c3b(234, 183, 111))
		labelTitle:setPosition(cc.p(320, height + 37))
		labelTitle:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        labelTitle:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
		self.nodeRoot:addChild(labelTitle)

		height = height + sprTitle:getContentSize().height - 10
	end

	-- 国家
	for index = #self.controller.countryData, 1, -1 do
		local node = Drequire("game.fortress.FortressActKingdomNode"):create()
		node:refreshCell(self.controller.countryData[index], index)
		height = height + node:getHeight()
		node:setPositionY(height)
		self.nodeRoot:addChild(node)
	end

	local listViewSize = self.ui.m_nodeList:getContentSize()
	self.scrollView:setContentSize(cc.size(listViewSize.width, height))
	self.scrollView:setContentOffset(cc.p(0, listViewSize.height - height))

	--宝箱领取状态
	local winIndex = self.controller.isSelfWin and 1 or 2
	self.ui.m_nodeBox1:setVisible( winIndex == 1)
	self.ui.m_nodeBox2:setVisible( winIndex == 2)
	local dailogID = self.controller.iResultReward and "164236" or "164234"
	self.ui["m_lbBox"..winIndex]:setString(getLang(dailogID))
end 

function FortressResultView:getRewardBack(tag)
	local data = GlobalData:call("getCachedRewardData", self.touchRewardId )
	if data then
		local rwdData = arrayToLuaTable(data)
		if next(rwdData) ~= nil then
			Drequire("game.CommonPopup.RewardShowAndGetView")
			local view =  RewardShowAndGetView.create(rwdData, getLang("102139"))
			if view then
				PopupViewController:call("addPopupView", view)              
			end
		end
	else
		 ---请求数据
		 GlobalData:call("requestRewardData", self.touchRewardId)
	end
end

function FortressResultView:onClickBox(pSender, event )
	local tag = pSender:getTag()
	if tag < 1 or tag >2 then return end
	---奖励展示
	self.touchRewardId = self.controller.rewardIds[tag]
	self:getRewardBack()
end 

function FortressResultView:onClickBtnDetail()
	local view = Drequire('game.fortress.FortressScoreDialog').create()
	PopupViewController:addPopupView(view)
end

function FortressResultView:onClickBoxGet(pSender, event )
	local tag = pSender:getTag()
	if tag < 1 or tag > 2 then return end
	self.ui["m_btnGetBox"..tag]:setEnabled(fasle)
	self.controller:reqGetReward(-2)
end 

function FortressResultView:onEnter( ... )
	self:setTitleName(getLang("170947"))	--170947=最强王国
	registerScriptObserver(self, self.refreshUI, "FortressResultView_refresh") 
    registerScriptObserver(self, self.getRewardBack, MSG_GET_REWARD_DETAIL_BACK)
end

function FortressResultView:onExit( ... )
	unregisterScriptObserver(self, "FortressResultView_refresh")
	unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

return FortressResultView