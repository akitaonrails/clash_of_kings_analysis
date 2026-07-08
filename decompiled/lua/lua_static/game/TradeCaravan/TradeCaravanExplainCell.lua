local TradeCaravanExplainCell = class("TradeCaravanExplainCell", function()
    return cc.Layer:create()
end)

function TradeCaravanExplainCell:create(info)
	local view = TradeCaravanExplainCell.new()
    Drequire("game.TradeCaravan.TradeCaravanExplainCell_ui"):create(view)
    view:initView(info)
	return view
end

function TradeCaravanExplainCell:ctor(info)
    
end

function TradeCaravanExplainCell:initView(info)
    self.m_info = info
    self.ui.m_lbTitle:setString(getLang(info[1]))
    self.ui.m_lbDes:setString(getLang(info[2]))
    self.ui.m_lbDes:setPositionY(20)
    local height = self.ui.m_lbDes:getContentSize().height
    local y = self.ui.m_lbDes:getPositionY()
    self.ui.m_lbTitle:setPositionY(y + height + 10)
    height = self.ui.m_lbTitle:getPositionY() + self.ui.m_lbTitle:getContentSize().height + 20
    self.m_size = CCSize(526, height)
end

function TradeCaravanExplainCell:getCellSize()
    return self.m_size
end

return TradeCaravanExplainCell