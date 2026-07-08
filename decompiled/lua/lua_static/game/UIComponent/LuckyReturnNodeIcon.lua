local LuckyReturnNodeIcon = class("LuckyReturnNodeIcon", function()
	return cc.Node:create()
end)


function LuckyReturnNodeIcon.create(iconSize, contentSize)
	local view = LuckyReturnNodeIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function LuckyReturnNodeIcon:initView(iconSize, contentSize)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	
	self:setContentSize(iconSize)
	self.luckyReturnSpr = CCLoadSprite:call("createSprite","icon_lucky_return.png")
	if self.luckyReturnSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.luckyReturnSpr, iconSize.width * 0.9, true)
		self.luckyReturnSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.luckyReturnSpr)
	end

	local sprBg = CCLoadSprite:call("createSprite", "shengdianBoard_03.png")
	if sprBg then
		sprBg:setPosition(cc.p(iconSize.width * 0.5, 8))
		self:addChild(sprBg)
	end

	self.label = cc.Label:createWithSystemFont(getLang("176182"), "Helvetica", 16, cc.size(0.0,0))
	if self.label then
		self.label:setColor(cc.c3b(255, 250, 230))
		self.label:setPosition(sprBg:getPosition())
		self:addChild(self.label)
	end
	self.m_sceneId = SceneController:call("getCurrentSceneId")
	self:updateUI(self.m_sceneId)
	return true
end

function LuckyReturnNodeIcon:updateUI()
	if self.m_sceneId ~= SCENE_ID_MAIN then
		self:removeChildByTag(1051)
		self:setVisible(false)
		return
	end

	local showEntrance = cc.UserDefault:getInstance():getBoolForKey("show_lucky_return_entrance", false)
	if not showEntrance then
		self:removeChildByTag(1051)
		self:setVisible(false)
		return
	end
	local now = LuaController:call("getTimeStamp")
	-- local lastTime = cc.UserDefault:getInstance():getIntegerForKey("last_lucky_return_guide_time", now)
	-- if now - lastTime > 7 * 24 * 60 * 60 then -- 显示七天
	-- 	self:setVisible(false)
	-- 	return
	-- end
	local ctl = ToNewServerController.getInstance()
	if ctl.status == 4 and ctl.chooseEndTime >= now then
		self:setVisible(true)
		local endtime = (ctl.chooseEndTime - now)/1000
		self.label:setString(CC_SECTOA(endtime))
	else
		self:removeChildByTag(1051)
		self:setVisible(false)
	end
end

function LuckyReturnNodeIcon:showGuide( )
	self:removeChildByTag(1051)
	local spr = CCLoadSprite:createSprite("UI_hand.png")
	spr:setAnchorPoint(ccp(0,0))
	self:addChild(spr)
	spr:setTag(1051)
	local iconSize = self:getContentSize()
	spr:setPosition(ccp(iconSize.width,iconSize.height))

  	local moveBy1 = cc.MoveTo:create(0.5, ccp(60, 100))
  	local moveBy2 = cc.MoveTo:create(0.5, ccp(30, 50))
  	local seq = cc.Sequence:create(moveBy1,moveBy2,nil)
  	spr:runAction(CCRepeatForever:create(seq))
  	CCSafeNotificationCenter:unregisterScriptObserver(self,"LuckyReturnNodeIcon.showGuide")
end

function LuckyReturnNodeIcon:onEnter( )
	local function show(ref)
		self:showGuide()
	end
	local handler = self:registerHandler(show)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "LuckyReturnNodeIcon.showGuide")

end

function LuckyReturnNodeIcon:onExit(  )
	self:removeChildByTag(1051)
	dump("hxq LuckyReturnNodeIcon:onExit")
	CCSafeNotificationCenter:unregisterScriptObserver(self,"LuckyReturnNodeIcon.showGuide")
end

function LuckyReturnNodeIcon:touchEvent()
	self:removeChildByTag(1051)
	local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")
	local isSpeAct, endTime = DailyActivityManager.getSpecialActivityEndtime("57241")
	if endTime > 0 then 
		local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.ToNewServerChooseView_V2"):create()
		PopupViewController:addPopupInView(view)
	end
end

function LuckyReturnNodeIcon:onSceneChanged(sceneId)
	self.m_sceneId = sceneId
	self:updateUI(sceneId)
end

function LuckyReturnNodeIcon:updateEvent()
	self:updateUI()
end

return LuckyReturnNodeIcon