local UIStatisticsIcon = class("UIStatisticsIcon", 
    function() return cc.Node:create() end
    )

function UIStatisticsIcon.create(nodeSize, contentSize)
    local view = UIStatisticsIcon.new() --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function UIStatisticsIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)

    local icon = CCLoadSprite:createSprite("icon_junshixiangqing.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    icon:setScale(0.8)

    local label = cc.Label:createWithSystemFont(getLang("5200278"), "Helvetica", 16, cc.size(0.0,0))
    label:setColor(cc.c3b(255, 255, 255))
    label:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 - 30)

    self:addChild(bg)
    self:addChild(icon)
    self:addChild(label)
        
    utils.attachBgToLabel(label)

    return true
end


function UIStatisticsIcon:touchEvent()
    local view = Drequire("game.worldCraft.battle.StatisticsView"):create()
    PopupViewController:addPopupInView(view)
end

function UIStatisticsIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

return UIStatisticsIcon