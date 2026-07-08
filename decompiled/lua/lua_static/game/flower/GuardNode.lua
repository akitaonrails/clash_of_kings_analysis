local GuardNode = class("GuardNode", cc.Node)

function GuardNode:ctor(size)
    self.size = size
    self:initNode()
end

function GuardNode:initNode()
    local config = {
        name = 'KnightValueRank',
        id = "35366029",
        viewSize = self.size
    }
    if  GlobalDataCtr.checkIsGreenServer() then
        config = {
            name = 'KnightValueRankGreen',
            id = "35366029",
            viewSize = self.size
        }
    end
    local rankView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView"):create(config)
    self:addChild(rankView)
    return true
end

return GuardNode