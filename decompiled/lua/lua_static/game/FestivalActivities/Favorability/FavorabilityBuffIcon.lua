local iconWidth = 70

local FavorabilityBuffIcon = class("FavorabilityBuffIcon", cc.Layer)

function FavorabilityBuffIcon:create(data, curLv)
    local view = FavorabilityBuffIcon.new(data, curLv)
    Drequire("game.FestivalActivities.Favorability.FavorabilityBuffIcon_ui"):create(view, 0)
    if view:initView()then return view end
end

function FavorabilityBuffIcon:ctor(data, curLv)
    self.data = data
    self.curLv = curLv
end

function FavorabilityBuffIcon:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    
    self.ui.m_iconNode:removeAllChildren()

    local icon = CCLoadSprite:createSprite(self.data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
    self.ui.m_iconNode:addChild(icon)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, iconWidth, true)

    self.ui.m_nameLabel:setString(self.data.dialog)

    if self.curLv == self.data.level then
        local particle = ParticleController:call("createParticle", "DragonSkill_0")
        self.ui.m_iconNode:addChild(particle)
        particle:setPosition(cc.p(-2, -2))
        particle:setContentSize(CCSize(9999, 9999))
    end

    if self.curLv < self.data.level then
        self.ui.m_nameLabel:setColor(cc.c3b(127, 127, 127))
        CCCommonUtilsForLua:call("setSpriteGray", icon, true)
    else
        self.ui.m_nameLabel:setColor(cc.c3b(173, 136, 99))
    end

    return true
end

function FavorabilityBuffIcon:onEnter()
end

function FavorabilityBuffIcon:onExit()

end

function FavorabilityBuffIcon:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.spr_bg, x, y) then
        self.touchPoint = ccp(x, y)
        self:notifyMainView("true",  self.data.dialog, self.data.effectDialog, self.touchPoint)
        return true
    end
end

function FavorabilityBuffIcon:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, cc.p(x,y)) > 10 then
        self:notifyMainView("false")
    end
end

function FavorabilityBuffIcon:onTouchEnded(x, y)
    self:notifyMainView("false")
end

function FavorabilityBuffIcon:notifyMainView(show, title, content, pos)
    local passer = CCDictionary:create()
    passer:setObject(CCString:create(show), "show")
    passer:setObject(CCString:create(tostring(title)), "title")
    passer:setObject(CCString:create(tostring(content)), "content")
    
    if pos then
        passer:setObject(CCString:create(tostring(pos.x)), "x")
        passer:setObject(CCString:create(tostring(pos.y)), "y")
    end
    
    CCSafeNotificationCenter:postNotification("FavorabilityBuffView:showDes", passer) 
end

return FavorabilityBuffIcon