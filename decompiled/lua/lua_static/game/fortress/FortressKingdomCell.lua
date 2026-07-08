--[[ 
    最强王国国家单元格
 ]]
local FortressKingdomCell = class("FortressKingdomCell", function() return CCLayer:create() end )

function FortressKingdomCell:create(data, idx)
    local node = FortressKingdomCell.new()
    Drequire("game.fortress.FortressKingdomCell_ui"):create(node)
    node:initNode(data, idx)
    return node
end

function FortressKingdomCell:initNode(data, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)

    if data and idx then
        self:refreshCell(data, idx)
    end
end

function FortressKingdomCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    -- 旗帜
    local sprName = string.format("fortress_daqizi_%d.png", idx)
    local sprBanner = CCLoadSprite:call("getSF", sprName)
    if sprBanner then
        self.ui.m_sprBanner:setSpriteFrame(sprBanner)
    end

    -- 国家名
    self.ui.m_labelName:setString(data.name or "")

    -- 远征连胜星级
	if isFunOpenByKey("country_star") then
        local star = atoi(data.countryStar)
        if star <=3 then 
            for i = 1, 3 do
                local sprName = i <= star and "ICON_xingxing01_new.png" or "icon_xingxing02.png"
                local spr = CCLoadSprite:createSprite(sprName)
                spr:setPositionX((i - 2) * 50)
                self.ui.m_nodeStar:addChild(spr)
            end
        else 
            local numLabel = cc.Label:createWithSystemFont(tostring(star), "Helvetica", 50, cc.size(0.0,0))
            numLabel:setColor(cc.c3b(184, 172, 132))
            numLabel:setPositionX(-5)
            numLabel:setAnchorPoint(ccp(1, 0.5))
            self.ui.m_nodeStar:addChild(numLabel)

            local spr = CCLoadSprite:call("createSprite", "ICON_xingxing01_new.png")
            spr:setPositionX(25)
            self.ui.m_nodeStar:addChild(spr)
        end
        self.ui.m_nodeStar:setScale(0.45)
	end

    self.ui.m_nodeSel:setVisible(true == data.isSelect)
end

function FortressKingdomCell:changeSelect(data)
    local id = tolua.cast(data,"CCInteger"):getValue()
    if self.idx == id then
        self.data.isSelect = not self.data.isSelect
    else
        self.data.isSelect = false
    end
    self.ui.m_nodeSel:setVisible(self.data.isSelect)
end

function FortressKingdomCell:onEnter()
    registerScriptObserver(self, self.changeSelect, "FortressKingdomCell:changeSelect")
end

function FortressKingdomCell:onExit()
    unregisterScriptObserver(self, "FortressKingdomCell:changeSelect")
end

function FortressKingdomCell:onTouchBegan(x, y)
    if self.data.parent and self.data.isSelect == false then
        self.m_touchPoint = cc.p(x, y)
        return isTouchInside(self.data.parent:getNodeList(), x, y) and isTouchInside(self.ui.m_sprBanner, x, y)
    end
    
    return false
end

function FortressKingdomCell:onTouchMoved(x, y)
end

function FortressKingdomCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then 
        return 
    end
    if isTouchInside(self.data.parent:getNodeList(), x, y) and isTouchInside(self.ui.m_sprBanner, x, y) then
        self.data.parent:onTouchCell(self.idx)
        CCSafeNotificationCenter:postNotification("FortressKingdomCell:changeSelect", CCInteger:create(self.idx))
    end
end

function FortressKingdomCell:getHeight()
    return self.ui.m_nodeRoot:getContentSize().height
end

return FortressKingdomCell