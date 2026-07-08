local AnniversaryIcon = class("AnniversaryIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function AnniversaryIcon.create(iconSize, contentSize)
	local view = AnniversaryIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function AnniversaryIcon:initView(iconSize, contentSize)
	self.m_iconSize = iconSize
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.v_isOpen = false --FunOpenController:isOpen(FUN_ICON_UI_Gift)
	local btn = CCLoadSprite:call("createScale9Sprite","BG_danse02.png")
	-- CCCommonUtilsForLua:call("setButtonSprite", btn, "BG_danse02.png")
	btn:setContentSize(iconSize)

	btn:setPosition(cc.p(iconSize.width/2,iconSize.height/2))
	-- btn:addHandleOfControlEvent(handler(self,self.touchEvent), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	self:addChild(btn,-1)
	self:addBtnPar(btn)

	self:updateUI()
	return true
end

function AnniversaryIcon:onEnter()
	-- cclog("AnniversaryIcon:onEnter()")
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, GOLDEXCHANGE_LIST_CHANGE)
end

function AnniversaryIcon:setIconScale()
    self:setScale(0.75)
end

function AnniversaryIcon:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, GOLDEXCHANGE_LIST_CHANGE)
end

function AnniversaryIcon:getMgrIns(  )
	return require("game.LiBao.AnniversaryLibao.AnniversaryLibaoMgr").getInstance()
end

function AnniversaryIcon:updateUI()
	local aniIns = self:getMgrIns()
	local can_show = aniIns:isOpen()
	local libaos = aniIns:getSpecLibao()
	if libaos and #libaos == 1 and not self.m_delayTry then
		self.m_delayTry = true
		self:runAction(utils.getDelayAction(2,function (  )
			self:updateUI()
		end))
	end
	-- cclog("AnniversaryIcon:updateUI() %s %s",can_show,libaos and #libaos)
	self:setVisible(can_show)
	
	if can_show and not self.m_iconPic then
		CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
		local tPic = utils.getSafeSprite(aniIns:getLogoPng(),"ActivityBox_1.png")
		self:addChild(tPic)
		tPic:setPosition(cc.p(self.m_iconSize.width/2,self.m_iconSize.height/2))
		self.m_iconPic = tPic
	end
end

function AnniversaryIcon:addBtnPar(btn)
	local tmpStart = "ShowFire_"
	local tmpStart1 = "ShowFireUp_"
	local s9 = CCLoadSprite:call("createScale9Sprite","sel_general.png")
	
	local size = btn:getContentSize()
	utils.dump(size,"addBtnPar,,,")
	local s2 = cc.size(30 + size.width, 30 + size.height)
	s9:setPreferredSize(s2)
	s9:setPosition(cc.p(size.width/2, size.height/2))
    -- s9:setAnchorPoint(ccp(0.05, 0.15))
    s9:setTag(8000)
	btn:addChild(s9)
	for i = 1, 5 do
		local particle = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle:setPosition(ccp(size.width/2, -3))
        particle:setPosVar(ccp(size.width/2, 0))
        particle:setTag(8000 + i * 10 + 1)
		btn:addChild(particle)

		local particle1 = ParticleController:call("createParticle",tmpStart .. i, CCPointZero, size.width*0.3)
		particle1:setPosition(ccp(size.width/2, size.height-3))
        particle1:setPosVar(ccp(size.width/2, 0))
        particle1:setTag(8000 + i * 10 + 2)
		btn:addChild(particle1)

		local particle2 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle2:setPosition(ccp(0, size.height/2))
        particle2:setPosVar(ccp(0, size.height/2))
        particle2:setTag(8000 + i * 10 + 3)
		btn:addChild(particle2)

		local particle3 = ParticleController:call("createParticle",tmpStart1 .. i, CCPointZero, size.height*0.3)
		particle3:setPosition(ccp(size.width, size.height/2))
        particle3:setPosVar(ccp(0, size.height/2))
        particle3:setTag(8000 + i * 10 + 4)
		btn:addChild(particle3)
	end
end

function AnniversaryIcon:touchEvent()
	-- cclog("AnniversaryIcon:touchEvent,,,")
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	require("game.LiBao.AnniversaryLibao.AnniversaryLibaoMgr").getInstance():showAniLiBaoView()
	AppLibHelper:call("triggerEventPromotionForAdwords1", TriggerEventPromotionType.eTriggerEventPromotion_ClickOnGift)
end

function AnniversaryIcon:onSceneChanged(sceneId)
	-- Dprint('UiCompoentLuaLayer AnniversaryIcon:onSceneChanged')
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift)
	if self.v_isOpen and self:isVisible() == false then
		self:updateUI()
	end
end

return AnniversaryIcon