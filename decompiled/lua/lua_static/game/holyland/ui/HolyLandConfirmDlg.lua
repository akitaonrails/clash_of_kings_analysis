local HolyLandConfirmDlg = class("HolyLandConfirmDlg", PopupBaseView)

function HolyLandConfirmDlg:create(content, data, confirmCB, cancelCB, title, yesText)
    local view = HolyLandConfirmDlg.new()
    Drequire("game.holyland.ui.HolyLandConfirmDlg_ui"):create(view, 1)
    view:initView(content, data, confirmCB, cancelCB, title, yesText, noText)
	return view
end

function HolyLandConfirmDlg:initView(content, data, confirmCB, cancelCB, title, yesText)
    self.ui.m_pTitleLabel:setString(title or "TIP")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pYesBtn, yesText or "Confirm")
    self.ui.m_pContentLabel:setString(content)
    if data.itemId then
        local itemInfo = ToolController:call("getToolInfoForLua", data.itemId)
        local count = itemInfo:call("getCNT")
        print("onAddCommissionClicked log 1 count=", count)
        local icon = itemInfo:getProperty("icon")..".png"
        print("onAddCommissionClicked log 2 icon=", icon)
        self.ui.m_pItemIcon:setSpriteFrame(icon)
        self.ui.m_pItemCountLabel:setString(tostring(count))
        self.ui.m_pType1Node:setVisible(true)
        self.ui.m_pType2Node:setVisible(false)
    else
        self.ui.m_pDecreaseCountLabel1:setString(tostring(data.count1))
        self.ui.m_pDecreaseCountLabel2:setString(tostring(data.count2))
        self.ui.m_pType1Node:setVisible(false)
        self.ui.m_pType2Node:setVisible(true)
    end
    self.confirmCB = confirmCB
    self.cancelCB = cancelCB
end

function HolyLandConfirmDlg:onConfirm()
    if self.confirmCB then
        self.confirmCB()
    end
    self:call("closeSelf")
end

function HolyLandConfirmDlg:onCancel()
    if self.cancelCB then
        self.cancelCB()
    end
    self:call("closeSelf")
end

return HolyLandConfirmDlg