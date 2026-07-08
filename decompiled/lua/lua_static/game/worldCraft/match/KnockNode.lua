--淘汰赛节点
local KnockNode = class("KnockNode", cc.Layer)

function KnockNode:create(size)
    local node = KnockNode.new(size)
    if node:initNode() then return node end
end

function KnockNode:ctor(size)
    self.size = size
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function KnockNode:initNode()
    self:setContentSize(self.size)

    self.againistNode = Drequire("game.worldCraft.match.AgainistNode"):create()
    
    local againistSize = self.againistNode:getContentSize()
    local contentHeight = self.size.height - againistSize.height
    local contentSize = cc.size(self.size.width, contentHeight)

    self.againistNode:setPosition(0, contentHeight)
    self:addChild(self.againistNode)

    self.contentNode = Drequire("game.worldCraft.match.TeamNode"):create(contentSize)
    self:addChild(self.contentNode)

    return true
end

function KnockNode:onEnter()

end

function KnockNode:onExit()

end

return KnockNode