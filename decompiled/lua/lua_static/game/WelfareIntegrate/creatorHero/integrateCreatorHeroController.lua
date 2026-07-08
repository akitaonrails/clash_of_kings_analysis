local integrateCreatorHeroController = class("integrateCreatorHeroController")
integrateCreatorHeroController.__index = integrateCreatorHeroController

function integrateCreatorHeroController:ctor()
    return self
end

function integrateCreatorHeroController:setGuideOver(viewName)
    local CreatorHeroDataController = require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance()
    CreatorHeroDataController:setHasGuidedInView(viewName)
end

function integrateCreatorHeroController:getViewKey()
    return "integrateCreatorHero"
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateCreatorHeroController:checkOpen()
    -- dump("integrateCreatorHeroController:checkOpen+++")
    local CreatorHeroDataController = require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance()
    if not CreatorHeroDataController:isActivityOpen() then
        return false
    end
    if not CreatorHeroDataController.isInited then 
        CreatorHeroDataController.isInited = true
        CreatorHeroDataController:pullAllData()
    end
    self.isNeedGuideHand = CreatorHeroDataController:isCanGuideInView("Main")
    return true
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateCreatorHeroController:getTipsCount()
    local CreatorHeroDataController = require("game.WelfareIntegrate.creatorHero.CreatorHeroController").getInstance()
    if CreatorHeroDataController:isActivityOpen() then
        local redCount = atoi(CreatorHeroDataController.rewardNum)
        if not CreatorHeroDataController.hasShared then
            redCount = redCount + 1
        end
        return redCount
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function integrateCreatorHeroController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.creatorHero.integrateCreatorHeroView"):create(viewSize)
    return view
end

-- 必须实现的函数
function integrateCreatorHeroController:getObjName()
    return getLang("180203")  --180203=专属英雄
end

-- 必须实现的函数
function integrateCreatorHeroController:getObjIcon()
    local pic = "hero_head_43.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.9)
        spr:setPosition(-5,0)
    end
    return spr
end

return integrateCreatorHeroController

