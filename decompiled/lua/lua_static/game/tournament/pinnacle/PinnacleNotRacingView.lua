-- @Author: yanwei
-- @Date: 2021-03-09 18:21:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-09 18:21:03
-- 不在比赛状态
local TournamentControllerInst = TournamentControllerInst
local BaseNotRacingView = Drequire("game.tournament.NotRacingView")
local PinnacleNotRacingView = class('PinnacleNotRacingView', BaseNotRacingView)

function PinnacleNotRacingView:create(tour_stage,data,ctr)
	TournamentControllerInst = ctr
    local view = PinnacleNotRacingView.new()
    Drequire("game.tournament.pinnacle.PinnacleNotRacingView_ui"):create(view, 0)
    if view:initView(tour_stage,data, ctr) then return view end
end

return PinnacleNotRacingView