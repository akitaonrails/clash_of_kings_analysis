local GlamourNode = class("GlamourNode", cc.Node)

function GlamourNode:ctor(size)
    self.size = size
    self:initNode()
end

function GlamourNode:initNode()
    local config = {
        name = 'BeautyValueRank',
        id = "35366028",
        viewSize = self.size
    }
    if  GlobalDataCtr.checkIsGreenServer() then
        config = {
            name = 'BeautyValueRankGreen',
            id = "35366028",
            viewSize = self.size
        }
    end
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(config)
    self:addChild(rankView)
    return true
end

return GlamourNode