local DragonBattleRecordIcon = class("DragonBattleRecordIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DragonBattleRecordIcon.create(nodeSize, contentSize)
    local beOpen = false
    if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_record_on") then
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

    local view = DragonBattleRecordIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonBattleRecordIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)

    local icon = CCLoadSprite:createSprite("icon_junshixiangqing.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("5200277"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 203, 119))
    label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(icon)
    self:addChild(label)
    
    return true
end

function DragonBattleRecordIcon:resetLuckyDayNode()
end

function DragonBattleRecordIcon:updateEvent()

end

function DragonBattleRecordIcon:touchEvent()
    Dprint("DragonBattleRecordIcon:touchEvent")
    local view = Drequire("game.dragonBattle.DragonBattleRecordView"):create()
    PopupViewController:addPopupView(view)
end

return DragonBattleRecordIcon