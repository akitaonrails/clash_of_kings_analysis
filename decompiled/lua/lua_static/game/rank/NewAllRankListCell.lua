local NewAllRankListCell = class("NewAllRankListCell", function()
    return cc.Layer:create()
end)

function NewAllRankListCell:create()
    local view = NewAllRankListCell.new()
    Drequire("game.rank.NewAllRankListCell_ui"):create(view, 0)
    return view
end

function NewAllRankListCell:refreshCell(info, idx)
    self.m_info = info

    self.ui.m_iconNode:removeAllChildren()
    local bg = CCLoadSprite:call("createSprite", "BG_yingxiongpinzhikuang_cheng.png")
    if info.location == 2 or info.location == 3 then -- 2019-10-25 hyp
        bg = CCLoadSprite:call("createSprite", "BG_yingxiongpinzhikuang_bai.png")
    end
    if bg then
        bg:setScale(0.7)
        self.ui.m_iconNode:addChild(bg)
    end
    local icon = CCLoadSprite:call("createSprite", info.icon)
    if icon then
        icon:setScale(0.9)
        self.ui.m_iconNode:addChild(icon)
    end
    if icon:getTexture():getPath() ~= bg:getTexture():getPath() then
        icon:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))
    end

    self.ui.m_nameLabel:setString(info.title)

    self.ui.m_cellBG:removeAllChildren()
    -- 显示光效
    if atoi(info.displayeffect) > 0 then
        local effSize = self.ui.m_cellBG:getContentSize()
        local color = cc.c3b(255, 255, 255)
        local effectLight = ButtonLightEffect:call("create", effSize, color, true, 0, 2)
        effectLight:setPosition(cc.p(effSize.width*0.5, effSize.height*0.5))
        self.ui.m_cellBG:addChild(effectLight)
    end
end

function NewAllRankListCell:isTouched(x, y)
    return isTouchInside(self.ui.m_cellBG , x, y)
end

return NewAllRankListCell