--[[
    HeroAwakeShowView
    英雄觉醒动画界面
]]

local HeroAwakeStateDialog = {
    [-1] = "683455", -- （未觉醒）
    [0]  = "683456", -- （觉醒完成）
    [1]  = "683457", -- （1阶完成）
    [2]  = "683458", -- （2阶完成）
}

local ShowType = {
    PreShow = 1, -- 未觉醒展示预览
    AwakeShow = 2, -- 0觉展示效果
}

local HeroManager = require("game.hero.HeroManager")

local HeroAwakeShowView = class("HeroAwakeShowView", PopupBaseView)

function HeroAwakeShowView:create(heroId, showType)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")

    local view = HeroAwakeShowView.new()
    Drequire("game.hero.Awaken.AwakeView.HeroAwakeShowView_ui"):create(view, 0)
    if view:initView(heroId, showType) then
        return view
    end
end

function HeroAwakeShowView:initView(heroId, showType)
    self.m_heroId = heroId
    self.showType = showType
    local heroList = HeroManager:getHeroInfo()
    self.m_heroInfo = heroList and heroList[self.m_heroId]

    if not self.m_heroInfo then
        return false
    end

    self.m_awakeConfig = HeroManager.getHeroAwakeConfig(self.m_heroId, HeroAwakeLevel.LV_0)
    if not self.m_awakeConfig then
        return false
    end

    if self.showType == ShowType.PreShow then
        self.ui.m_nodePreAwake:setVisible(true)
        self.ui.m_okBtn:setVisible(false)
        self:addHeroBody()
        self:showPreFinishAni()
    else
        self.ui.m_nodeShowAwake:setVisible(true)
        self.ui.m_okBtn:setVisible(false)
        self.ui.m_heroBody:setScale(0)
        self:addHeroBody()
        self:showHeroBodyAni()
    end
    
    return true
end

function HeroAwakeShowView:createHeroBg(bg)
    self.ui.m_heroBgNode:removeAllChildren()
    local picBg = CCLoadSprite:call("createScale9Sprite", bg .. ".png")
    if picBg then
        local winSize = cc.Director:getInstance():getIFWinSize()
        if CCCommonUtilsForLua:isIosAndroidPad() then
            winSize = cc.size(640, 852)
        end
        local picSize = picBg:getContentSize()
        local scale = math.max(winSize.width / picSize.width, winSize.height / picSize.height)
        picBg:setScale(scale)
        self.ui.m_heroBgNode:addChild(picBg)
    end
end

function HeroAwakeShowView:addHeroBody()
   -- 英雄半身像
   self.ui.m_heroBody:removeAllChildren()
   local winSize = cc.Director:getInstance():getIFWinSize()
   local spriteHero = nil
   local bg = nil
   if self.showType == ShowType.PreShow then 
        spriteHero = self:createHeroSpine(self.m_heroId, winSize.height, self.m_awakeConfig.awake_skin)
   else
        spriteHero = HeroManager.createHeroBody(self.m_heroId, winSize.height, true, true)
   end
   if spriteHero then
        self.ui.m_heroBody:addChild(spriteHero)
   end
end

function HeroAwakeShowView:showHeroBodyAni()
    local scale1 = cc.ScaleTo:create(0.3, 1.1)
    local scale2 = cc.ScaleTo:create(0.2, 1)
    local callBack = function ()
        self:playEffect()
    end
    local callfunc = cc.CallFunc:create(callBack)
    local seq =  cc.Sequence:create(scale1, scale2, callfunc)
    self.ui.m_heroBody:runAction(seq)
end

function HeroAwakeShowView:showPreFinishAni()
    local delay = cc.DelayTime:create(2.0)
    local scale1 = cc.ScaleTo:create(0.3, 1.1)
    local scale2 = cc.ScaleTo:create(0.2, 1)
    local callBack = function ()
        self.ui.m_okBtn:setVisible(true)
    end
    local callfunc = cc.CallFunc:create(callBack)
    local seq =  cc.Sequence:create(delay, scale1, scale2, callfunc)
    self.ui.m_nodePreAwake:runAction(seq)
end

function HeroAwakeShowView:playEffect()
    -- 播放动画
    self.ui.m_effectNode:setPosition(0, -250)
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = table.concat({rootPath, "sk_hero_awake_spine.atlas"})  -- "sk_hero_awake_spine.atlas"}) 
    local skin_json = table.concat({rootPath, "hero_awake_spine.json"})  -- "hero_awake_spine.json"})
    
    if not self.m_animationObj then
        if cc.FileUtils:getInstance():isFileExist(skin_file) and cc.FileUtils:getInstance():isFileExist(skin_json) then            
            self.m_animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if self.m_animationObj then
                self.m_animationObj:setAnimation(0, "animation", false)
                self.ui.m_effectNode:addChild(self.m_animationObj)
                self.m_animationObj:setPosition(ccp(self.m_awakeConfig.posX, self.m_awakeConfig.posY))
                self.m_animationObj:setScale(self.m_awakeConfig.scale)
            end
        end
    else
        self.m_animationObj:setToSetupPose()
        self.m_animationObj:setAnimation(0, "animation", false)
        self.m_animationObj:setPosition(ccp(self.m_awakeConfig.posX, self.m_awakeConfig.posY))
        self.m_animationObj:setScale(self.m_awakeConfig.scale)
    end

    local callBack1 = function ()
        self:spineEventHandler()
    end
    local callBack2 = function ()
        local scale1 = cc.ScaleTo:create(0.3, 1.1)
        local scale2 = cc.ScaleTo:create(0.2, 1)
        local callBack = function ()
            self.ui.m_okBtn:setVisible(true)
        end
        local callfunc = cc.CallFunc:create(callBack)
        local seq =  cc.Sequence:create(scale1, scale2, callfunc)
        self.ui.m_nodeShowAwake:runAction(seq)
    end
    
    local delay1 = cc.DelayTime:create(2.3)
    local callfunc1 = cc.CallFunc:create(callBack1)
    local delay2 = cc.DelayTime:create(1.0)
    local callfunc2 = cc.CallFunc:create(callBack2)
    local seq =  cc.Sequence:create(delay1, callfunc1, delay2, callfunc2)
    self:runAction(seq)
end

function HeroAwakeShowView:spineEventHandler()
    -- 加载英雄动画
    self.ui.m_heroBody:setVisible(false)
    self.ui.m_awakeHeroBody:setVisible(true)
    self.ui.m_awakeHeroBody:removeAllChildren()
    local winSize = self:getContentSize()
    local heroBody = self:createHeroSpine(self.m_heroId, winSize.height, self.m_awakeConfig.awake_skin)
    if heroBody then
        self.ui.m_awakeHeroBody:addChild(heroBody)
        heroBody:setOpacity(120)
        heroBody:runAction(cc.FadeIn:create(0.2))
    end
end

function HeroAwakeShowView:createHeroSpine(heroId, height, _skinId)
    local spriteHero = nil
    local hero_spine = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "hero_spine")
    local heroBg = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "heroBg")
    if hero_spine and hero_spine ~= "" then
        local spine = splitString(hero_spine, "|")
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_json = rootPath..tostring(spine[1])..".json"
        local skin_file = rootPath..tostring(spine[2])..".atlas"
        local scale = spine[5] and atoi(spine[5]) or 1
        if cc.FileUtils:getInstance():isFileExist(skin_json) then
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setAnimation(0, "animation", true)
                animationObj:setContentSize(cc.size(640, 1136))
                animationObj:setScale(scale)
                spriteHero = animationObj
            end
        end
    else
        CCLoadSprite:call("loadDynamicResourceByName", string.format("hero_skin_%s", heroId))
        local _hero = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", _skinId, "hero")
        local heroBodyName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", _hero)
        spriteHero = CCLoadSprite:createSprite(string.format("%s.png", heroBodyName))
        if spriteHero then
            spriteHero:setAnchorPoint(cc.p(0.5, 0))
        end
    end

    self:createHeroBg(heroBg)

    if height and spriteHero then
        -- 固定英雄高度为700
        local heroHeight = spriteHero:getContentSize().height 
        if heroHeight <= 512 then
        	heroHeight = 500
        end
        spriteHero:setScale((height)/heroHeight)
    end
    return spriteHero
end


function HeroAwakeShowView:onEnter()

end

function HeroAwakeShowView:onExit()

end

function HeroAwakeShowView:onClickOK()
    PopupViewController:call("removePopupView", self)
    if self.showType == ShowType.PreShow then
        local view = Drequire("game.hero.Awaken.AwakeView.HeroAwakeView"):create(self.m_heroId)
        PopupViewController:call("addPopupInView", view)
    end
end

function HeroAwakeShowView:onCloseClick()
    PopupViewController:call("removePopupView", self)
end

return HeroAwakeShowView