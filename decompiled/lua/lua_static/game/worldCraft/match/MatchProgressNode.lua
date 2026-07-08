local MatchProgressNode = class("MatchProgressNode", cc.Layer)

function MatchProgressNode:create()
    local node = MatchProgressNode.new()
    Drequire("game.worldCraft.match.MatchProgressNode_ui"):create(node, 0)
    if node:initNode() then return node end
end

function MatchProgressNode:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
end

function MatchProgressNode:initNode()
    
    local data
    if self.ctrl:isLocalMatchNow() then 
        data = self.ctrl:getDataByKey("local")
        self.ui.m_curStage1Sp:setVisible(true)
        self.ui.m_curStage1Text:setColor(cc.c3b(255, 255, 255))
    elseif self.ctrl:isGroupMatchNow() then
        data = self.ctrl:getDataByKey("group")
        self.ui.m_curStage2Sp:setVisible(true)
        self.ui.m_curStage2Text:setColor(cc.c3b(255, 255, 255))
    elseif self.ctrl:isKnockMatchNow() then
        -- self.ui.m_curStage3Sp:setVisible(true)
        return false
    end

    local fightTimes = atoi(data.fightTimes)
    local allTimes = atoi(data.allTimes)

    local size = self.ui.m_proBg:getContentSize()
    local dis = size.width / (allTimes - 1)

    local originX = 0
    for index = 1, allTimes do
        local dotBg = CCLoadSprite:call("createSprite", "craft_pic32.png")
        CCCommonUtilsForLua:setSpriteGray(dotBg, true)
        dotBg:setPositionX(originX)

        self.ui.m_proNode:addChild(dotBg)

        if index < fightTimes then
            local pro = CCLoadSprite:call("createScale9Sprite", "craft_pic34.png")
            pro:setAnchorPoint(ccp(0, 0.5))
            pro:setContentSize(cc.size(dis, size.height - 2))
            pro:setPositionX(originX)
            self.ui.m_barNode:addChild(pro)
        end

        if index <= fightTimes then
            local dot = CCLoadSprite:call("createSprite", "craft_pic32.png")
            dot:setPositionX(originX)
            self.ui.m_proNode:addChild(dot)
        end
        
        originX = originX + dis
    end
    
    return true
end

function MatchProgressNode:onEnter()

end

function MatchProgressNode:onExit()

end

return MatchProgressNode
