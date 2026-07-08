local LocalGuardNode = class("LocalGuardNode", Drequire("game.flower.GuardNode"))

function LocalGuardNode:initNode()
    local config = {
        name = 'KnightValueRank',
        id = "35366027",
        viewSize = self.size
    }
    if  GlobalDataCtr.checkIsGreenServer() then
        config = {
            name = 'KnightValueRankGreen',
            id = "35366027",
            viewSize = self.size
        }
    end
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(config)
    self:addChild(rankView)

    return true
end

return LocalGuardNode