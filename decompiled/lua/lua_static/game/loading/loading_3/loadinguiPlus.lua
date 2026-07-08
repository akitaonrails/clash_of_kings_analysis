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