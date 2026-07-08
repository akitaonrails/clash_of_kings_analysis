local ChangeServerNodeIcon = class("ChangeServerNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ChangeServerNodeIcon.create(nodeSize, contentSize)
    local view = ChangeServerNodeIcon.new(nodeSize) --get Node
    if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
        return view
    end

    return false
end

function ChangeServerNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    local bg = CCLoadSprite:createSprite("allianceRecruitIcon.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    bg:setScale(0.9)
    self:addChild(bg)
    return true
end

function ChangeServerNodeIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	else
		self:setVisible(true)
	end
end

function ChangeServerNodeIcon:touchEvent()
	local view = Drequire("game.CommonPopup.ChangeServer.ChangeServerDescView"):create()
	PopupViewController:addPopupInView(view)
end

return ChangeServerNodeIcon