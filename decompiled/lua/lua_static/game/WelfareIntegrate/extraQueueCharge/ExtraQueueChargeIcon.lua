-- 额外队列活动入口
local ExtraQueueChargeIcon = class("ExtraQueueChargeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))

function ExtraQueueChargeIcon.create(iconSize, contentSize)
	local view = ExtraQueueChargeIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function ExtraQueueChargeIcon:initView(iconSize, contentSize)
	self.ctrl = require("game.WelfareIntegrate.extraQueueCharge.ExtraQueueChargeController").getInstance()

	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift) and self.ctrl:isOpen()
	if not self.v_isOpen then
		return false
	end
	self:setContentSize(iconSize)
	self:setVisible(false)
	return true
end

function ExtraQueueChargeIcon:onEnter()
	registerScriptObserver(self, self.updateUI, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self, self.closeIcon, "ExtraQueueChargeIcon:closeIcon")
end

function ExtraQueueChargeIcon:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	unregisterScriptObserver(self, "ExtraQueueChargeIcon:closeIcon")
end

function ExtraQueueChargeIcon:updateUI()
	self:removeAllChildrenExceptTouchLayer()
	self:setVisible(false)
	
	if self.v_isOpen then
		local iconSize = self:getContentSize()
		local _pos = cc.p(iconSize.width*0.5+10, iconSize.height*0.5)

		local _giftList = self.ctrl:getGiftList()
		local _iconSpr = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(_giftList)
		if _iconSpr then
			_iconSpr:setPosition(cc.p(iconSize.width*0.5+20, iconSize.height*0.5 - 10))
			self:addChild(_iconSpr)
			self:setVisible(true)

			for i = 0, 2 do
				local particle = ParticleController:call("createParticle", "England_"..i)
				if particle then
					particle:setPosition(_pos)
					self:addChild(particle)
				end
			end
		end
	end
end

function ExtraQueueChargeIcon:touchEvent()
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "extraQueueCharge"})
	PopupViewController:addPopupInView(view)
end

function ExtraQueueChargeIcon:onSceneChanged(sceneId)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift) and self.ctrl:isOpen()
	if self.v_isOpen and self:isVisible() == false then
		self:updateUI()
	end
end

function ExtraQueueChargeIcon:closeIcon()
	self:removeAllChildren()
end

return ExtraQueueChargeIcon