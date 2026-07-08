--[[
    AmazonActivityIcon
    亚马逊-icon
]]

local AmazonActivityIcon = class("AmazonActivityIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function AmazonActivityIcon.create(nodeSize, contentSize)
    local view = AmazonActivityIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end
end

function AmazonActivityIcon:initView(nodeSize, contentSize)
    if not CCCommonUtilsForLua:isFunOpenByKey("amazon_activity_support") then
        return false
    end

    if PlayerInfoController:getRegCountry() == "CN" or PlayerInfoController:getRegCountry() == "RU" or LocalController:call("getLanguageFileName") == "ru" then
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 209, true)

    self:registerEvents()
    self:setContentSize(nodeSize)
    
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
    if bg then 
        self:addChild(bg)
        bg:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
    end

    local spr = CCLoadSprite:createSprite("amazon_activity_icon_1.png")
    if spr then
        self:addChild(spr)
        spr:setPosition(cc.p(nodeSize.width*0.5, nodeSize.width*0.5))
        spr:setScale(0.70)
    end
    return true
end

function AmazonActivityIcon:onEnter()

end

function AmazonActivityIcon:onExit( )

end

function AmazonActivityIcon:registerEvents()

end

function AmazonActivityIcon:touchEvent()
    -- 新增打点
    LogController:postEventLog("AmazonActivityIconClick")
    
    local view = Drequire("game.activity.web.WebActivityView"):create(nil, "AmazonActivity")
    PopupViewController:addPopupInView(view)
end

function AmazonActivityIcon:onSceneChanged(sceneId)

end

return AmazonActivityIcon
