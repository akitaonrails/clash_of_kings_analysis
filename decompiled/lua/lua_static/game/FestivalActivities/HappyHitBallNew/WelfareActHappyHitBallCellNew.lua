-- @Author: yanwei
-- @Date: 2021-12-10 14:29:54
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-10 14:29:54
-- 碎碎球活动界面cell
local BaseCell = Drequire('game.FestivalActivities.HappyHitBallNew.FestivalActHappyHitBallCellNew')
local WelfareActHappyHitBallCellNew = class('WelfareActHappyHitBallCellNew', BaseCell)
function WelfareActHappyHitBallCellNew:create()
    local cell = WelfareActHappyHitBallCellNew.new()
    Drequire("game.FestivalActivities.HappyHitBallNew.WelfareActHappyHitBallCellNew_ui"):create(cell, 0)
    return cell
end

return WelfareActHappyHitBallCellNew