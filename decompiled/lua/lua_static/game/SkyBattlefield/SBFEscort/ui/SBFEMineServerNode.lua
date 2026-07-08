local SBFEMineServerNode = class("SBFEMineServerNode", cc.Node)

function SBFEMineServerNode:create(size)
    local node = SBFEMineServerNode.new(size)
    if node:initNode() then return node end
end

function SBFEMineServerNode:ctor(size)
    self.size = size
end

function SBFEMineServerNode:initNode()
    local config = {
        name = "escort_user",
        id = "35366015",
    }

    local rankView = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                config.id, config.name, self.size
            )
 
    self:removeAllChildren() 
    self:addChild(rankView)
    self:setContentSize(self.size)

    return true
end

return SBFEMineServerNode