-- @Author: yanwei
-- @Date: 2021-03-05 15:36:48
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-05 15:36:48
-- 白金币幸运抽奖主界面入口

local LuckyPlatinumNodeIcon = class('LuckyPlatinumNodeIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function LuckyPlatinumNodeIcon.create( iconSize, contentSize )
    CCLoadSprite:call("loadDynamicResourceByName", "LuckyPlatinum_face")
	local node = LuckyPlatinumNodeIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function LuckyPlatinumNodeIcon:initView( iconSize, contentSize )
    self.control = require('game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumController'):getInstance()
	iconSize = cc.size(100, 100)
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)	

	self:setAnchorPoint(ccp(0.5, 0.5))
    self:setContentSize(iconSize)
    -- bg
    local bg = CCLoadSprite:call("createScale9Sprite", "Common666_new_iconBg_BG.png")
	if bg then 
		self:addChild(bg)
		bg:setPosition(cc.p(iconSize.width*0.5, iconSize.width*0.5))
    end
    
    local imgPath = self.control:getBigLuckIcon()
	local sf = CCLoadSprite:call("getSF",imgPath)
	if sf == nil then
		CCLoadSprite:call("doResourceByCommonIndex", 506, true)
		self.iconSpr = CCLoadSprite:call("createSprite","ativity_icon_beiyong.png")
	else
        self.iconSpr = CCLoadSprite:call("createSprite", imgPath)
	end	
	if self.iconSpr then
		CCCommonUtilsForLua:setSpriteMaxSize(self.iconSpr, iconSize.width, true)
		self.iconSpr:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
		self:addChild(self.iconSpr)
	end
	self:setVisible(true)
	return true
end

function LuckyPlatinumNodeIcon:checkVisible(  )
	-- body
	local open = self.control:checkOpen()
	self:checkOpen(open)
end

function LuckyPlatinumNodeIcon:touchEvent( ... )
	--点击
	local params = {}
	params.firstViewKey = "integrateLuckyPlatinum"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

function LuckyPlatinumNodeIcon:onSceneChanged(sceneId)
	--切换场景
	self:checkVisible()
end

-- function LuckyPlatinumNodeIcon:updateEvent()
-- 	-- 每秒执行
-- 	-- self:checkVisible()
-- end

function LuckyPlatinumNodeIcon:checkOpen(visible)
    self:setVisible(visible)
end

function LuckyPlatinumNodeIcon:onEnter(  )
    -- gNotifierCenter:listen(Events.LuckyPlatinumCheckOpen, self.checkOpen, self)
end

function LuckyPlatinumNodeIcon:onExit(  )
    -- gNotifierCenter:ignoreScore(self)
end

return LuckyPlatinumNodeIcon