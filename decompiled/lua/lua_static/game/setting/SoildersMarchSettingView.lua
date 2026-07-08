local SoildersMarchSettingView = class("SoildersMarchSettingView", PopupBaseView)

function SoildersMarchSettingView:create()
    local view = SoildersMarchSettingView.new()
    Drequire("game.setting.SoildersMarchSettingView_ui"):create(view, 1)
    if view:initView() then return view end
end

function SoildersMarchSettingView:ctor()
    self.ctrl = require("game.setting.SoildersMarchSettingController").getInstance()
    self.level = self.ctrl.level
    self.percent = self.ctrl.percent
    self.lvOrder = self.ctrl.lvOrder
    self.typeOrder = self.ctrl.typeOrder
    self.numOrder = self.ctrl.numOrder
end

function SoildersMarchSettingView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
	end

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self.level = math.floor(atoi(self.lvEditBox:getText()))
            if self.level > 13 then self.level = 13 end
            if self.level < 0 then self.level = 0 end
            self.lvEditBox:setText(tostring(self.level))
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用   
        end
    end

    self.lvEditBox = self:createEditBox(self.ui.m_lvNode, tostring(self.level), editCB)
    
    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被调用
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self.percent = math.floor(atoi(self.percentEditBox:getText()))
            if self.percent > 100 then self.percent = 100 end
            if self.percent < 1 then self.percent = 1 end
            self.percentEditBox:setText(tostring(self.percent))
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
        end
    end
    
    self.percentEditBox = self:createEditBox(self.ui.m_percentNode, tostring(self.percent), editCB)

    self.ui.m_sp1:setRotation(self.lvOrder and -90 or 90)
    self.ui.m_sp2:setRotation(self.typeOrder and -90 or 90)
    self.ui.m_sp3:setRotation(self.numOrder and -90 or 90)

    return true
end

function SoildersMarchSettingView:createEditBox(node, placeHolder, editCB)
    local size = node:getContentSize()
    local sprite9 = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
    local editBox = CCEditBox:create(size, sprite9)
    editBox:setAnchorPoint(ccp(0, 0))
    editBox:setFontSize(14)
    editBox:setPlaceHolder(placeHolder)
    editBox:setMaxLength(18)
    editBox:setFontColor(cc.c3b(255, 255, 255))
    editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    editBox:setPosition(ccp(0, 0))
    node:addChild(editBox)
    editBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
    return editBox
end

function SoildersMarchSettingView:onEnter()

end

function SoildersMarchSettingView:onExit()

end

function SoildersMarchSettingView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x ,y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function SoildersMarchSettingView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
end

function SoildersMarchSettingView:onClickLvOrder()
    self.lvOrder = not self.lvOrder
    self.ui.m_sp1:setRotation(self.lvOrder and -90 or 90)
end

function SoildersMarchSettingView:onClickTypeOrder()
    self.typeOrder = not self.typeOrder
    self.ui.m_sp2:setRotation(self.typeOrder and -90 or 90)
end

function SoildersMarchSettingView:onClickNumOrder()
    self.numOrder = not self.numOrder
    self.ui.m_sp3:setRotation(self.numOrder and -90 or 90)
end

function SoildersMarchSettingView:onClickSave()
    local data = 
    {
        level = self.level,
        percent = self.percent,
        lvOrder = self.lvOrder,
        typeOrder = self.typeOrder,
        numOrder = self.numOrder,
    }
    self.ctrl:save(data,true)
    PopupViewController:call("removePopupView", self)
end

return SoildersMarchSettingView