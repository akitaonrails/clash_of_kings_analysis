local ChangeServerLimitCell = class("ChangeServerLimitCell", cc.Layer)

function ChangeServerLimitCell:ctor(data,idx)
	--Drequire("game.CommonPopup.ChangeServer.ChangeServerLimitCell_ui"):create(self, 0)
    
    local bg = CCLoadSprite:call("createScale9Sprite", "ChangeServer2025_bg_6.png")
    bg:setPreferredSize(cc.size(108, 90))
    bg:setAnchorPoint(ccp(0, 0))
    self:addChild(bg)
    self.m_bg = bg

    local icon = CCLoadSprite:call("createSprite", "icon_chengzhen.png")
    -- icon:setScale(0.5)
    icon:setPosition(50, 40)
    self:addChild(icon)

    self.m_text1 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    self.m_text2 = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))

    self.m_text1:setAnchorPoint(ccp(0, 0.5))
    self.m_text1:setPosition(5, 75)
    self.m_text1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    self.m_text1:ignoreAnchorPointForPosition(false)

    self.m_text2:setAnchorPoint(ccp(1, 0.5))
    self.m_text2:setPosition(100, 75)
    self.m_text1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
    self.m_text1:ignoreAnchorPointForPosition(false)

    self:addChild(self.m_text1)
    self:addChild(self.m_text2)

    self:setData(data,idx)
end

function ChangeServerLimitCell:setData(data,idx)
    -- self.m_text1:setString("#" .. data.kingid)
    -- self.m_text2:setString(data.maxnum)

    self.m_text1:setString("#" .. data.sId)
    self.m_text2:setString(data.limit)

    if idx % 2 == 1 then
        self.m_bg:setVisible(false)
    else
        self.m_bg:setVisible(true)
    end
end

return ChangeServerLimitCell