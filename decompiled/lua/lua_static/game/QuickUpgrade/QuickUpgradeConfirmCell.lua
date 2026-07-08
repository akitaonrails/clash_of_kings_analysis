local QuickUpgradeConfirmCell = class("QuickUpgradeConfirmCell",
    function()
        return cc.Layer:create()
    end
)

QuickUpgradeConfirmCell.__index = QuickUpgradeConfirmCell

function QuickUpgradeConfirmCell:create(idx)
    local ret = QuickUpgradeConfirmCell.new()
    Drequire("game.QuickUpgrade.QuickUpgradeConfirmCell_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)

    return ret
end

function QuickUpgradeConfirmCell:refreshCell(data , idx)    
	self.ui.m_title:setString(data.UpgradeName)
    self.ui.m_value:setString(getLang(175774, data.ToLevel))
    CCLoadSprite:doResourceByCommonIndex(5, true)
    self.ui.m_icon:setSpriteFrame(CCLoadSprite:call("getSF", data.Icon))
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon, 60, true)


end

return QuickUpgradeConfirmCell