local AgainistNode = class("AgainistNode", cc.Layer)

function AgainistNode:create(data)
    local node = AgainistNode.new(data)
    Drequire("game.worldCraft.duel.AgainistNode_ui"):create(node, 0)
    if node:initNode() then return node end
end

function AgainistNode:ctor(data)
    self.data = data or {}
end

function AgainistNode:initNode()
    for index, cData in ipairs(self.data) do
        if cData.ready == "1" then
            self.ui["m_text" .. index]:setString(getLang("45000223"))
        end
    end

    return true
end

function AgainistNode:onEnter()

end

function AgainistNode:onExit()

end

return AgainistNode