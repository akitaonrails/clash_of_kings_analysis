local KingReturnActAlertView = class("KingReturnActAlertView",
	function ( )
		return PopupBaseView:create()
	end)

KingReturnActAlertView.__index = KingReturnActAlertView

function KingReturnActAlertView:ctor ()
	self.ctl = ToNewServerController.getInstance()
end

--_type  1:留在老服 2:前往新服已经绑定  3:前往新服未绑定
function KingReturnActAlertView:create(_type)
	local view = KingReturnActAlertView.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnActAlertView_ui"):create(view)
	if view:initView( _type ) then
		return view
	end
end

function KingReturnActAlertView:initView( _type )
	if _type == nil then return false end
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("105260"))
	if _type == 1 then
		local dialogNum = "4249649" --=留在本服，开启活动?
		self.ui.m_tips1:setString(getLang(dialogNum))
		self.ui.m_btn2:setVisible(false)
		self.choice = 1
	elseif _type == 2 then
		local dialogNum = "4249648" --前往新服，开启活动?
		self.ui.m_tips1:setString(getLang(dialogNum))

		self.ui.m_btn2:setVisible(false)
		self.choice = 2
	elseif _type == 3 then
		local dialogNum1 = "4249648" --前往新服，开启活动吗?
		local dialogNum2 = "4249650" -- 绑定吗？
		self.ui.m_tips1:setString(getLang(dialogNum1))
		self.ui.m_tips2:setString(getLang(dialogNum2))		
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2,getLang("4249646"))
		self.ui.m_btn1:setPositionX(-120)
		self.choice = 2
	end
	self.ui.m_Title:setString(getLang('4249614'))
	return true

end

function KingReturnActAlertView:onClickBack()
	self:call("closeSelf")
end

function KingReturnActAlertView:onClickAct()
	self.ctl:choose(self.choice)
	PopupViewController:call("removeAllPopupView")
end

function KingReturnActAlertView:onClickBind()
	--SetAccountView::create()
	-- self:call("closeSelf")
	PopupViewController:call("removeAllPopupView")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenSetAccountView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

return KingReturnActAlertView