local HeroForcedConfessionAni = class("HeroForcedConfessionAni", function()
        return cc.Node:create() 
    end
)

HeroForcedConfessionAni.__index = HeroForcedConfessionAni

function HeroForcedConfessionAni:create()
    local HeroForcedConfessionAni = HeroForcedConfessionAni.new()
    if HeroForcedConfessionAni:initNode() == false then
        return nil
    end
    return HeroForcedConfessionAni
end

function HeroForcedConfessionAni:initNode()
    local check = DynamicResourceController2:call("checkDynamicResource", "newHero")
    if check == false then
        return false
    end

    local exist = CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero")
    if exist then
        return false
    end

    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    
    local ani = cc.Node:create()
    self:addChild(ani)

    self.spr = CCLoadSprite:createSprite("hero_forceConfession.png")
    self.spr:setPosition(cc.p(0,0))
    self.spr:setAnchorPoint(cc.p(0.5,0.7))
    ani:addChild(self.spr)
    ani:setPosition(cc.p(150, -150))
    ani:setScale(1.5)

    local dt = 0.25
    local moveTo = cc.MoveTo:create(dt, cc.p(0,0))
    local scaleTo = cc.ScaleTo:create(dt, 1.0, 1.0)
    local actionSpawn = cc.Spawn:create(moveTo,scaleTo)

    local function addParticle()
        for i=0,2 do
            local particle = ParticleController:call("createParticle", "HeroIron_"..tostring(i))
            if particle ~= nil then
                self:addChild(particle)
                particle:setPosition(cc.p(0, -20))
            end
        end
    end
    local callback = cc.CallFunc:create(addParticle)
    local delayTime = cc.DelayTime:create(1.0)

    local function sprFade()
        if self.spr then
            local fadeOut = cc.FadeOut:create(1.0)
            local action = cc.Sequence:create(fadeOut)
            self.spr:runAction(action)
        end
    end
    local callback1 = cc.CallFunc:create(sprFade)
    local delayTime1 = cc.DelayTime:create(1.0)

    local function removeSelf()
        if self and self:getParent() then
            self:delayRemoveFromParent()
        end 
    end
    local callback2 = cc.CallFunc:create(removeSelf)
    local action = cc.Sequence:create(actionSpawn,callback,delayTime,callback1,delayTime1,callback2)
    ani:runAction(action)

    return true
end

return HeroForcedConfessionAni
