local TradeCaravanRewardCell = class("TradeCaravanRewardCell", function()
    return cc.Layer:create()
end)

function TradeCaravanRewardCell:create()
	local view = TradeCaravanRewardCell.new()
    Drequire("game.TradeCaravan.TradeCaravanRewardCell_ui"):create(view)
    view:initView()
	return view
end

function TradeCaravanRewardCell:ctor()
    
end

function TradeCaravanRewardCell:onEnter()
    
end

function TradeCaravanRewardCell:onExit()
    
end

function TradeCaravanRewardCell:initView()

end

function TradeCaravanRewardCell:refreshCell(info, index, sizeData)
    self.m_info = info
    self.ui.m_itemNode:removeAllChildren() 
    self.ui.m_nodeMask:setVisible(info.num == 0)
    if info.num > 0 then
        info.item.value.num = info.num
    end
    LibaoCommonFunc.createRewardItemInfo(info.item, self.ui.m_itemNode, 90, nil, self.ui.m_lbNum, nil, true)

    if sizeData then
        self:setScale(sizeData.cellScale)
    end
end

return TradeCaravanRewardCell