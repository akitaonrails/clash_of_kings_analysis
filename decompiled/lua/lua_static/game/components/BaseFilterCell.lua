local BaseFilterCell = class("BaseFilterCell", cc.TableViewCell)

function BaseFilterCell:ctor(cellWidth, cellHeight)
    self.cellWidth = cellWidth
    self.cellHeight = cellHeight
end

function BaseFilterCell:refreshCell(info, idx)
    self:removeAllChildren()

    self.info = info

    local originX = 10

    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png")
    line:setContentSize(cc.size(self.cellWidth, 4))
    line:setAnchorPoint(ccp(0, 0))
    self:addChild(line)

    if info.icon then
        local icon = CCLoadSprite:call("createSprite", info.icon)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPositionY(self.cellHeight / 2)
        self:addChild(icon)

        originX = originX + icon:getContentSize().width
    end

    if info.text then
        local marquee = cc.Marquee:createFull(info.text, {x = 0, y = 0, width = self.cellWidth - originX, height = 27}, 20, 10, cc.MARQUEE_STYLE_LEFT, cc.c3b(227, 227, 227), cc.TEXT_ALIGNMENT_LEFT, "Helvetica")
        marquee:setPosition(originX, self.cellHeight / 2)
	    marquee:setAnchorPoint(cc.p(0, 0.5))
        self:addChild(marquee)
    end
end

return BaseFilterCell

