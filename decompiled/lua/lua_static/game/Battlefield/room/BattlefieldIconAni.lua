local BattlefieldIconAni = class("BattlefieldIconAni", PopupBaseView)

function BattlefieldIconAni:ctor(x, y)
    self:init(true, 1, true)
    self:call("setModelLayerOpacity", 68)
    self:call("setViewSwallowTouch", true)

    self.wp = ccp(x, y)
    registerNodeEventHandler(self)

    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(self.winSize)
end

function BattlefieldIconAni:show()
    local node = cc.Node:create()
    node:setPosition(self.winSize.width / 2, self.winSize.height / 2)
    
    local icon = CCLoadSprite:call("createSprite", "icon_liansheng.png")
    node:addChild(icon)

    CCLoadSprite:call("loadDynamicResourceByName", "BattlefieldRoom_face")    
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("icon_battlefield.png")
    if sf then icon:setSpriteFrame(sf) end

    local scale = 60 / icon:getContentSize().width
    local particle = ParticleController:call("createParticle", "zhanchangrukou")
    particle:setScale(1 / scale)
    node:addChild(particle)
    
    local dst = self:convertToNodeSpace(self.wp)
    local delay = cc.DelayTime:create(1.0)
    local scaleTo = cc.ScaleTo:create(1, scale)
    local moveTo = cc.MoveTo:create(1, dst)
    local spawn = cc.Spawn:create(scaleTo, moveTo)
    local function callback() 
        self:call("closeSelf")
        CCSafeNotificationCenter:postNotification("msg.battlefield.iconShow")
    end

    local func = cc.CallFunc:create(callback)
    node:runAction(
        cc.Sequence:create(delay,
            tolua.cast(cc.EaseOut:create(spawn, 2), "cc.ActionEase"), func))

    self:addChild(node)
end

function BattlefieldIconAni:onEnter()
    self:show()
end

function BattlefieldIconAni:onExit()

end

return BattlefieldIconAni
