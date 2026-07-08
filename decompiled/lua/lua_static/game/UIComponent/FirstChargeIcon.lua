--[[ 
	首充礼包入口
	2019.7.17	Awen
 ]]
local FirstChargeIcon = class("FirstChargeIcon", Drequire("game.UIComponent.CommonTouchScaleNode"))
local FirstChargeController = require("game.WelfareIntegrate.firstCharge.FirstChargeController").getInstance()

function FirstChargeIcon.create(iconSize, contentSize)
	if CCCommonUtilsForLua:isFunOpenByKey("first_recharge_activity") == false then
		return
	end
	if FirstChargeController:checkFunOpen() == false then
		return
	end
	
	local view = FirstChargeIcon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function FirstChargeIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
	self:setVisible(false)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift) and FirstChargeController:isShowIcon()
	return true
end

function FirstChargeIcon:onEnter()
	registerScriptObserver(self, self.updateUI, PAYMENT_COMMAND_RETURN)
	registerScriptObserver(self, self.closeIcon, "FirstChargeIcon:closeIcon")
end

function FirstChargeIcon:onExit()
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	unregisterScriptObserver(self, "FirstChargeIcon:closeIcon")
end

function FirstChargeIcon:updateUI()
	self:removeAllChildrenExceptTouchLayer()
	self:setVisible(false)

	if self.v_isOpen then
		local iconSize = self:getContentSize()
		local _pos = cc.p(iconSize.width*0.5+10, iconSize.height*0.5)

		local _iconSpr = Drequire("game.LiBao.LibaoExchangeCommonIcon").createByGiftList(FirstChargeController:getGiftList())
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

function FirstChargeIcon:touchEvent()
	local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "integrateFirstCharge"})
	PopupViewController:addPopupInView(view)
end

function FirstChargeIcon:onSceneChanged(sceneId)
	self.v_isOpen = FunOpenController:isOpen(FUN_ICON_UI_Gift) and FirstChargeController:isShowIcon()
	if self.v_isOpen and self:isVisible() == false then
		self:updateUI()
	end
end

function FirstChargeIcon:closeIcon()
	self:removeAllChildren()
end

return FirstChargeIcon