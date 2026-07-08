--[[
	AllianceInviteTipsController
	联盟邀请Controller
]]
local _instance = nil
local AllianceInviteTipsController = class("AllianceInviteTipsController")
AllianceInviteTipsController.__index = AllianceInviteTipsController


function AllianceInviteTipsController.getInstance()
    if not _instance then
        _instance = AllianceInviteTipsController.new()
    end

    return _instance
end

function AllianceInviteTipsController:purge()
	if _instance then
		_instance = nil 
	end
end

function AllianceInviteTipsController:ctor()
    return self
end

function AllianceInviteTipsController:setCurrentInvite(mailID, allianceName)
	self.m_curInviteMailID = mailID
	self.m_curAllianceName = allianceName
end

function AllianceInviteTipsController:updateInviteTips()
	local uiComponent = UIComponent:call("getInstance")
	local allianceInviteNode = uiComponent:getProperty("m_allianceInviteNode")
	if allianceInviteNode then
		local view = allianceInviteNode:getChildByTag(UIComponent_Alliance_Invite_Tag)
		if view then
			if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN and self.m_curInviteMailID then
				view:refreshView(self.m_curInviteMailID, self.m_curAllianceName)
			else
				view:setVisible(false)
			end
		end
	end
end

return AllianceInviteTipsController