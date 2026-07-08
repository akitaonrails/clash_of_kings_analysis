local integrateShadowAppear = class("integrateShadowAppear", cc.Layer)

function integrateShadowAppear:ctor(data)
    self.data = data
    self:initSpine()
    self:initLayer()
end

function integrateShadowAppear:initSpine()
    self.json = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.data.id, "appear")
	self.atlas = "sk_shadow_dragon_appear.atlas"

    if self.json == "" then 
        self.json = "sk_shadow_dragon_appear.json" 
    else
        self.json = self.json .. ".json"
    end
end

function integrateShadowAppear:initLayer()
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_GUIDE)
    layer:addChild(self)

    self.spr_frame = CCLoadSprite:call("createSprite", "red_frame.png")
    
    local winSize = cc.Director:getInstance():getIFWinSize()
    self.spr_frame:setPosition(winSize.width / 2, winSize.height / 2)
    self:setContentSize(winSize)
    self:addChild(self.spr_frame)

    local size = self.spr_frame:getContentSize()
    local sx = winSize.width / size.width
    local sy = winSize.height / size.height
    self.spr_frame:setScaleX(sx)
    self.spr_frame:setScaleY(sy)

    self:runAnimation()
    self:showSpine(winSize.width / 2, winSize.height * 2 / 3)
end

function integrateShadowAppear:runAnimation( )
    local fadeIn   = cc.FadeIn:create(1)
    local fadeOut  = cc.FadeOut:create(1)
    local sequence = cc.Sequence:create(fadeIn, fadeOut)
    local action   = cc.RepeatForever:create(sequence)
    self.spr_frame:runAction(action)
end

function integrateShadowAppear:showSpine(x, y)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local jsonFile = string.join("", rootPath, self.json)
    local atlasFile = string.join("", rootPath, self.atlas)
    
    local spineObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
    local function animationCallback(event)
        if event.type == "complete" then
            self:closeSelf()
        elseif event.type == "event" then
            self:showWords(x, y)
        end
    end
    spineObj:registerSpineEventHandler(animationCallback, spEventType.SP_ANIMATION_COMPLETE)
    spineObj:registerSpineEventHandler(animationCallback, spEventType.SP_ANIMATION_EVENT)
    spineObj:setPosition(x, y)
    spineObj:setAnimation(0, "animation", false)		
    self:addChild(spineObj)
end

function integrateShadowAppear:showWords(x, y)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local path = string.join("", rootPath, "dresource/skinparticle/")
    local ppath = string.join("", path, "boss_shadow_dragon.plist")

    local particle = ParticleController:call("createParticleForLua", ppath)
    particle:setPosition(x, y)
    self:addChild(particle)

    local warningTip = getLang("52045084", self.data.name)
    local label = cc.Label:createWithSystemFont(warningTip, "Helvetica", 24, cc.size(300, 0))   
    label:setColor(cc.c3b(255, 35, 35))
    label:setAnchorPoint(ccp(0, 1))
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    label:setPosition(ccp(x - 50, y + 50))
    self:addChild(label)
end

function integrateShadowAppear:closeSelf()
    self:removeFromParent()
end

function integrateShadowAppear:onExit()

end

return integrateShadowAppear