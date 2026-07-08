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
    local scaley = winsize.height / 852
    local picName = "loading.png"
    if GlobalDataCtr.checkIsGreenServer() then
        local sf = CCLoadSprite:call("getSF", "loading_green.png")
        if sf then
            picName = "loading_green.png"
        end
    end
    local man = CCLoadSprite:call("createSprite", picName)
    local mansize = man:getContentSize()
    man:setAnchorPoint(cc.p(0.5, 1))
    man:setPosition(cc.p(winsize.width * 0.5, winsize.height))
    local manscaley = winsize.height / mansize.height
    man:setScale(manscaley)
    if man:getPositionX() > mansize.width * man:getAnchorPoint().x * man:getScaleX() then
        man:setPositionX((mansize.width - 17) * man:getAnchorPoint().x * man:getScaleX())
    end
    self:addChild(man)

    local posx = winsize.width * 0.5
    local posy = winsize.height * 0.03

    -- local headplist = "LoadingNewgirl_"
    -- for i=0,9 do
    -- print "40"
    --     local parfile = ParticleController:call("createParticle", tostring(headplist .. tostring(i)))
    --     parfile:setPositionX(posx)
    --     if i == 3 then
    --         parfile:setPositionX(0)
    --     end
    --     parfile:setPositionY(posy)
    --     parfile:setScale(scalex)
    --     self:addChild(parfile)
    -- end

    local p1 = ParticleController:call("createParticle", "zhongshiji1")
    p1:setPositionX(winsize.width * 0.469)
    p1:setPositionY(winsize.height * 0)
    local p2 = ParticleController:call("createParticle", "zhongshiji2")
    p2:setPositionX(winsize.width * 0.5)
    p2:setPositionY(-250 * scalex)
    local p3 = ParticleController:call("createParticle", "zhongshiji3")
    p3:setPositionX(winsize.width * 0.469)
    p3:setPositionY(winsize.height * 0.048)
    local p4 = ParticleController:call("createParticle", "zhongshiji4")
    p4:setPositionX(winsize.width * 0.469)
    p4:setPositionY(winsize.height * 0.035)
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