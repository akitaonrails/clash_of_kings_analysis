-- 巨龙s8对战详细信息
local DragonBattleS8RecordDetailCell =class("DragonBattleS8RecordDetailCell",
    function()
        return cc.Layer:create()
    end
)

DragonBattleS8RecordDetailCell.__index = DragonBattleS8RecordDetailCell

function DragonBattleS8RecordDetailCell:create(data)
    local ret = DragonBattleS8RecordDetailCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8RecordDetailCell_ui"):create(ret)
    if ret:initView(data) then
		return ret
    end
    return nil
end

local desArr= {"105300", "10200475", "10200476", "10200477", "10200478"}

function DragonBattleS8RecordDetailCell:initView(data)
    
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function DragonBattleS8RecordDetailCell:refreshCell(info, idx)
    self.desc = ""
    self.idx = idx
    self.ui.m_nodeSpr:setVisible(idx == 0)
    self.ui.m_nodeInfo:setVisible(idx ~= 0)
    local infoArr = {info.serverId, info.abbr, info.winTimes, info.winScore, info.occupy}
    for k=1, 5 do
        self.ui["m_lbl" .. k]:setString(infoArr[k] or "")
    end
    
end

function DragonBattleS8RecordDetailCell:onEnterFrame()

end

function DragonBattleS8RecordDetailCell:onEnter()
    
end

function DragonBattleS8RecordDetailCell:onExit()
    
end

function DragonBattleS8RecordDetailCell:isTouchActive(x, y)
    local active = self.idx == 0
    local isTouch = false
    for k=1, 6 do
        local tempTouch = isTouchInsideVis(self.ui["m_bg" .. k], x, y)
        if tempTouch then
            self.desc = getLang(desArr[k])
        end
        isTouch = isTouch or tempTouch
    end
    return active and isTouch
end

function DragonBattleS8RecordDetailCell:onTouchBegan(x, y)
    if self:isTouchActive(x, y) then
        self.touchPoint = ccp(x, y)
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            if self.m_descNode then
                self.m_descNode:removeFromParent()
                self.m_descNode=nil 
            end
            -- self.m_descNode = CommonItemDescNode:call("create", "", "", false)
            self.m_descNode = self:createDesNode(self.desc)
            curView:addChild(self.m_descNode)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            local winsize = cc.Director:getInstance():getIFWinSize()
            local contentSize = self.m_descNode:getContentSize()
            local posX = newPos.x
            local posY = newPos.y + contentSize.height * 0.5 + 10
            if posX < contentSize.width * 0.5 + 10 then
                posX = contentSize.width * 0.5 + 10
            elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
                posX = winsize.width - (contentSize.width * 0.5 + 10)
            end
            if posY > winsize.height - (contentSize.height * 0.5 + 10) then
                posY = winsize.height - (contentSize.height * 0.5 + 10)
            end
            -- self.m_descNode:call("setItemNameAndContent", "", self.desc)
            self.m_descNode:setPosition(posX, posY)
            self.m_descNode:setVisible(true)
        end
        return true
    end
    return false
end

function DragonBattleS8RecordDetailCell:createDesNode(des)
    local node = cc.Node:create()
    node:setContentSize(cc.size(200, 100))

    local sprBg = CCLoadSprite:call("createScale9Sprite","Items_tips2.png");
    sprBg:setInsetBottom(10);
    sprBg:setInsetLeft(10);
    sprBg:setInsetRight(10);
    sprBg:setInsetTop(10);
    sprBg:setAnchorPoint(ccp(0.5,0.5));
    sprBg:setPosition(ccp(0, 0));
    sprBg:setContentSize(cc.size(200,100));
    node:addChild(sprBg)

    local lbl = cc.Label:createWithSystemFont(des, "Helvetica", 20, cc.size(0.0,0))
    lbl:setColor(cc.c3b(234,207,164))
    lbl:setDimensions(170, 0)
    lbl:setPosition(cc.p(5, 0))
    node:addChild(lbl)
    
    return node 
end

function DragonBattleS8RecordDetailCell:onTouchMoved(x, y)
    if ccpSquareDistance(ccp(x, y), self.touchPoint) > 100 then
        if self.m_descNode then
            self.m_descNode:setVisible(false)
        end
	end
end

function DragonBattleS8RecordDetailCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end    
    if self.m_descNode then
        self.m_descNode:setVisible(false)
    end
end

return DragonBattleS8RecordDetailCell
