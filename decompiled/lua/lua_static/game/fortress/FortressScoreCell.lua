--[[ 
    最强王国积分详情单元格
    @author: Awen
    @date: 2021-12-13
 ]]
local FortressScoreCell = class("FortressScoreCell", function() return CCTableViewCell:new() end)

function FortressScoreCell.create(data)
	local cell = FortressScoreCell.new()
    Drequire("game.fortress.FortressScoreCell_ui"):create(cell)
    cell:initCell(data)
	return cell	
end
	
function FortressScoreCell:initCell(info)
    if info.kingdom then
        self.ui.m_labelName:setString(info.kingdom)
        self.ui.m_sprBg:setVisible(true)
    else
        self.ui.m_sprBg:setVisible(false)
    end

    if info.base then
        self.ui.m_scoreBase:setString(CC_CMDITOA(info.base))
    end

    if info.from then
        self.ui.m_scoreFrom:setString(CC_CMDITOA(info.from))
    end
    
    if info.to then
        self.ui.m_scoreTo:setString(CC_CMDITOA(info.to))
    end

    if info.total then
        self.ui.m_scoreTotal:setString(CC_CMDITOA(info.total))
    end
end

return FortressScoreCell