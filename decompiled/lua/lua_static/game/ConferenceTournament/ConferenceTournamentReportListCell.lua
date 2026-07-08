local ConferenceTournamentReportListCell = class("ConferenceTournamentReportListCell", function()
    return cc.Layer:create()
end)

function ConferenceTournamentReportListCell:create(idx)
    local cell = ConferenceTournamentReportListCell.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentReportListCell_ui"):create(cell, 0)
    registerTouchHandler(cell)
    cell:setTouchEnabled(true)
	cell:setSwallowsTouches(false)
    return cell
end

function ConferenceTournamentReportListCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_lbl2:setString(string.format("%s VS %s", info.name1 or "", info.name2 or ""))
    self.ui.m_lbl3:setString(os.date("%Y-%m-%d %H:%M:%S",tonumber(info.now) / 1000))
end

function ConferenceTournamentReportListCell:onEnter()
	
end

function ConferenceTournamentReportListCell:onExit()
	
end

function ConferenceTournamentReportListCell:onTouchBegan(x, y)
    self.m_touchPoint = cc.p(x, y)
    if (not isTouchInside(self.ui.m_bg1, x, y))then 
        return false
    end

    if (self.ui.m_bg1 and isTouchInside(self.ui.m_bg1, x, y)) then
        self:setScale(0.98)
        return true
    end
    return false
end

function ConferenceTournamentReportListCell:onTouchMoved(x, y)
end

function ConferenceTournamentReportListCell:onTouchEnded(x, y)
    self:setScale(1)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_bg1, x, y) then
        utils.requestServer('allianceTournament.getMail', {{"uuid",CCString:create(self.info.uuid)}}, nil, function ( tbl )
            -- dump( tbl, 'allianceTournament.getMail,,,' , 10)
            if tbl.contents then
                local mail = {
                    report = tbl.contents
                }
                local params = luaTableToDict(mail)
                openSpecialBattleReport(params, eBattleType.eBattleType_CONFERENCETOURNAMENT, 1, tbl.now)
            end
        end )
    end
end

return ConferenceTournamentReportListCell
