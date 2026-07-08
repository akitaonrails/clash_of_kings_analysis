-- @Author: yanwei
-- @Date: 2021-12-10 14:29:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-10 14:29:54
-- 碎碎球活动界面cell
local BaseCell = Drequire('game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCell')
local WelfareActHappyHitBallCell = class('WelfareActHappyHitBallCell', BaseCell)
function WelfareActHappyHitBallCell:create()
    local cell = WelfareActHappyHitBallCell.new()
    Drequire("game.FestivalActivities.HappyHitBall.WelfareActHappyHitBallCell_ui"):create(cell, 0)
    return cell
end

return WelfareActHappyHitBallCell