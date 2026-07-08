local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameObjCom = Drequire("game.paoku.PaoKuGameObjCom")
local PaoKuSprite = class("PaoKuSprite", PaoKuGameObjCom)
PaoKuSprite.key_name = "PaoKuSprite"

-- cc.Animation 按 (arrayFrame, speed) 在整个游戏生命周期内复用
-- 作为 C++ 对象需要 retain 才不会在首次 action 结束时被释放
local _animationCache = {}
local function _getSharedAnimation(arrayFrame, speed)
    local cached = _animationCache[arrayFrame]
    if cached and cached.speed == speed then
        return cached.animation
    end
    local animation = cc.Animation:createWithSpriteFrames(arrayFrame, speed)
    animation:retain()
    if cached and cached.animation and cached.animation.release then
        cached.animation:release()
    end
    _animationCache[arrayFrame] = {animation = animation, speed = speed}
    return animation
end

function PaoKuSprite:create(obj, param)
    local sprite = PaoKuSprite.new()
    sprite:init(obj, param)
    return sprite
end

function PaoKuSprite:create2(obj, param)
    local sprite = PaoKuSprite.new()
    sprite.key_name = "PaoKuSprite2"
    sprite:init(obj, param)
    return sprite
end

function PaoKuSprite:init(obj, param)
    PaoKuSprite.super.init(self, obj, param)
    if not self.m_sprite then
        self.m_sprite = CCLoadSprite:createSprite(param.spriteName)
        param.parentNode:addChild(self.m_sprite)
    else
        self.m_sprite:setSpriteFrame(CCLoadSprite:call("loadResource", param.spriteName))
    end
    self.m_sprite:setVisible(true)
end

function PaoKuSprite:setSpriteFrame(name)
    self.m_sprite:setSpriteFrame(CCLoadSprite:call("loadResource", name))
    self.m_sprite:setVisible(true)
end

function PaoKuSprite:setAnimation(arrayFrame, speed)
    speed = speed or PaoKuCommon.Speed
    -- 同一动画重复触发时跳过，避免 stopAllActions + runAction 的无谓 C++ 开销
    if self.m_curAnimFrame == arrayFrame and self.m_curAnimSpeed == speed and self.m_curAnimLoop then
        return
    end
    self.m_sprite:stopAllActions()
    local animation = _getSharedAnimation(arrayFrame, speed)
    local action = cc.Animate:create(animation)
    local repeatAction = cc.RepeatForever:create(action)
    repeatAction:setTag(1000)
    self.m_sprite:runAction(repeatAction)
    self.m_curAnimFrame = arrayFrame
    self.m_curAnimSpeed = speed
    self.m_curAnimLoop = true
end

function PaoKuSprite:setAnimationOnce(arrayFrame, speed)
    speed = speed or PaoKuCommon.Speed
    self.m_sprite:stopAllActions()
    local animation = _getSharedAnimation(arrayFrame, speed)
    local action = cc.Animate:create(animation)
    self.m_sprite:runAction(action)
    self.m_curAnimFrame = nil
    self.m_curAnimSpeed = nil
    self.m_curAnimLoop = false
end

function PaoKuSprite:setAnimationWithCallback(arrayFrame, speed, callback)
    speed = speed or PaoKuCommon.Speed
    self.m_sprite:stopAllActions()
    local animation = _getSharedAnimation(arrayFrame, speed)
    local action = cc.Animate:create(animation)
    local repeatAction = cc.Sequence:create(action, cc.CallFunc:create(function ()
            callback()
        end))
    self.m_sprite:runAction(repeatAction)
    self.m_curAnimFrame = nil
    self.m_curAnimSpeed = nil
    self.m_curAnimLoop = false
end

function PaoKuSprite:stopAnimation()
    self.m_sprite:stopAllActions()
    self.m_curAnimFrame = nil
    self.m_curAnimSpeed = nil
    self.m_curAnimLoop = false
end

function PaoKuSprite:recycle()
    self.m_sprite:stopAllActions()
    self.m_sprite:setVisible(false)
    self.m_curAnimFrame = nil
    self.m_curAnimSpeed = nil
    self.m_curAnimLoop = false
end

function PaoKuSprite:getSprite()
    return self.m_sprite
end

function PaoKuSprite:setPosition(pos)
    self.m_sprite:setPosition(pos)
end

function PaoKuSprite:setRotation(r)
    self.m_sprite:setRotation(r)
end

function PaoKuSprite:setZOrder(z)
    self.m_sprite:setZOrder(z)
end

function PaoKuSprite:setScale(s)
    self.m_sprite:setScale(s)
end

function PaoKuSprite:getScale()
    return self.m_sprite:getScale()
end

function PaoKuSprite:setAnchorPoint(p)
    self.m_sprite:setAnchorPoint(p)
end

function PaoKuSprite:getAnchorPoint()
    return self.m_sprite:getAnchorPoint()
end

function PaoKuSprite:setFlippedX(flippedX)
    self.m_sprite:setFlippedX(flippedX)
end

function PaoKuSprite:setVisible(visible)
    self.m_sprite:setVisible(visible)
end

function PaoKuSprite:getActionByTag(tag)
    return self.m_sprite:getActionByTag(tag)
end

function PaoKuSprite:getParent()
    return self.m_sprite:getParent()
end

return PaoKuSprite