loadingui = class("loadingui", function()
    return cc.Layer:create()
end)

function loadingui:create( parent)
    local layer = loadingui.new()
    return layer:init(parent)
end

function loadingui:init( parent)
    local winsize = cc.Director:getInstance():getWinSize()

    local scalex = winsize.width / 640
    local man = CCLoadSprite:call("createSprite", "loading.png")
    local mansize = man:getContentSize()

    man:setAnchorPoint(cc.p(0.5, 1))
    man:setPosition(cc.p(winsize.width * 0.5, winsize.height))
    man:setScale(winsize.height / mansize.height)

    self:addChild(man)

    local p1 = ParticleController:call("createParticle", "weijing1")
    p1:setPositionX(winsize.width * 0.99)
    p1:setPositionY(winsize.height * 1.013)
    local p2 = ParticleController:call("createParticle", "weijing2")
    p2:setPositionX(winsize.width * 0.520)
    p2:setPositionY(winsize.height * 0.102)
    local p3 = ParticleController:call("createParticle", "weijing3")
    p3:setPositionX(winsize.width * 1.075)
    p3:setPositionY(winsize.height * 1.016)
    local p4 = ParticleController:call("createParticle", "weijing4")
    p4:setPositionX(winsize.width * 0.99)
    p4:setPositionY(winsize.height * 0.111)
    p1:setScale(scalex)
    p2:setScale(scalex)
    p3:setScale(scalex)
    p4:setScale(scalex)
    self:addChild(p1)
    self:addChild(p2)
    self:addChild(p3)
    self:addChild(p4)
    local logo = nil
    if GlobalDataCtr.isGoogleGreen() then
        logo = CCLoadSprite:createSprite("logo_google_green.png")
    else
        local lan = CCCommonUtilsForLua:call("getLanguage")
        if lan == "zh_CN" or lan == "zh_TW" then
            logo = CCLoadSprite:call("createSprite", "logo_only.png")
        elseif lan == "vi" then
            CCLoadSprite:call("doResourceByCommonIndex", 7, true)
            logo = CCLoadSprite:call("createSprite", "logo_vietnam.png")
        else
            logo = CCLoadSprite:call("createSprite", "logo.png")
        end
    end
    logo:setAnchorPoint(cc.p(0.5, 0))
    logo:setPosition(cc.p(winsize.width * 0.5, 180))
    if CCCommonUtilsForLua:isPad() then
        logo:setPosition(cc.p(winsize.width * 0.5, 180))
        logo:setScale(0.7)
    end
    self:addChild(logo)

    parent:addChild(self)
    return true
end