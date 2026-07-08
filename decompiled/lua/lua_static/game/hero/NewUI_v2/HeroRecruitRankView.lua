local HeroRecruitRankView = class("HeroRecruitRankView",
	function() 
		return PopupBaseView:create()
	end
)

local HeroRecruitRankCtl = require("game.hero.NewUI_v2.HeroRecruitRankController").getInstance()

function HeroRecruitRankView:create()
	local view = HeroRecruitRankView.new()
	Drequire("game.hero.NewUI_v2.HeroRecruitRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function HeroRecruitRankView:initView()
	if FunOpenController:isUnlock("fun_godRecruit", true) == false then
		return false
	end
	CCLoadSprite:call("loadDynamicResourceByName", "hero_recruitrank_face")
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_heroInfoNode:setPositionY(self.ui.m_heroInfoNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end
	self.isDataBack = false
	self:onClickMyHeroBtn()
	return true
end

function HeroRecruitRankView:onEnter()
	self:setTitleName(getLang("660001"))
	local function callback1() self:updateUI() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_HERORECRUIT_RANK_DATA")

	local function callback2() self:closeSelfView() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_close_HeroRecruitRankView")
end

function HeroRecruitRankView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_HERORECRUIT_RANK_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_close_HeroRecruitRankView")
end

function HeroRecruitRankView:closeSelfView()
	PopupViewController:call("removePopupView", self)
end

function HeroRecruitRankView:onClickMyHeroBtn()
	self.ui.m_myHeroBtn:setEnabled(false)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(true)
	self.ui.m_heroInfoNode:setVisible(true)

	if self.isDataBack == false then
		HeroRecruitRankCtl:requestHeroRecruitRankData()
	end
end

function HeroRecruitRankView:onClickGlobalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myHeroBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(false)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	self.ui.m_heroInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local params = {
		type = "general",
		viewType = 2,-- 全服
		viewSize = winSize,
		pageSize = 200,
		selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	}
	local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
	local node = rankView:create(params)   
	node:setPhaseButtonVisible(true, "icon_recruitHistoryRank.png", HeroRecruitRankCtl.m_phase) 
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_rankNode:addChild(node)
end

function HeroRecruitRankView:onClickLocalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myHeroBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(false)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	self.ui.m_heroInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local params = {
		type = "general",
		viewType = 1,-- 单服
		viewSize = winSize,
		pageSize = 200,
		selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	}
	local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView")
	local node = rankView:create(params) 
	node:setPhaseButtonVisible(false)   
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_rankNode:addChild(node)
end

function HeroRecruitRankView:updateUI()
	self.isDataBack = true
	self.ui.m_totalHeroRecruitPoints:setString(getLang("660015") .. ":" .. CC_CMDITOA(HeroRecruitRankCtl.m_totalHeroReruitPoints))
	local data = HeroRecruitRankCtl:getHeroRecruitRankData()
	self.ui.m_rewardNode:removeAllChildren()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end

	self.ui.m_listNode:removeAllChildren()
	local scrollViewSize = self.ui.m_listNode:getContentSize()
	local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(scrollViewSize)
	scrollView:setDirection(kCCScrollViewDirectionVertical)
	self.ui.m_listNode:addChild(scrollView)

	local node = Drequire("game.hero.NewUI_v2.HeroRecruitInfoNode"):create()
	local scrollContentHeight = node:getContentSize().height
	scrollView:addChild(node)
	scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
	scrollView:setContentOffset(cc.p(0, scrollViewSize.height - scrollContentHeight))
	if scrollViewSize.height >= scrollContentHeight then
		scrollView:setTouchEnabled(false)
	else
		scrollView:setTouchEnabled(true)
	end
end

function HeroRecruitRankView:onClickHeroList()
	local lua_path = "game.hero.NewUI_v2.HeroListView"
	local view = Drequire(lua_path):create(1)
	PopupViewController:call("addPopupInView", view)
end

return HeroRecruitRankView