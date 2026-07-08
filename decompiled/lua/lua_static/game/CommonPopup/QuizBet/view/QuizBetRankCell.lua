
 -- 竞猜排行榜cell
 local QuizBetRankCell = class("QuizBetRankCell",
	function() 
		return cc.Layer:create()
	end
)

function QuizBetRankCell:create(idx)
	local view = QuizBetRankCell.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetRankCell_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function QuizBetRankCell:initView()
	return true
end

function QuizBetRankCell:onEnter( )

end

function QuizBetRankCell:onExit( )
	
end

function QuizBetRankCell:refreshCell(info, idx)
	-- dump(info, "QuizBetRankCell:refreshCell", 10)
	self.m_info = info
    self.m_index = idx

    self.ui.m_sprBG1:setVisible(true)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

    if(self.m_index==0) then
        self.ui.m_sprBG2:setVisible(true)
		self.ui.m_numspr1:setVisible(true)
    elseif(self.m_index==1) then
        self.ui.m_sprBG2:setVisible(true)
		self.ui.m_numspr2:setVisible(true)
    elseif(self.m_index==2) then
        self.ui.m_sprBG2:setVisible(true)
		self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setVisible(true)
		self.ui.m_numText:setString(CC_ITOA(self.m_index+1))
	end

    self:setInfo()
end

function QuizBetRankCell:setInfo()
	-- 背景条颜色
	self.ui.m_sprBG4:setVisible(false)

	-- 联盟盟名字
	self.ui.m_text2:setString(self.m_info.name or "")

	-- 联盟活跃度
	self.ui.m_text3:setString(self.m_info.score or "0")
end

return QuizBetRankCell