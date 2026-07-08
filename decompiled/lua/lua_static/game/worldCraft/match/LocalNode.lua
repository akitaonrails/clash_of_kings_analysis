--王国赛节点
local LocalNode = class("LocalNode", cc.Layer)

function LocalNode:create(size)
    local node = LocalNode.new(size)
    if node:initNode() then return node end
end

function LocalNode:ctor(size)
    self.size = size
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function LocalNode:initNode()
    self:setContentSize(self.size)

    self.progressNode = Drequire("game.worldCraft.match.MatchProgressNode"):create()
    
    local progressSize = self.progressNode:getContentSize()
    local contentHeight = self.size.height - progressSize.height
    local contentSize = cc.size(self.size.width, contentHeight)

    self.progressNode:setPosition(0, contentHeight)
    self:addChild(self.progressNode)

    local localData = self.ctrl:getDataByKey("local")
    local now = GlobalData:call("getTimeStamp")
    local chooseEt = atoi(localData.chooseEt) / 1000

    if now < chooseEt then
        self.contentNode = Drequire("game.worldCraft.match.LocalSelectNode"):create(contentSize)   
    else
        self.contentNode = Drequire("game.worldCraft.match.TeamNode"):create(contentSize)
    end
    self:addChild(self.contentNode)

    return true
end

function LocalNode:onEnter()

end

function LocalNode:onExit()

end

return LocalNode