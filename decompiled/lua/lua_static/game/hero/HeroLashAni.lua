local HeroLashAni = class("HeroLashAni", function()
        return cc.Node:create() 
    end
)

HeroLashAni.__index = HeroLashAni

function HeroLashAni:create()
	local heroLashAni = HeroLashAni.new()
	if heroLashAni:initNode() == false then
		return nil
	end
  	return heroLashAni
end

function HeroLashAni:initNode()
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
    local dt = 0.07
    local function addParticle()
        local particle = ParticleController:call("createParticle", "Heroblood")
        if particle ~= nil then
            ani:addChild(particle)
            particle:setPosition(cc.p(50, 50))
        end
    end
    local function addParticle1()
        local particle = ParticleController:call("createParticle", "Heroblood")
        if particle ~= nil then
            ani:addChild(particle)
            particle:setPosition(cc.p(-50, -50))
        end
    end
    local callback = cc.CallFunc:create(addParticle)
    local callback1 = cc.CallFunc:create(addParticle1)
    local delayTime = cc.DelayTime:create(dt)
    local delayTime1 = cc.DelayTime:create(dt * 3)
    local scaleX = cc.ScaleBy:create(0, -1, 1)
    local parAnimation = cc.Sequence:create(callback,delayTime,callback1,delayTime1,scaleX)

    local frameTable = {}
    for i=1,3 do
        local frame = CCLoadSprite:call("loadResource", "hero_wiping_"..tostring(i)..".png")
        frameTable[i] = frame
    end
    local spr = CCLoadSprite:call("createSprite", "hero_wiping_1.png")

    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, dt)
    local frameAnimate = cc.Animate:create(frameAnimation)
    local animation = cc.Spawn:create(frameAnimate,parAnimation)

    local function removeSelf()
        if self and self:getParent() then
            self:delayRemoveFromParent()
        end
    end
    local callback2 = cc.CallFunc:create(removeSelf)

    local action = cc.Sequence:create(cc.Repeat:create(animation, 3),cc.DelayTime:create(dt * 4),callback2)
    spr:runAction(action)
    ani:addChild(spr)

	return true
end

return HeroLashAni
