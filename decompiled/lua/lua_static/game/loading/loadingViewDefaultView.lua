local loadingViewDefaultView = class("loadingViewDefaultView", function()
    return cc.Layer:create()
end)

function loadingViewDefaultView:create( parent, params)
    local layer = loadingViewDefaultView.new()
    return layer:init(parent, params or {})
end

function loadingViewDefaultView:init( parent, params)
    local winsize = cc.Director:getInstance():getWinSize()
    local scalex = winsize.width / 640
    -- local scaley = winsize.height / 852

    local spName = "loading.png"
    local loadingStr = cc.UserDefault:getInstance():getStringForKey("loading_str", "")
    if loadingStr ~= "" then
        local name = self:getConfigLoadingSpName(loadingStr)
        if name ~= "" then
            spName = name
        end
    end
    
   local man = CCLoadSprite:call("createSprite", spName)
    
    local mansize = man:getContentSize()
    local anchorY = params.anchorY or 0.5
    man:setAnchorPoint(cc.p(0.5, anchorY))
    man:setPosition(cc.p(winsize.width * 0.5, winsize.height * anchorY))
    local manscaley = math.max(winsize.width / mansize.width, winsize.height / mansize.height)
    man:setScale(manscaley)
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
        logo:setScale(0.7)
    end
    self:addChild(logo)

    if spName == "newLoading_1.png" then
        logo:setVisible(false)
        local spLogo = CCLoadSprite:createSprite("logo_newLoading_1.png")
        if spLogo then
            self:addChild(spLogo)
            spLogo:setPosition(winsize.width / 2, winsize.height - 200)
        end
    end

    parent:addChild(self)

    return true
end

function loadingViewDefaultView:getConfigLoadingSpName(loadingStr)
    local serverId = cc.UserDefault:getInstance():getStringForKey("server_id_loading", "")
    if serverId == "" then
        return ""
    end
    serverId = tonumber(serverId)

    local vec = string.split(loadingStr, "|")
    for _, value in ipairs(vec) do
        local arr = string.split(value, ";")
        if #arr == 2 then
            local rangeStr = arr[1]
            local imageName = arr[2]
            
            -- 判断是否匹配
            local isMatch = false
            if string.find(rangeStr, "-") then
                -- 范围匹配
                local rangeParts = string.split(rangeStr, "-")
                if #rangeParts >= 2 then
                    local startZ = tonumber(rangeParts[1])
                    local endZ = tonumber(rangeParts[2])
                    isMatch = (serverId >= startZ and serverId <= endZ)
                end
            else
                -- 精确匹配
                isMatch = (tonumber(rangeStr) == serverId)
            end
            
            if isMatch == true then
                return imageName
            end
        end 
    end

    return ""
end
 
return loadingViewDefaultView