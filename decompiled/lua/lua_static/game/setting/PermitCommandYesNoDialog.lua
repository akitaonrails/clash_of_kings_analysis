local PermitCommandYesNoDialog = class("PermitCommandYesNoDialog", function()
    return cc.Layer:create()
end
)
PermitCommandYesNoDialog.__index = PermitCommandYesNoDialog

------------------------------------------ PermitCommandYesNoDialog Start --------------------------------------------
function PermitCommandYesNoDialog:create(statementid, btnIndex)
    dump("PermitCommandYesNoDialog:create")
    local view = PermitCommandYesNoDialog.new()
    Drequire("game.setting.PermitCommandYesNoDialog_ui"):create(view, 0)
    if view:initView(statementid, btnIndex) == false then
        return nil
    end
    return view
end

function PermitCommandYesNoDialog:initView(statementid, btnIndex)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.m_statementid = statementid
    self.m_btnIndex = btnIndex

    self.ui.txt_content:setString(getLang("138515"))

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOk, getLang("138514")) -- 重新查看
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang("138559")) -- 确认取消

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    
    return true
end

function PermitCommandYesNoDialog:onEnter()
    dump("PermitCommandYesNoDialog:onEnter")
end

function PermitCommandYesNoDialog:onExit()
    dump("PermitCommandYesNoDialog:onExit")
end

function PermitCommandYesNoDialog:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBG, x, y) then
        self:keyPressedBtnOk()
    end
    return true
end

function PermitCommandYesNoDialog:onTouchMoved(x, y)
end

function PermitCommandYesNoDialog:onTouchEnded(x, y)
end

function PermitCommandYesNoDialog:keyPressedBtnOk(  )
    --打点
    self:removeFromParent()
end


function PermitCommandYesNoDialog:keyPressedBtnNo(  )
    CCSafeNotificationCenter:postNotification("Permit_select_back")
    self:removeFromParent()
end

return PermitCommandYesNoDialog