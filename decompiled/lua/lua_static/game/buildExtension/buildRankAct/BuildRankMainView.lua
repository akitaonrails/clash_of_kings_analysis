--@Description: 城建排行榜(建筑升级和扩建)
--@Author: HanXiaoQiang
--@Date: 2019-07-25 15:49:22
local BuildRankMainView = class("BuildRankMainView",
	function() 
		return PopupBaseView:create()
	end
)

local BuildRankCtl = require("game.buildExtension.buildRankAct.BuildRankController").getInstance()

function BuildRankMainView:create()
	local view = BuildRankMainView.new()
	Drequire("game.buildExtension.buildRankAct.BuildRankMainView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function BuildRankMainView:initView()
	if FunOpenController:isUnlock("fun_cityConstruction", true) == false then
		return false
	end
	CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - Cocos_iPhoneXBottomSpace))
		self.ui.m_listNode:setPositionY(self.ui.m_listNode:getPositionY() + Cocos_iPhoneXBottomSpace)
		self.ui.m_heroInfoNode:setPositionY(self.ui.m_heroInfoNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end
	self.isDataBack = false
	self:onClickMyCityBtn()
	return true
end

function BuildRankMainView:onEnter()
	self:setTitleName(getLang("195001"))
	local function callback1() self:updateUI() end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_BUILD_RANK_DATA")

	local function callback2() self:closeSelfView() end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "msg_close_BuildRankMainView")
end

function BuildRankMainView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_BUILD_RANK_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "msg_close_BuildRankMainView")
end

function BuildRankMainView:closeSelfView()
	PopupViewController:call("removePopupView", self)
end

function BuildRankMainView:onClickMyCityBtn()
	self.ui.m_myCityBtn:setEnabled(false)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(true)
	self.ui.m_heroInfoNode:setVisible(true)

	if self.isDataBack == false then
		BuildRankCtl:requestBuildRankData()
	end
end

function BuildRankMainView:onClickGlobalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myCityBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(false)
	self.ui.m_localRankBtn:setEnabled(true)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	self.ui.m_heroInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local params = {
		type = "building",
		viewType = 2,-- 全服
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

function BuildRankMainView:onClickLocalRankBtn()
	if self.isDataBack == false then 
		return
	end
	self.ui.m_myCityBtn:setEnabled(true)
	self.ui.m_globalRankBtn:setEnabled(true)
	self.ui.m_localRankBtn:setEnabled(false)

	self.ui.m_rankNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	self.ui.m_heroInfoNode:setVisible(false)

	local winSize = self.ui.m_rankNode:getContentSize()
	local params = {
		type = "building",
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

function BuildRankMainView:updateUI()
    self.isDataBack = true
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local power = playerInfo:getProperty("buildingPower")
    self.ui.m_totalHeroRecruitPoints:setString(getLang("195006",CC_CMDITOA(power)))
    
	local data = BuildRankCtl:getBuildRankData()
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

	local node = Drequire("game.buildExtension.buildRankAct.BuildRankMyCityNode"):create()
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



return BuildRankMainView