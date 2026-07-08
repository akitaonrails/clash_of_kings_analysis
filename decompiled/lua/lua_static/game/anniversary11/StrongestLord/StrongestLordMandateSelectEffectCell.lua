local StrongestLordMandateSelectEffectCell = class("StrongestLordMandateSelectEffectCell", function()
    return cc.Layer:create()
end)

function StrongestLordMandateSelectEffectCell:create()
	local view = StrongestLordMandateSelectEffectCell.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordMandateSelectEffectCell_ui"):create(view)
    view:initView()
	return view
end

function StrongestLordMandateSelectEffectCell:ctor()
    
end

function StrongestLordMandateSelectEffectCell:initView()
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()
end

function StrongestLordMandateSelectEffectCell:refreshCell(data, index)
    self.ui.m_lb1:setString(data.desc)
    self.ui.m_lb2:setString(data.curValue)
    self.ui.m_lb2:setPositionX(self.ui.m_lb1:getPositionX() + self.ui.m_lb1:getContentSize().width)
end

return StrongestLordMandateSelectEffectCell