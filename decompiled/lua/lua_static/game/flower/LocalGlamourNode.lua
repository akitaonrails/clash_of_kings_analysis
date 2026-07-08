local LocalGlamourNode = class("LocalGlamourNode", Drequire("game.flower.GlamourNode"))

function LocalGlamourNode:initNode()
    local config = {
        name = 'BeautyValueRank',
        id = "35366026",
        viewSize = self.size
    }
    if  GlobalDataCtr.checkIsGreenServer() then
        config = {
            name = 'BeautyValueRankGreen',
            id = "35366026",
            viewSize = self.size
        }
    end
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(config)
    self:addChild(rankView)
    return true
end

return LocalGlamourNode