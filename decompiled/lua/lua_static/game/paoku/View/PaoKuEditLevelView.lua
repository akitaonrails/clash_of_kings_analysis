local PaoKuEditLevelView = class('PaoKuEditLevelView', PopupBaseView)

function PaoKuEditLevelView:create(gameView, callback)
    local view = PaoKuEditLevelView.new()
    Drequire("game.paoku.View.PaoKuEditLevelView_ui"):create(view, 1)
    if view:initView(gameView, callback) then
        return view
    end
end

function PaoKuEditLevelView:initView(view, callback)
    self.m_view = view
    self.m_callback = callback
    registerTouchHandler(self)

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editBox:setText("")
    -- self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode:addChild(self.m_editBox)


    editSize = self.ui.m_editNode2:getContentSize()
    self.m_editBox2 = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox2:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    self.m_editBox2:setText("")
    -- self.m_editBox:setMaxLength(12)
    self.m_editBox2:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox2:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.ui.m_editNode2:addChild(self.m_editBox2)
    self.ui.m_editNode2:setZOrder(100)
    return true
end

function PaoKuEditLevelView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function PaoKuEditLevelView:onTouchMoved(x, y)
end

function PaoKuEditLevelView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function PaoKuEditLevelView:onClickBtnOK()
    local text = self.m_editBox:getText()
    if text == "" then
        self:call("closeSelf")
        return
    end
    local text2 = self.m_editBox2:getText()
    if self.m_callback then
        self.m_callback(text, text2)
    end
    self:call("closeSelf")
end

return PaoKuEditLevelView