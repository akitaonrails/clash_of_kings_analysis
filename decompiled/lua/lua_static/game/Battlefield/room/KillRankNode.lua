local KillRankNode = class("KillRankNode", cc.Node)

function KillRankNode:ctor(size)
    self.size = size
    self:initNode()
end

function KillRankNode:initNode()
    local config = {
        name = "PubgKillRank",
        id = "52098820",
    }

    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                config.id, config.name, self.size
            )
    self:addChild(rankView)
    return true
end

return KillRankNode