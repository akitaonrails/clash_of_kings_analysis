local KingdomWarDiceGiveCell =
    class(
    "KingdomWarDiceGiveCell",
    function()
        return cc.Layer:create()
    end
)

function KingdomWarDiceGiveCell:create(idx)
    local view = KingdomWarDiceGiveCell.new()
    Drequire("game.activity.KingdomWar.KingdomWarDiceGiveCell_ui"):create(view, 0)
    return view
end

function KingdomWarDiceGiveCell:refreshCell(info, idx)
    self.name = info
    self.ui.m_labelName:setString(info)
end

function KingdomWarDiceGiveCell:onClickBtn()
    local dict = CCDictionary:create()
	dict:setObject(CCString:create(self.name), "name")
	CCSafeNotificationCenter:postNotification("MSG_DIVE_GIVE_COPY", dict)
end

return KingdomWarDiceGiveCell
