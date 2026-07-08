-- @Author: yanwei
-- @Date: 2021-04-02 16:55:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-02 16:55:02
-- 信物的属性节点
local HeroBadgeProsNode = class('HeroBadgeProsNode', cc.Node)

function HeroBadgeProsNode:create(pros, tpe, params)
    local node = HeroBadgeProsNode.new()
    node:initNode(pros, tpe, params)
    return node
end

function HeroBadgeProsNode:initNode(pros, tpe, params)
    local height = 0
    if not self.m_bgNode then
        self.m_bgNode = cc.Node:create()
        self:addChild(self.m_bgNode)
    end
    if not self.m_prosNode then
        self.m_prosNode = cc.Node:create()
        self:addChild(self.m_prosNode)
    end
    -- 复用刷新
    local ProItem = Drequire('game.hero.badge.HeroBadgeProItem')
    local children = self.m_prosNode:getChildren()
    local len = math.max(#pros, #children)
    for i = 1, len do
        local item = children[i]
        local data = pros[i]
        if data then
            if not item then
                item = ProItem:create()
                self.m_prosNode:addChild(item)
            end
            item:setVisible(true)
            item:refreshItem(data, params, i)
            item:setPositionY(height)
            height = height-item:getItemSize().height
        elseif item then
            item:setVisible(false)
        end
    end
    -- 高度
    self.m_prosHeight = -height
    -- bg
    self.m_bgNode:removeAllChildren()
    if self.m_prosHeight>0 and tpe~='random' and params.bg then
        local path = 'hushenfu_attribute_bg.png'
        if tpe == 'special' then
            path = 'hushenfu_attribute_bg2.png'
        end
        local scale9 = CCLoadSprite:call("createScale9Sprite", path)
        scale9:setAnchorPoint(ccp(0.5, 1))
        local space = params.space or 0
        local h = self.m_prosHeight+space
        scale9:setContentSize(cc.size(600, h))
        scale9:setPositionY(space/2)
        self.m_bgNode:addChild(scale9)
    end
end

function HeroBadgeProsNode:getProsHeight()
    return self.m_prosHeight
end

return HeroBadgeProsNode