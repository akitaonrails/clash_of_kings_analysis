local DragonStatisticsIcon = class("DragonStatisticsIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function DragonStatisticsIcon.create(nodeSize, contentSize)
    local beOpen = false
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DRAGON_BATTLE 
        or serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL
    then
        beOpen = true 
    end
    if beOpen == false then
        return false
    end

    local view = DragonStatisticsIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function DragonStatisticsIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)

    local icon = CCLoadSprite:createSprite("dragonInfoBtn.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("53139858"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(244, 203, 119))
    label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(icon)
    self:addChild(label)

    return true
end

function DragonStatisticsIcon:updateEvent()
end

function DragonStatisticsIcon:onSceneChanged()
    self:updateView()
end

function DragonStatisticsIcon:updateView()
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

function DragonStatisticsIcon:touchEvent()
    local view = Drequire("game.dragonBattle.S11.DragonStatisticsViewLua"):create()
    PopupViewController:addPopupView(view)
end

return DragonStatisticsIcon
