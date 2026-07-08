--@Description: 答题活动场次列表Cell
--@Author: HanXiaoQiang
--@Date: 2019-12-10 17:06:35
local AnswerQuestionRaceListCell = class("AnswerQuestionRaceListCell",function()
    return CCTableViewCell:new()
end)

function AnswerQuestionRaceListCell:create()
    local cell = AnswerQuestionRaceListCell.new()
    Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceListCell_ui"):create(cell)
    return cell	
end

function AnswerQuestionRaceListCell:refreshCell(info , idx)
    local index = idx+1
    local date = os.date("!%Y/%m/%d",tonumber(info.startTime)/1000)
    local time = os.date("!%H:%M:%S",tonumber(info.startTime)/1000)

    self.ui.m_indexLabel:setString("No."..index)
    self.ui.m_dateLabel:setString(date)
    self.ui.m_timeLabel:setString(time)
end
return AnswerQuestionRaceListCell