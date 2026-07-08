local FeedBackNodeIcon = class("FeedBackNodeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function FeedBackNodeIcon.create(nodeSize, contentSize)
    if CCCommonUtilsForLua:isFunOpenByKey("player_feedback") == false then
        return false
    end
	local view = FeedBackNodeIcon.new(nodeSize) --get Node
	if view:initView(nodeSize, contentSize) then  --设置view的尺寸属性
		return view
	end

	return false
end

function FeedBackNodeIcon:initView(nodeSize, contentSize)  --view初始化函数
	self:setContentSize(nodeSize)  
	self:setVisible(false)  --设置刷新页面为false

	-- testFBIcon_h
	local bg = CCLoadSprite:createSprite("Common666_new_iconBg_BG.png")
    bg:setPosition(nodeSize.width*0.5, nodeSize.height*0.5)
    self:addChild(bg)

    local icon = CCLoadSprite:createSprite("testFBIcon_h.png")
    icon:setPosition(nodeSize.width*0.5, nodeSize.height*0.5 + 10)
    icon:setScale(0.8)
    self:addChild(icon)
    
	--addTestLayerColor(self)
	self.beVisible = false
	self:checkFeedBackState()

	-- 测试代码
	-- FeedBackController = Drequire("game.FeedBack.FeedBackController").new()			--灰度逻辑处理
	-- FeedBackController:init()
	return true
end

function FeedBackNodeIcon:onEnter()
	registerScriptObserver(self, self.checkFeedBackState, FeedBackController.beNotifyKey)
	registerScriptObserver(self, self.checkFeedBackState, "msg_feed_back_view_update")
	

end

function FeedBackNodeIcon:onExit()
	unregisterScriptObserver(self, FeedBackController.beNotifyKey)
	unregisterScriptObserver(self, "msg_feed_back_view_update")
end

function FeedBackNodeIcon:touchEvent()
	if self.m_info then
		local view = Drequire("game.FeedBack.FeedBackView"):create(self.m_info)
		PopupViewController:addPopupView(view)
	end
end


function FeedBackNodeIcon:checkFeedBackState()
	-- dump("FeedBackNodeIcon:checkFeedBackState ~~~~~~~~")
	local info = FeedBackController:getFeedBackInfo()
	if info == nil then
		self:setVisible(false)
		return
	end

	local keyList = {}
	for key, num in pairs(info) do
		keyList[#keyList + 1] = key
	end

	local data = FeedBackController:checkFeedBackState(keyList)
	if data == nil then
		self:setVisible(false)
		return
	end
	-- data.hasSuggestNum = info[data.id]
	self.m_info = data
	
	self.beVisible = true
	self:setVisible(true)
end

function FeedBackNodeIcon:onSceneChanged(sceneId)
	if sceneId == SCENE_ID_WORLD then
		self:setVisible(false)
	elseif self.beVisible == true then
		self:setVisible(true)
	end
end

return FeedBackNodeIcon