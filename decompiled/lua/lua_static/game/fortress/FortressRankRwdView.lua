--[[ 
	最强王国排名奖励
 ]]
require("game.fortress.FortressController")

FortressRankRwdView = class("FortressRankRwdView", function (  )
	return PopupBaseView:call("create")
end)

function FortressRankRwdView.create(  )
	local ret = FortressRankRwdView.new()
	if ret:initSelf() == false then
		ret = nil
	end
	return ret
end

function FortressRankRwdView:initSelf(  )
	-- 140041=排名奖励
	-- 108104=我的排名：{0}
	-- 150314=历史排行榜
	self:init(true, 0)
	self:setHDPanelFlag(true)

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "FortressRankRwdView"
	local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
    	MyPrint("node == nil !!!!!")
        return false
    end
    self:setContentSize(node:getContentSize())
    self:addChild(node)

    local winsize = cc.Director:getInstance():getIFWinSize()
    local dh = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	dh = winsize.height - 2048
		dh = dh / 2.4
    end
	self.m_bottomNode:setVisible(false)
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - dh)
	local offset = self.m_bottomNode:isVisible() and 0 or 80
    self.m_listNode:setPositionY(self.m_listNode:getPositionY() - dh - offset)
    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height + dh + offset))

    local totalH = winsize.height
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	totalH = winsize.height / 2.4
    end
    local height = 0
    while math.abs(height) < totalH do
    	local spr = CCLoadSprite:call("createSprite", "technology_09.png")
    	spr:setAnchorPoint(cc.p(0, 1))
    	spr:setPositionX(0)
    	spr:setPositionY(height)
    	self.m_bgNode:addChild(spr)
    	height = height - spr:getContentSize().height
    end
	
	local stageData = FortressController.getInstance():getCurStageData()
	if nil == stageData then
		return false
	end
	self:doSuitForIPhoneX()

	myRequire("game.CommonPopup.RankRewardWidget")
	local myRank = FortressController.getInstance():getMyCurRank()
	local arr = stageData:getRankRewardArr()
	local listdata = {}
	for i=1,#arr do
		local data = RankRewardWidgetData.new(arr[i]:getBottomRank(), arr[i]:getTopRank(), arr[i]:getRwdData())
		listdata[#listdata + 1] = data
	end

	local view = RankRewardWidget.create(self.m_listNode:getContentSize(), listdata)
	if nil ~= view then
		self.m_listNode:addChild(view)
	end

	CCCommonUtilsForLua:call("setButtonTitle", self.m_historyBtn, getLang("150314"))
	self.m_info2Label:setString(getLang("108104", ""))
	if myRank <= 0 then
		self.m_info3Label:setString("5,000+")
	else
		self.m_info3Label:setString(CC_CMDITOA(myRank))
	end
	
	self.m_info3Label:setPositionX(self.m_info2Label:getContentSize().width + self.m_info2Label:getPositionX() + 5)

	registerNodeEventHandler(self)

	return true
end

function FortressRankRwdView:onClickHistoryBtn(  )
	myRequire("game.fortress.FortressHistoryView")
	local view = FortressHistoryView.create()
	PopupViewController:call("addPopupInView", view)
end

-- 140041=排名奖励
function FortressRankRwdView:onEnter(  )
	self:call("setTitleName", getLang("140041"))
end

function FortressRankRwdView:onExit(  )
end

function FortressRankRwdView:doSuitForIPhoneX()
	if CCCommonUtilsForLua:call("checkBeIphoneX") and self.m_bottomNode:isVisible() then
		local space = Cocos_iPhoneXBottomSpace
		self.m_listNode:setPositionY(self.m_listNode:getPositionY() + space)
		self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height - space))

		self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() + space)
	end
end
