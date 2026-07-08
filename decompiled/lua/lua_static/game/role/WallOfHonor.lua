WallOfHonor = class("WallOfHonor",
	function()
		return PopupBaseView:create() 
	end
)
WallOfHonor.__index = WallOfHonor

local instance

function WallOfHonor:create(openType)
	instance = WallOfHonor.new()
	if (instance:initView(openType)) then
		return instance
	end
end

function WallOfHonor:initView(openType)
	if (self:init(true, 0)) then
		openType = openType or 0

		self:setHDPanelFlag(true)
		local proxy = cc.CCBProxy:create()
		local ccbUri = "AchievementNewView_v2.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

		local size = node:getContentSize()
		self:setContentSize(size)

		local extH = self:call("getExtendHeight")
		local tbg = CCLoadSprite:call("loadResource", "technology_09.png")
		local tbatchNode = CCSpriteBatchNode:createWithTexture(tbg:getTexture())
		local winSize = getWinSize()
		local height = winSize.height
		local width = winSize.width
		local curHeight = -height / 2.0

		while (curHeight < height) do
			local bg = CCLoadSprite:call("createSprite", "technology_09.png")
			bg:setAnchorPoint(ccp(0, 1))
			bg:setPosition(ccp(-width / 2.0, curHeight))

			if (CCCommonUtilsForLua:isIosAndroidPad()) then
				bg:setScaleX(1536 / 640)
			end

			curHeight = curHeight + bg:getContentSize().height
			bg:runAction(cc.FadeIn:create(0.5))
			tbatchNode:addChild(bg)
		end

		self.m_viewNode:addChild(tbatchNode)
		self.m_viewNode:setPositionY(self.m_viewNode:getPositionY() - extH)

		CCCommonUtilsForLua:setButtonTitle(self.m_achieveBtn, getLang("137401"))
		CCCommonUtilsForLua:setButtonTitle(self.m_medalBtn, getLang("137402"))
		self.m_achieveBtn:setEnabled(openType ~= 0)
		self.m_medalBtn:setEnabled(openType == 0)

		local AchieveNodeView = Drequire("game.role.AchievementView")
		self.m_achieveNodeView = AchieveNodeView:create()
		self.m_achieveNodeView:setPosition(ccp(-320, 250))
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_achieveNodeView:setPosition(ccp(0, 0))
		end

		local MedalNewNode = Drequire("game.role.MedalView")
		self.m_medalNodeView = MedalNewNode:create(0)
		self.m_medalNodeView:setPosition(ccp(-320, 250))
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			self.m_medalNodeView:setPosition(ccp(-768, 1035))
		end

		self.m_achieveNode:addChild(self.m_medalNodeView)
		self.m_achieveNode:addChild(self.m_achieveNodeView)

		self.m_medalNodeView:setVisible(openType ~= 0)
		self.m_achieveNodeView:setVisible(openType == 0)

		return true
	end
	return false
end

function WallOfHonor:onSelectBtnClick(pObj, pEvent)
	MyPrint("pObj, pEvent", pObj, pEvent)
	--self.m_medalNodeView.m_tableView:getContainer():stopAllActions()
	MyPrint("m_achieveBtn clicked")
	self.m_achieveBtn:setEnabled(false)
	self.m_medalBtn:setEnabled(true)

	self.m_achieveNodeView:setVisible(not self.m_achieveBtn:isEnabled())
	self.m_medalNodeView:setVisible(not self.m_medalBtn:isEnabled())
end

function WallOfHonor:onSelectBtnClick1(pObj, pEvent)
	MyPrint("pObj1, pEvent1", pObj, pEvent)
	--self.m_achieveNodeView.m_tableView:getContainer():stopAllActions()
	MyPrint("m_medalBtn clicked")
	self.m_achieveBtn:setEnabled(true)
	self.m_medalBtn:setEnabled(false)

	self.m_achieveNodeView:setVisible(not self.m_achieveBtn:isEnabled())
	self.m_medalNodeView:setVisible(not self.m_medalBtn:isEnabled())
end


function WallOfHonor:onEnter()
	UIComponent:call("getInstance"):call("showPopupView", 9)
	self:call("setTitleName", getLang("137400"))
end

function WallOfHonor:onExit()
	local node = UIComponent:call("getInstance"):getProperty("m_googlePlayNode")
	node:setVisible(false)
end

function WallOfHonor:onCleanup()
	instance = nil
end

function WallOfHonor:getInstance()
	return instance
end

return WallOfHonor