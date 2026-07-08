

Drequire("game.QuickUpgrade.QuickUpgradeController")

local QuickUpgradeConfirmView = class("QuickUpgradeConfirmView",
    function()
        return PopupBaseView:create()
    end
)
QuickUpgradeConfirmView.__index = QuickUpgradeConfirmView


function QuickUpgradeConfirmView:create(itemID, itemType)
    local view = QuickUpgradeConfirmView.new()
    Drequire("game.QuickUpgrade.QuickUpgradeConfirmView_ui"):create(view, 0)
    if view:initView(itemID, itemType) then
        return view
    end
end

function QuickUpgradeConfirmView:initView(itemID, itemType)
    self:registerTouchFuncs()

    local upgradeData = QuickUpgradeController.getInstance():GetUpgradeDataByItemID(itemID, itemType)
    self.ui:setTableViewDataSource("m_upgradeList", upgradeData)
    self.m_itemID = itemID
    --self.ui.m_description:setString(getLang("165009"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_cancelButton, getLang("108532"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_confirmButton, getLang("175776"))
    self.ui.m_title:setString(getLang("102104"))
    self.ui.m_title2:setString(getLang("175775"))
    return true
end

function QuickUpgradeConfirmView:onCancelButtonClick()
    PopupViewController:call("removePopupView", self)
end

function QuickUpgradeConfirmView:onConfirmButtonClick()
    local errorBuildingName = QuickUpgradeController.getInstance():CheckBuildingCanUpgrade(self.m_itemID)
    if errorBuildingName ~= "" then
        YesNoDialog:call("showYesDialog", getLang("175779", errorBuildingName))
        return
    end
    ToolController:call("useTool", self.m_itemID, 1, true)
    PopupViewController:call("removePopupView", self)
end


function QuickUpgradeConfirmView:onTouchBegan(x, y)
    self.startPoint = ccp(x, y)
    return true
end

function QuickUpgradeConfirmView:onTouchEnded(x, y)
    if ccpDistance(self.startPoint, ccp(x, y)) > 30 then return end

    if not isTouchInside(self.ui.m_clickArea, x, y) then
        PopupViewController:call("removePopupView", self)
    end
end

return QuickUpgradeConfirmView
