-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘 主页面入口

local LuckyPlatinumV2NodeIcon = class('LuckyPlatinumV2NodeIcon', Drequire("game.UIComponent.CommonTouchScaleNode"))

function LuckyPlatinumV2NodeIcon.create( iconSize, contentSize )
    CCLoadSprite:call("loadDynamicResourceByName", "LuckyPlatinum_face")
	local node = LuckyPlatinumV2NodeIcon.new(iconSize)
	if node:initView(iconSize, contentSize) then
		return node
	end
end

function LuckyPlatinumV2NodeIcon:initView( iconSize, contentSize )
    self.control = require('game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2Mgr'):getInstance()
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

function LuckyPlatinumV2NodeIcon:checkVisible(  )
	-- body
	local open = self.control:checkOpen()
	self:checkOpen(open)
end

function LuckyPlatinumV2NodeIcon:touchEvent( ... )
	--点击
	local params = {}
	params.firstViewKey = "integrateLuckyPlatinumV2"
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
	PopupViewController:addPopupInView(view)
end

function LuckyPlatinumV2NodeIcon:onSceneChanged(sceneId)
	--切换场景
	self:checkVisible()
end

function LuckyPlatinumV2NodeIcon:checkOpen(visible)
    self:setVisible(visible)
end

return LuckyPlatinumV2NodeIcon