local PVEBuyItemCell = class("PVEBuyItemCell",
    function()
        return cc.Layer:create()
    end
)

function PVEBuyItemCell:create()
    local ret = PVEBuyItemCell.new()
    Drequire("game.PVE2023.PveBag.PVEBuyItemCell_ui"):create(ret)
    return ret
end

function PVEBuyItemCell:refreshCell(info, idx)
    self.m_itemId = info.itemId

    local name = CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_itemId, "name")
    local des = CCCommonUtilsForLua:getPropByIdGroup("goods", self.m_itemId, "description")

    local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(self.m_itemId))
    local cnt = toolInfo:call("getCNT")

    self.ui.m_nameLabel:setString(getLang(name))
    self.ui.m_desLabel:setString(getLang(des))
    self.ui.m_numLabel:setString(tostring(cnt))
    CCCommonUtilsForLua:createGoodsIcon(self.m_itemId, self.ui.m_picNode, cc.size(92, 92))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("9711856"))
end

function PVEBuyItemCell:onClickConfirm()
    local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create(self.m_itemId)
    PopupViewController:call("addPopupView", view)
end

function PVEBuyItemCell:onEnter()

end

function PVEBuyItemCell:onExit()
    
end

return PVEBuyItemCell
