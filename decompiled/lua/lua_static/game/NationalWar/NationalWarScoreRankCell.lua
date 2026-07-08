
 local NationalWarScoreRankCell = class("NationalWarScoreRankCell",
	function() 
		return cc.Layer:create()
	end
)

function NationalWarScoreRankCell:create(idx)
	local view = NationalWarScoreRankCell.new()
	Drequire("game.NationalWar.NationalWarScoreRankCell_ui"):create(view, 0)
	return view
end

function NationalWarScoreRankCell:refreshCell(info, idx)
	self.m_info = info
	self.ui.m_rankNode:setVisible(false)
	self.ui.m_noRankNode:setVisible(false)
	self.isAlliance = false
	if self.m_info.index == "-1" then 
		self.ui.m_noRankNode:setVisible(true)
		self.ui.m_noRankTxt:setString(getLang("150290"))
	   return
	end
	if self.m_info.dataType == 0 then
		self.ui.m_rankNode:setVisible(true)
		self.ui.m_rankLabel:setString(info.rank)
		self.ui.m_numLabel:setString(CC_CMDITOA(info.score))
		local str = getLang("108533") .. info.server
		self.ui.m_pNameLabel:setString(str)
		self.ui.m_headNode:removeAllChildren()
		local pic = "icon_nationalwarRankCup4.png"
		local head = CCLoadSprite:call("createSprite", pic)
		head:setScale(0.5)
		self.ui.m_headNode:addChild(head)
	else
		self.ui.m_noRankNode:setVisible(true)
		self.ui.m_noRankTxt:setString(getLang("221127"))
	end

end

function NationalWarScoreRankCell:onRewardButtonClick(pSender, event)
	if self.m_info.callback and self.m_info.rank then
		self.m_info.callback(tonumber(self.m_info.rank))
	end
end

return NationalWarScoreRankCell