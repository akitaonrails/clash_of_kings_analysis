local PermitYesNoDialog = class("PermitYesNoDialog", function()
    return cc.Layer:create()
end
)
PermitYesNoDialog.__index = PermitYesNoDialog

------------------------------------------ PermitYesNoDialog Start --------------------------------------------
function PermitYesNoDialog.create()
    dump("PermitYesNoDialog:create")
	local view = PermitYesNoDialog.new()
    Drequire("game.setting.PermitYesNoDialog_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function PermitYesNoDialog:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.txt_content:setString(getLang("4001019"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("101274"))

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    return true
end

function PermitYesNoDialog:onEnter()
    dump("PermitYesNoDialog:onEnter")
end

function PermitYesNoDialog:onExit()
    dump("PermitYesNoDialog:onExit")
end

function PermitYesNoDialog:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBG, x, y) then
        self:removeFromParent()
    end
    return true
end

function PermitYesNoDialog:onTouchMoved(x, y)
end

function PermitYesNoDialog:onTouchEnded(x, y)
end

function PermitYesNoDialog:keyPressedBtnOk(  )
    cc.UserDefault:getInstance():setStringForKey("user_EU_commit", "")
    cc.UserDefault:getInstance():flush()
    GameController:call("quitGame")
end

return PermitYesNoDialog

