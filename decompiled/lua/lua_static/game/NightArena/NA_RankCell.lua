--[[ 
    决战暗影岛:排行榜单元格
    @author: Awen
 ]]
local NA_RankCell = class("NA_RankCell", cc.TableViewCell)

function NA_RankCell:create(info, idx)
    local cell = NA_RankCell.new()
    Drequire("game.NightArena.NA_RankCell_ui"):create(cell, 0)
    cell:refreshCell(info, idx)
    return cell
end

function NA_RankCell:refreshCell(info, idx)
    self.ui.m_labelName:setString(info.name)
    self.ui.m_labelScore:setString(info.score)
    if info.reward then
        self.ui.m_labelReward:setString(info.reward)
    else
        self.ui.m_labelReward:setString("~")
    end
    local rank = idx
    if rank > 3 then
        self.ui.m_sprNum:setVisible(false)
        self.ui.m_labelIndex:setVisible(true)
        self.ui.m_labelIndex:setString(tostring(rank))
    else
        self.ui.m_sprNum:setVisible(true)
        self.ui.m_labelIndex:setVisible(false)

        local path = string.format("Alliance_Ranking%d.png", rank + 1)
        local sf = CCLoadSprite:call("loadResource", path)
        if sf then self.ui.m_sprNum:setSpriteFrame(sf) end
    end
end

return NA_RankCell