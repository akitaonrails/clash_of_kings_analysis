local PhaseRankNode = class("PhaseRankNode", cc.Node)

function PhaseRankNode:ctor(size)
    self.size = size
    self:initNode()
end

function PhaseRankNode:initNode()
    local config = {
        name = "PubgPhaseRank",
        id = "52098818",
    }

    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                config.id, config.name, self.size
            )

    self:addChild(rankView)
    return true
end

return PhaseRankNode