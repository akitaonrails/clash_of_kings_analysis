-- 联盟锦标赛战报搜索cell
local ConferenceTournamentSearchReportCell = class("ConferenceTournamentSearchReportCell",
	function()
		return cc.Layer:create()
	end
)

function ConferenceTournamentSearchReportCell:create()
	local cell = ConferenceTournamentSearchReportCell.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentSearchReportCell_ui"):create(cell)
	if cell:initView() then
		return cell
	else
		return nil
	end
end

function ConferenceTournamentSearchReportCell:initView()
	registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
	return true
end

function ConferenceTournamentSearchReportCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.ui.m_desLabel:setString(self.data.name)
	self.ui.m_sprBG1:setVisible(false)
end

function ConferenceTournamentSearchReportCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_sprBG1, x, y))then 
        return false
    end

    if self.ui.m_sprBG1 
	and isTouchInside(self.ui.m_sprBG1, x, y)
	and self.data.parent:isVisible() then
        return true
    end
    return false
end

function ConferenceTournamentSearchReportCell:onTouchMoved(x, y)

end

function ConferenceTournamentSearchReportCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_sprBG1, x, y)
	and self.data.parent:isVisible() then
        self.ui.m_sprBG1:setVisible(true)
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(tostring(self.data.name)), "name")
		postNotification("MsgConferenceTournamentSearchReportCell", dict)
    end
end

function ConferenceTournamentSearchReportCell:onEnter( ... )

end

function ConferenceTournamentSearchReportCell:onExit( ... )

end

return ConferenceTournamentSearchReportCell