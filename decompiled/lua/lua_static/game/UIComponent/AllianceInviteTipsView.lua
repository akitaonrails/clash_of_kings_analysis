--[[
	AllianceInviteTipsView
	联盟邀请界面
]]

local AllianceInviteTipsController = require("game.UIComponent.AllianceInviteTipsController").getInstance()
local AllianceInviteTipsView = class("AllianceInviteTipsView",
    function()
		return cc.Layer:create() 
	end
)

function AllianceInviteTipsView:create(mailID, allianceName)
	local view = AllianceInviteTipsView.new()
	Drequire("game.UIComponent.AllianceInviteTipsView_ui"):create(view, 0)
	if view ~= nil and view:initView(mailID) then
        return view
	end
end

function AllianceInviteTipsView:initView(mailID, allianceName)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("115020")) --115020=加入
	self:refreshView(mailID, allianceName)
	return true
end

function AllianceInviteTipsView:refreshView(mailID, allianceName)
	self.m_mailID = mailID
	self.m_allianceName = allianceName
	if self.m_mailID then
		self.ui.m_inviteLabel:setString(getLang("114017", self.m_allianceName or "")) --114017=您收到了一份来自联盟“{0}”的邀请，您可以查看他们的联盟信息并决定是否加入他们！
		self:setVisible(true)
	else
		self:setVisible(false)
	end
end

function AllianceInviteTipsView:onOKBtnClick()
	AllianceManager:call("getInstance"):call("acceptInvite", self.m_mailID)
	AllianceInviteTipsController.getInstance():setCurrentInvite()
	self:setVisible(false)
end

function AllianceInviteTipsView:onCloseButtonClick()
	AllianceManager:call("getInstance"):call("refuseInvite", self.m_mailID)
	AllianceInviteTipsController.getInstance():setCurrentInvite()
	self:setVisible(false)
end

return AllianceInviteTipsView