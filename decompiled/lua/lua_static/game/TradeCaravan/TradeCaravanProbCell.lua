local TradeCaravanProbCell = class("TradeCaravanProbCell", function()
    return cc.Layer:create()
end)

function TradeCaravanProbCell:create()
	local view = TradeCaravanProbCell.new()
    Drequire("game.TradeCaravan.TradeCaravanProbCell_ui"):create(view)
    view:initView()
	return view
end

function TradeCaravanProbCell:ctor()
    
end

function TradeCaravanProbCell:initView()

end

function TradeCaravanProbCell:refreshCell(info, idx)
    self.m_info = info
    self.ui.m_lbRank:setString(idx + 1)
    for i=1,4 do
        local temp = info[i..""]
        self.ui["m_lb"..i]:setString("")
        if temp then
            self.ui["m_lb"..i]:setString(string.format("%.2f", temp * 100).."%")
            if temp == 1 then
                self.ui["m_lb"..i]:setTextColor(cc.c3b(236, 220, 170))
            else
                -- self.ui["m_lb"..i]:setTextColor(cc.c3b(147, 147, 147))
                self.ui["m_lb"..i]:setTextColor(cc.c3b(255, 255, 255))
            end
        end
    end
    self.ui.m_nodeBg:setVisible((idx+1) % 2 == 0)
end

return TradeCaravanProbCell