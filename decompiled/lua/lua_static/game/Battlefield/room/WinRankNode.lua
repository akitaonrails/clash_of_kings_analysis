local WinRankNode = class("WinRankNode", cc.Node)

function WinRankNode:ctor(size)
    self.size = size
    self:initNode()
end

function WinRankNode:initNode()
    local config = {
        name = "PubgWinRank",
        id = "52098819",
    }

    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                config.id, config.name, self.size
            )
    
    self:addChild(rankView)
    return true
end

return WinRankNode