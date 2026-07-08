-------------------------------------------- OnePurchaseCell Start --------------------------------------------
local OnePurchaseCell = class("OnePurchaseCell", function()
    return cc.Layer:create()
end)

function OnePurchaseCell:create(idx)
    local ret = OnePurchaseCell.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseCell_ui"):create(ret)
    return ret
end

function OnePurchaseCell:refreshCell(info , idx)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_openButton, getLang("176008"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_logButton, getLang("176009"))
    self.ui.m_btnLabel1_1:setString(getLang("176011"))
    self.ui.m_btnLabel2_1:setString(getLang("176011"))
    self.ui.m_btnLabel3_1:setString(getLang("176011"))
    self.ui.m_desLabel:setString(getLang("176005"))
    self.ui.m_closeSprite1:setVisible(false)
    self.ui.m_closeSprite2:setVisible(false)
    self.ui.m_closeSprite3:setVisible(false)
    dump(info , "OnePurchaseCell refreshCell")
end

function OnePurchaseCell:onEnter()
end

function OnePurchaseCell:onExit()
end

function OnePurchaseCell:onOpenButtonClick(  )
	
end

function OnePurchaseCell:onLogButtonClick(  )
    local tempView = Drequire("game.activity.OnePurchaseActivity.OnePurchaseRecord"):create()
    PopupViewController:addPopupView(tempView)
end
-------------------------------------------- OnePurchaseCell End --------------------------------------------

return OnePurchaseCell