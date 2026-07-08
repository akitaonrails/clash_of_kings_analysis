-- @Author: yanwei
-- @Date: 2021-03-09 17:48:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-09 17:48:41
-- 主界面个人信息
local TournamentControllerInst = TournamentControllerInst
local BasePersonInfo = Drequire('game.tournament.RacingPersonInfo')

local PinnaclePersonInfo = class('PinnaclePersonInfo', BasePersonInfo)
function PinnaclePersonInfo:create(data, parSize, ctr)
    TournamentControllerInst = ctr
    local view = PinnaclePersonInfo.new()
    Drequire("game.tournament.pinnacle.PinnaclePersonInfo_ui"):create(view, 0, parSize)
    if view:initView(data, ctr) then return view end
end
return PinnaclePersonInfo