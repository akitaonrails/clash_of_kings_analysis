local GreenMileStoneUnlockNode = class("GreenMileStoneUnlockNode", function() return cc.Node:create() end)

function GreenMileStoneUnlockNode:create()
    local node = GreenMileStoneUnlockNode.new()
    Drequire("game.GreenMileStone.GreenMileStoneUnlockNode_ui"):create(node)
    if node:initView() == false then
        return nil
    end
    return node
end

function GreenMileStoneUnlockNode:initView()
    return true
end

function GreenMileStoneUnlockNode:setData(icon, name, des)
    local spIcon = CCLoadSprite:call("getSF", icon..".png")
    if spIcon then
        self.ui.m_unlockSp:setSpriteFrame(spIcon)
        CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_unlockSp, 70, true)
    end
    self.m_des = des
    self.m_name = name
end

function GreenMileStoneUnlockNode:getDes()
    return self.m_des
end

function GreenMileStoneUnlockNode:getTitle()
    return self.m_name
end

function GreenMileStoneUnlockNode:getTouchNode()
    return self.ui.m_touchNode
end


return GreenMileStoneUnlockNode
