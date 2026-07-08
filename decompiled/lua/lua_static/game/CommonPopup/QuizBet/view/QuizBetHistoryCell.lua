-- 竞猜投注历史 cell
local QuizBetHistoryCell = class("QuizBetHistoryCell",
	function()
		return cc.Layer:create()
	end
)

function QuizBetHistoryCell:create(idx)
	local cell = QuizBetHistoryCell.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetHistoryCell_ui"):create(cell)
	cell:initView(idx)
	return cell
end

function QuizBetHistoryCell:initView(idx)
	self.qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function QuizBetHistoryCell:refreshCell( data, idx )
    self.data = data
    self.type = atoi(self.data.type)
    self.ui.m_node1:setVisible(self.type == 1)
    self.ui.m_node2:setVisible(self.type == 2)
    self.ui.m_node3:setVisible(self.type == 3)

    if self.type == 1 then
        self.ui.m_lblResultTime:setString(self.data.time)
        self.ui.m_sprResult1:setVisible(self.data.getReward)
        self.ui.m_sprResult2:setVisible(not self.data.getReward)
		self.ui.m_lblResultDes:setString(self.data.des)
        self.ui.m_arrowSp1:setRotation(self.data.open and 90 or 0)
    elseif self.type == 2 then
		self.ui.m_labelTitle2:setString(self.data.des)
		self.ui.m_lblItemNum:setString(CC_CMDITOA(self.data.num))
		self.qbCtrl:setItemIcon(self.ui.m_sprCoin, 40)
    elseif self.type == 3 then
		self.qbCtrl:updateBetCell(self, data.data, 2, false)
    end
end

function QuizBetHistoryCell:onEnter( ... )

end

function QuizBetHistoryCell:onExit( ... )

end

return QuizBetHistoryCell