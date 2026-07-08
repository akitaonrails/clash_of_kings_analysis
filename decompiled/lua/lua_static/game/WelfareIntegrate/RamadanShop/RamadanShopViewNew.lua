local RamadanShopViewNew = class("RamadanShopView", Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopView"))

function RamadanShopViewNew:create(id, viewSize) 
    local view = RamadanShopViewNew.new()
    Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopViewNew_ui"):create(view,1,viewSize)
    if view:initView(viewSize) == false then
        return nil
    end
    return view
end
function RamadanShopViewNew:initView(actId)
    -- local size = self.ui.m_listTableView:getViewSize()
    -- self.ui.m_listTableView:setViewSize(cc.size(size.width, self.ui.m_nodeListTop:getPositionY() - 60))

    self.super.initView(self, actId)
    self:refreshSpine()
    self.ui.m_pNodeEffect:setVisible(false)
end

return RamadanShopViewNew