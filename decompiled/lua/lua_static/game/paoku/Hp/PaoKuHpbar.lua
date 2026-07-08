
local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuHpbar = class("PaoKuHpbar")

function PaoKuHpbar:create(system, obj, config)
    local bar = PaoKuHpbar.new()
    bar:init(system, obj, config)
    return bar
end

function PaoKuHpbar:init(system, obj, config)
    self.m_system = system
    self.m_obj = obj
    self.m_config = config
    self:resetData()
    self:parseParam(config)
    self:setSprite(config)
    self:setSpriteVisible(self.m_isShow)
end

function PaoKuHpbar:resetData()
    self.m_t = 0
    self.m_showTime = 0
    self.m_isShow = false
end

function PaoKuHpbar:parseParam(param)
    self.m_showTime = param.showTime
    self.m_innerOffset = param.innerOffset
    self.m_innerScaleX = param.innerScaleX
    self.m_isShow = param.isShow
end

function PaoKuHpbar:setSprite(param)
    if not self.m_spriteBg then
        self.m_spriteInner = CCLoadSprite:createSprite(param.spriteInnerName)
        self.m_spriteInner:setAnchorPoint(cc.p(0, 0.5))
        self.m_spriteBg = CCLoadSprite:createSprite(param.spriteBgName)
        param.parentNode:addChild(self.m_spriteBg)
        param.parentNode:addChild(self.m_spriteInner)

    end
    self.m_spriteInner:setSpriteFrame(CCLoadSprite:call("loadResource", param.spriteInnerName))
end

function PaoKuHpbar:setSpriteVisible(isShow)
    self.m_spriteBg:setVisible(isShow)
    self.m_spriteInner:setVisible(isShow)
end

function PaoKuHpbar:setSpritePosition(pos)
    self.m_spriteBg:setPosition(pos)
    self.m_spriteInner:setPosition(cc.pAdd(pos, self.m_innerOffset))
end

function PaoKuHpbar:setHp(percent)
    self.m_spriteInner:setScaleX(percent * self.m_innerScaleX)
end

function PaoKuHpbar:update(dt)
    if not self.m_obj then
        return
    end
    if not self.m_isShow then
        return
    end
    self:setSpritePosition(cc.pAdd(self.m_obj:getPosition(), self.m_obj:getHpBarOffset()))
    self:setHp(math.max(0, self.m_obj:getHpPercent()))
    self.m_t = self.m_t + dt
    if self.m_t >= self.m_showTime then
        self:show(false)
    end
end

function PaoKuHpbar:show(isShow, isDead)
    self.m_isShow = isShow
    self.m_t = 0
    if isDead then
        self.m_showTime = 0.5
    end
    self:setSpriteVisible(self.m_isShow)
end

function PaoKuHpbar:recycle()
    self:resetData()
    self.m_obj = nil
    self.m_config = nil
    self.m_isShow = false
    self:setSpriteVisible(false)
    self.m_system:recycleHpBar(self)
end

return PaoKuHpbar