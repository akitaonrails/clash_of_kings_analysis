local DragonBattleDataIcon = class("DragonBattleDataIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DragonBattleDataIcon.create(nodeSize, contentSize)
    local beOpen = false
    if CCCommonUtilsForLua:call("isFunOpenByKey", "wa_data_on") then
        local serverType = GlobalData:call("shared"):getProperty("serverType")
        if serverType == ServerType.SERVER_DRAGON_BATTLE 
            or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL 
            or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
        then
            beOpen = true 
        end
    end
    if beOpen == false then
        return false
    end

    local view = DragonBattleDataIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonBattleDataIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)

    local icon = CCLoadSprite:createSprite("icon_junshixiangqing.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    icon:setScale(0.8)

    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("dragonDataBtn.png")
    if frame then icon:setSpriteFrame(frame) end

    local label = cc.Label:createWithSystemFont(getLang("52525385"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 203, 119))
    label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(icon)
    self:addChild(label)

    return true
end

function DragonBattleDataIcon:resetLuckyDayNode()
end

function DragonBattleDataIcon:updateEvent()

end

function DragonBattleDataIcon:touchEvent()
    -- local view = Drequire("game.dragonBattle.DragonBattleDataComparisonView"):create()
    local view = Drequire("game.dragonBattle.S10.command.DragonBattleCommandDataView"):create()
    PopupViewController:addPopupView(view)
end

return DragonBattleDataIcon
