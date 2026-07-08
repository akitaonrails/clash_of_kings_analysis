local GoldGroupBuyConfirmDialogCell = class("GoldGroupBuyConfirmDialogCell",
    function()
        return cc.Layer:create()
    end
)
GoldGroupBuyConfirmDialogCell.__index = GoldGroupBuyConfirmDialogCell
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
function GoldGroupBuyConfirmDialogCell:create(idx)
    local ret = GoldGroupBuyConfirmDialogCell.new()
    Drequire("game.activity.GoldGroupBuy.GoldGroupBuyConfirmDialogCell_ui"):create(ret)
    -- registerTouchHandler(ret)
    -- ret:setTouchEnabled(true)
    -- ret:setSwallowsTouches(false)

    return ret
end

function GoldGroupBuyConfirmDialogCell:refreshCell(info , idx)
	self.m_info = info
    self.m_idx = idx
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconNode, 50, self.ui.m_nameLabel) 

    self:refreshSelect()
end

function GoldGroupBuyConfirmDialogCell:refreshSelect()
    self.ui.m_yesSprite:setVisible(self.m_info.beSelect)
end

function GoldGroupBuyConfirmDialogCell:onSeletButtonClick()
    self.m_info.touchFuc(self, self.m_idx)
end
return GoldGroupBuyConfirmDialogCell



