local KingdomWarDonateInfoCell =
    class(
    "KingdomWarDonateInfoCell",
    function()
        return cc.Layer:create()
    end
)

function KingdomWarDonateInfoCell:create(idx)
    local view = KingdomWarDonateInfoCell.new()
    Drequire("game.activity.KingdomWar.KingdomWarDonateInfoCell_ui"):create(view, 0)
    return view
end

function KingdomWarDonateInfoCell:refreshCell(info, idx)
    local data = string.split(info, ";")
    for i=1, #data do
        if idx == 0 then
            self.ui["m_label"..i]:setString(getLang(data[i]))
        else
            self.ui["m_label"..i]:setString(data[i])
        end
    end
end

return KingdomWarDonateInfoCell
