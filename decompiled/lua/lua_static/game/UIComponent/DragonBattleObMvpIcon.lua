local DragonBattleObMvpIcon = class("DragonBattleObMvpIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DragonBattleObMvpIcon.create(nodeSize, contentSize)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if (serverType == ServerType.SERVER_DRAGON_BATTLE  or serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR)
        and CCCommonUtilsForLua:isFunOpenByKey("wr_new_ob_mvp")
        and GlobalData:call("shared"):getProperty("obing") then
        
    else
        return false
    end

    local view = DragonBattleObMvpIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonBattleObMvpIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)

    local icon = CCLoadSprite:createSprite("icon_junshixiangqing.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 )
    icon:setScale(0.8)

    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("dragonObMvpEntryIcon.png")
    if frame then icon:setSpriteFrame(frame) end

    local label = cc.Label:createWithSystemFont(getLang("9711067"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(255, 255, 255))
    label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(icon)
    self:addChild(label)
    
    return true
end

function DragonBattleObMvpIcon:resetLuckyDayNode()
end

function DragonBattleObMvpIcon:updateEvent()

end

function DragonBattleObMvpIcon:touchEvent()
    Dprint("DragonBattleObMvpIcon:touchEvent")
    local view = Drequire("game.dragonBattle.DragonBattleObMvpCmpView"):create()
    PopupViewController:addPopupView(view)
end

return DragonBattleObMvpIcon