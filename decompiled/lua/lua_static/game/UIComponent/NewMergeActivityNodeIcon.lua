local NewMergeActivityNodeIcon = class("NewMergeActivityNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function NewMergeActivityNodeIcon.create(nodeSize, contentSize)
    local view = NewMergeActivityNodeIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then --设置view的尺寸属性
        return view
    end

    return false
end

function NewMergeActivityNodeIcon:initView(nodeSize, contentSize) --view初始化函数
    CCLoadSprite:call("loadDynamicResourceByName", "57374_face")
    self:setContentSize(nodeSize)
    local bg = CCLoadSprite:createSprite("msa_icon.png")
    bg:setPosition(nodeSize.width * 0.5, nodeSize.height * 0.5)
    bg:setScale(0.9)
    local bg2 = CCLoadSprite:createSprite("new_iconBg.png")
    bg2:setScale(0.8)
    bg2:setPosition(cc.p(nodeSize.width / 2, nodeSize.height / 2))
    self:addChild(bg2)
    self:addChild(bg)

    self:setVisible(false)
    self:checkVisible()
    return true
end

function NewMergeActivityNodeIcon:checkVisible()
    self:setVisible(false)
    local _controller = require("game.activity.MergeServerActivity.MergeServerController").getInstance()
    if _controller:isOpen() then
        self:setVisible(SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN)
    end
end

function NewMergeActivityNodeIcon:resetLuckyDayNode()
end

function NewMergeActivityNodeIcon:updateEvent()
end

function NewMergeActivityNodeIcon:onSceneChanged(sceneId)
    self:checkVisible()
end

function NewMergeActivityNodeIcon:touchEvent()
    local view = Drequire("game.activity.MergeServerActivity.MergeServerMainView"):create()
    PopupViewController:addPopupView(view)
end

return NewMergeActivityNodeIcon
