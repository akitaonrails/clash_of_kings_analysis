local AssociationEntryView = class("AssociationEntryView",
	function()
		return PopupBaseView:create()  
	end
)
AssociationEntryView.__index = AssociationEntryView

local associationManager = require("game.association.AssociationManager") 

function AssociationEntryView:create()
	local view = AssociationEntryView.new()
	if (view:initView()) then
		return view
	end
end

function AssociationEntryView:initView()
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)

		local proxy = cc.CCBProxy:create()
		local ccbUri = "AssociationViewEntry.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		self:addChild(node)
		self:updateView()

		local preh = self.m_viewBg:getContentSize().height
	    self:changeBGHeight(self.m_viewBg)
	    local dh = self.m_viewBg:getContentSize().height - preh
	    local winSize = getWinSize()
	    self:setContentSize(winSize)

	    self.m_description:setString(getLang("114090"))

	    if (CCCommonUtilsForLua:isIosAndroidPad()) then
	        dh = winSize.height - 2048
	        dh = dh / 2.4 
	    end
	    MyPrint("AssociationEntryView dh", dh)
	    if (dh >= 0) then
	        self.m_Listnode:setPositionY(self.m_Listnode:getPositionY() + dh/2 + 125)
	    end

	    for i = 1, 4 do
	    	local fire1 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
	    	self.m_fireNode1:addChild(fire1)

	    	local fire2 = ParticleController:call("createParticle", string.format("UiFire_%d", i))
	    	self.m_fireNode2:addChild(fire2)
	   	end

		return true
	end

	return false
end

function AssociationEntryView:updateView()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local associationPhone = playerInfo:getProperty("associationPhone")
	local associationEmail = playerInfo:getProperty("associationEmail")
	local rewardShow = associationManager.isRewardShow()
	self.m_phoneTipsLabel:setVisible(false)
	self.m_emailTipsLabel:setVisible(false)

	if (associationManager.isPhoneAssoOpen()) then
		if (associationPhone ~= "") then
			self.m_phoneBtn:setVisible(false)
			self.m_phoneBindBtn:setVisible(true)
			self.m_phoneLabel:setString(getLang("114061"))
		else
			self.m_phoneBtn:setVisible(true)
			self.m_phoneBindBtn:setVisible(false)
			self.m_phoneLabel:setString(getLang("114040"))
		end
		if rewardShow then
			local cost = associationManager.getRewardCost(1)
			self.m_phoneTipsLabel:setString(getLang("114091", tostring(cost)))
			self.m_phoneTipsLabel:setVisible(true)
		end
	else
		self.m_phoneBtn:setVisible(false)
		self.m_phoneBindBtn:setVisible(false)
	end

	if (associationManager.isEmailAssoOpen()) then
		if (associationEmail ~= "") then
			self.m_emailBtn:setVisible(false)
			self.m_emailBindBtn:setVisible(true)
			self.m_emailLabel:setString(getLang("114061"))
		else
			self.m_emailBtn:setVisible(true)
			self.m_emailBindBtn:setVisible(false)
			self.m_emailLabel:setString(getLang("114041"))
		end
		if rewardShow then
			local cost = associationManager.getRewardCost(2)
			self.m_emailTipsLabel:setString(getLang("114092", tostring(cost)))
			self.m_emailTipsLabel:setVisible(true)
		end
	else
		self.m_emailBtn:setVisible(false)
		self.m_emailBindBtn:setVisible(false)
	end
end

function AssociationEntryView:onPhoneBtnClick()
	local function callback() self:updateView() end
	local view = require("game.association.AssociationView"):create(1, callback)
	PopupViewController:addPopupView(view, false, false)
end

function AssociationEntryView:onPhoneBindBtnClick()
	local function callback() self:updateView() end
	local view = require("game.association.AssociationView"):create(1, callback)
	PopupViewController:addPopupView(view, false, false)
end

function AssociationEntryView:onEmailBtnClick()
	local function callback() self:updateView() end
	local view = require("game.association.AssociationView"):create(2, callback)
	PopupViewController:addPopupView(view, false, false)
end

function AssociationEntryView:onEmailBindBtnClick()
	local function callback() self:updateView() end
	local view = require("game.association.AssociationView"):create(2, callback)
	PopupViewController:addPopupView(view, false, false)
end

return AssociationEntryView