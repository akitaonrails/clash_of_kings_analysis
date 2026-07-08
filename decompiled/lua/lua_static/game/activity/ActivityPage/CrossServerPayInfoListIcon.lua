local CrossServerPayInfoListIcon = class("CrossServerPayInfoListIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function CrossServerPayInfoListIcon.create(nodeSize, contentSize)
	-- dump("CrossServerPayInfoListIcon.create ")
    if not isCrossServerNow() or GlobalData:call("shared"):getProperty("isDragonWarmUp") then --巨龙演武场不展示
        return false
    end
	local view = CrossServerPayInfoListIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function CrossServerPayInfoListIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setContentSize(nodeSize)  

	local spr = CCLoadSprite:call("createSprite", "Common666_new_iconBg_BG.png")
    spr:setAnchorPoint(cc.p(0.5, 0.5))
    spr:setPosition(cc.p(nodeSize.width / 2, nodeSize.height /2))
	self:addChild(spr)

	local sprBg = CCLoadSprite:call("createSprite", "daily_jazz.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 78, true)
    sprBg:setAnchorPoint(cc.p(0.5, 0.5))
    sprBg:setPosition(cc.p(nodeSize.width / 2, nodeSize.height /2))
	self:addChild(sprBg)
	return true
end

function CrossServerPayInfoListIcon:onEnter( )

end

function CrossServerPayInfoListIcon:onExit( )

end

function CrossServerPayInfoListIcon:touchEvent()
	local view = Drequire("game.activity.ActivityPage.CrossServerPayInfoView"):create()
	PopupViewController:addPopupView(view)
end

return CrossServerPayInfoListIcon
