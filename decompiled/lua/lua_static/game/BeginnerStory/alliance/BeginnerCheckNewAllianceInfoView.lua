

local BeginnerCheckNewAllianceInfoView = class("BeginnerCheckNewAllianceInfoView",
function()
    return PopupBaseView:create()
end
)

function BeginnerCheckNewAllianceInfoView:create(info)
	local view = BeginnerCheckNewAllianceInfoView.new()
    Drequire("game.BeginnerStory.alliance.BeginnerCheckNewAllianceInfoView_ui"):create(view, 0)
	if view:initView(info) then
		return view
	end
end

function BeginnerCheckNewAllianceInfoView:initView(info)

    self:setTitleName(getLang("115025"))

    self.ui.m_language:setString(getLang("115600"))
    self.ui.m_powerTxt:setString( CC_CMDITOA(info.totalForce) )
    self.ui.m_membersTxt:setString(string.format("%d/%d", info.currentNum, info.maxNum))
    self.ui.m_leaderTxt:setString( info.leader )

    local icon = info.getAllianceIcon
	local flag = AllianceFlagPar:call("create", icon)
	flag = tolua.cast(flag, "cc.Node")
	self.ui.m_allianceIcon:addChild(flag, 0, 444)

    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnComment, getLang("115026"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnMail, getLang("115027"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_addRoll, getLang("115020"))

    LuaScriptGuideController:getInstance():addUI("NewGuide_Alliance_Choose_INF_2", self.ui.m_addRoll)
    
    return true
end

function BeginnerCheckNewAllianceInfoView:onaddRoll()
    -- self:call("closeSelf")
    PopupViewController:call("removeAllPopupView")
    BeginnerStoryMgr:openAlliance()
end


return BeginnerCheckNewAllianceInfoView