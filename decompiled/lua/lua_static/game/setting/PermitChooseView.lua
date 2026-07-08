local PermitChooseView = class("PermitChooseView", function()
    return cc.Layer:create()
end
)
PermitChooseView.__index = PermitChooseView


------------------------------------------ PermitChooseView Start --------------------------------------------
function PermitChooseView.create()
    dump("PermitChooseView:create")
	local view = PermitChooseView.new()
    Drequire("game.setting.PermitChooseView_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function PermitChooseView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_title2:setString(getLang("4001000"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1, getLang("4001001"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn2, getLang("4001002"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn3, getLang("4001003"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn4, getLang("4001004"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn5, getLang("4001005"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn6, getLang("4001006"))


    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    return true
end

function PermitChooseView:onEnter()
    dump("PermitChooseView:onEnter")
end

function PermitChooseView:onExit()
    dump("PermitChooseView:onExit")
end

function PermitChooseView:onTouchBegan(x, y)
    return true
    
end

function PermitChooseView:onTouchMoved(x, y)
end

function PermitChooseView:onTouchEnded(x, y)
end

function PermitChooseView:onBtn1Click(  )
    self:buttonClicked("AS")
end

function PermitChooseView:onBtn2Click(  )
    self:buttonClicked("NSA")
end

function PermitChooseView:onBtn3Click(  )
    self:buttonClicked("EU")
end

function PermitChooseView:onBtn4Click(  )
    self:buttonClicked("NOTEU")
end

function PermitChooseView:onBtn5Click(  )
    self:buttonClicked("AF")
end

function PermitChooseView:onBtn6Click(  )
    self:buttonClicked("OA")
end

function PermitChooseView:buttonClicked( buttonIndex )
    cc.UserDefault:getInstance():setStringForKey("user_choose_area", buttonIndex)
    if buttonIndex == "EU" and CCCommonUtilsForLua:isFunOpenByKey("GDRP_EU_limit_switch") then
        local view = Drequire("game.setting.PermitViewForEU"):create()
        PopupViewController:addPopupView(view)
    else
        cc.UserDefault:getInstance():flush()
        CCSafeNotificationCenter:call("postNotification", "user_choose_area")
    end
    self:removeFromParent()
end

return PermitChooseView

