local FestivalActivitiesRankListRwdCell =
    class(
    "FestivalActivitiesRankListRwdCell",
    function()
        return cc.Layer:create()
    end
)

FestivalActivitiesRankListRwdCell.__index = FestivalActivitiesRankListRwdCell

function FestivalActivitiesRankListRwdCell:create(idx)
    local cell = FestivalActivitiesRankListRwdCell.new()
    Drequire("game.FestivalActivities.FestivalActivitiesRankListRwdCell_ui"):create(cell)
    if cell:initView(idx) == false then
        return nil
    end
    return cell
end

function FestivalActivitiesRankListRwdCell:initView(idx)
    return true
end

function FestivalActivitiesRankListRwdCell:refreshCell(info, idx)
    self.m_idx = idx
    self.m_info = info
    if self.m_info.showType == 0 then
        self.ui.m_textNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rankLabel:setString(getLang("170008") .. self.m_info.data .. getLang("190012"))
    elseif self.m_info.showType == 1 then
        self.ui.m_textNode:setVisible(false)
        self.ui.m_rewardNode:setVisible(true)
        self.celldata = {
            type = 0,
            itemId = self.m_info.data.value.id,
            num = self.m_info.data.value.num
        }
        LibaoCommonFunc.createItemInfoShow(
            self.celldata,
            self.ui.m_iconNode,
            58,
            self.ui.m_nameLabel,
            self.ui.m_numLabel
        )
    elseif self.m_info.showType == 2 then
        self.ui.m_textNode:setVisible(true)
        self.ui.m_rewardNode:setVisible(false)
        self.ui.m_rankLabel:setString(getLang("170008") .. self.m_info.data .. getLang("190012"))
        self.ui.m_rankLabel:setColor(cc.c3b(247, 235, 134))
    end
end

return FestivalActivitiesRankListRwdCell
