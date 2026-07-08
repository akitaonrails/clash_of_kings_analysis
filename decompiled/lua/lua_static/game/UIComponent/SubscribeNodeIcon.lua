local SubscribeNodeIcon = class("SubscribeNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function SubscribeNodeIcon.create(iconSize, contentSize)
	if SubscribeNodeIcon.checkSubscribeCanBuy(nil) == false then
		return
	end
	local view = SubscribeNodeIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function SubscribeNodeIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)

	local subNode = cc.Node:create()
	self:addChild(subNode)
	subNode:setPosition(cc.p(iconSize.width*0.5, iconSize.height*0.5))
	subNode:setTag(999)
	subNode:setScale(0.9)

	local icon = CCLoadSprite:createSprite("subscribeIcon.png")
	if icon then
		subNode:addChild(icon)
	end
	for i = 0, 2 do
		local particle = ParticleController:call("createParticle", "England_"..i)
		if particle then
			subNode:addChild(particle)
		end
	end

	self:updateUI()
	return true
end

function SubscribeNodeIcon:updateUI()
	self:setVisible(false)
	local sceneId = SceneController:call("getCurrentSceneId")
	self:onSceneChanged(sceneId)
end

function SubscribeNodeIcon:touchEvent()
	require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance():OpenView()
end

function SubscribeNodeIcon:onSceneChanged(sceneId)
	self:setVisible(false)
	if sceneId == SCENE_ID_MAIN then
		if CCCommonUtilsForLua:isFunOpenByKey("subscribe") and self:checkSubscribeCanBuy() then
			if not FunBuildController:call("getInstance"):call("checkSpeBuildLock", SPE_BUILD_EXCHANGE_UI) then
				self:setVisible(true)
			end
		end
	end
end

function SubscribeNodeIcon:checkSubscribeCanBuy()
	if CCCommonUtilsForLua:isFunOpenByKey("subscribe_window") then
		local result, item = LiBaoController.getInstance():hasItemByType(300)
		local canBuy = false
		if result then
			local monthCardList = GlobalDataCtr.getMonthCardInfoList()
			if monthCardList and monthCardList[item.id] then
				local monthCardInfo = monthCardList[item.id]
				canBuy = not monthCardInfo:call("getBuy")
			end
		end
		return canBuy
	else
		return false
	end
end

return SubscribeNodeIcon