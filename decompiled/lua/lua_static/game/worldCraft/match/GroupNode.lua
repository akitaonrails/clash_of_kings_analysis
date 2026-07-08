--小组赛节点
local GroupNode = class("GroupNode", cc.Layer)

function GroupNode:create(size)
    local node = GroupNode.new(size)
    if node:initNode() then return node end
end

function GroupNode:ctor(size)
    self.size = size
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function GroupNode:initNode()
    self:setContentSize(self.size)

    self.progressNode = Drequire("game.worldCraft.match.MatchProgressNode"):create()
    
    local progressSize = self.progressNode:getContentSize()
    local contentHeight = self.size.height - progressSize.height
    local contentSize = cc.size(self.size.width, contentHeight)

    self.progressNode:setPosition(0, contentHeight)
    self:addChild(self.progressNode)

    local groupData = self.ctrl:getDataByKey("group")
    local now = GlobalData:call("getTimeStamp")
    local chooseEt = atoi(groupData.chooseEt) / 1000

    if now < chooseEt then
        self.contentNode = Drequire("game.worldCraft.match.GroupSelectNode"):create(contentSize)   
    else
        self.contentNode = Drequire("game.worldCraft.match.TeamNode"):create(contentSize)
    end
    self:addChild(self.contentNode)

    return true
end

function GroupNode:onEnter()

end

function GroupNode:onExit()

end

return GroupNode