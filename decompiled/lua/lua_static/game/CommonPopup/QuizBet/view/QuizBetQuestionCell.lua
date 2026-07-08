-- 竞猜投注 cell
local QuizBetQuestionCell = class("QuizBetQuestionCell",
	function()
		return cc.Layer:create()
	end
)

function QuizBetQuestionCell:create(idx)
	local cell = QuizBetQuestionCell.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetQuestionCell_ui"):create(cell)
	cell:initView(idx)
	return cell
end

function QuizBetQuestionCell:initView(idx)
	self.qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()
	registerTouchHandler(self)
	self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self.canBet = false
end

function QuizBetQuestionCell:refreshCell(data, idx)
	self.idx = idx
	self.data = data
	self.choose = atoi(data.choose)
	self.canBet = data.canBet
	self.qbCtrl:updateBetCell(self, data, 1, self.canBet)
end

function QuizBetQuestionCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
	if self.canBet 
	and isTouchInside(self.ui.m_Touch1, x, y) then
		self.ui.m_nodePic1:setScale(0.95)
		self.ui.m_nodeSelected1:setScale(0.95)
        return true
	end
	
	if self.canBet 
	and isTouchInside(self.ui.m_Touch2, x, y) then
		self.ui.m_nodePic2:setScale(0.95)
		self.ui.m_nodeSelected2:setScale(0.95)
        return true
	end
	
    return false
end

function QuizBetQuestionCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function QuizBetQuestionCell:onTouchEnded(x, y)
	if self.canBet 
	and isTouchInside(self.ui.m_Touch1, x, y) then
		self.ui.m_nodePic1:setScale(1)
		self.ui.m_nodeSelected1:setScale(1)
	end
	
	if self.canBet
	and isTouchInside(self.ui.m_Touch2, x, y) then
		self.ui.m_nodePic2:setScale(1)
		self.ui.m_nodeSelected2:setScale(1)
	end

    if self.touchMoved then
        return
	end

	local tbl = {
		key = self.idx + 1,
		uuid = self.data.uuid,
		gambleId = self.data.gambleId,
	}
	if isTouchInsideVis(self.ui.m_Touch1, x, y) then
		tbl.choose = self.choose == 1 and -1 or 1
		gNotifierCenter:trigger("MsgQuizBetMainQuestionCellSelected", tbl)    
	elseif isTouchInsideVis(self.ui.m_Touch2, x, y) then
		tbl.choose = self.choose == 2 and -1 or 2
		gNotifierCenter:trigger("MsgQuizBetMainQuestionCellSelected", tbl) 
	end
end

function QuizBetQuestionCell:onEnter( ... )

end

function QuizBetQuestionCell:onExit( ... )

end

return QuizBetQuestionCell