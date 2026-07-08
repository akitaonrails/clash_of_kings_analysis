--[[ 
    决战暗影岛:Buff图标
    @author: Awen
 ]]
local NA_BuffIcon = class("NA_BuffIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NA_BuffIcon.create(nodeSize, contentSize)
    local view = NA_BuffIcon.new(nodeSize)
    if view:initView(nodeSize, contentSize) then
        return view
    end

    return false
end

function NA_BuffIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    local halfWidth = nodeSize.width*0.5
    local halfHeight = nodeSize.height*0.5
    --背景
    local bg = CCLoadSprite:createSprite("new_iconBg.png")
    bg:setPosition(halfWidth, halfHeight)
    bg:setScale(0.8)
    self:addChild(bg)

    --图标
    local icon = CCLoadSprite:createSprite("dragonInfoBtn.png")
    icon:setPosition(halfWidth, halfHeight)
    icon:setScale(0.9)
    self:addChild(icon)

    self:updateView()
    return true
end

function NA_BuffIcon:onSceneChanged(sceneId)
    self:updateView()
end

function NA_BuffIcon:updateView()
    self:setVisible(SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD and PlayerInfoController:getServerType() ~= ServerType.SERVER_TERRITORIAL_WAR)
end

function NA_BuffIcon:touchEvent()
    local view = Drequire("game.NightArena.NA_BuffView").create()
    PopupViewController:addPopupInView(view)
end

return NA_BuffIcon