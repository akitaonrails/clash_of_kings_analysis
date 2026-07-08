local superClass = require("game.LiBao.AnniversaryLibao.AnniversaryIcon")
local BlackFriday2019Icon = class("BlackFriday2019Icon", superClass)

function BlackFriday2019Icon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance():getDynRes())
	local view = BlackFriday2019Icon.new(iconSize)
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function BlackFriday2019Icon:getMgrIns(  )
	return require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance()
end

function BlackFriday2019Icon:touchEvent()
	if not self:isVisible(  ) then
		return
	end
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	if FunOpenController:isUnlock("act_3type", true) then
		self:getMgrIns():accessNewTitleId(true)
		self:tryHideRedDot()
		self:getMgrIns():showMainView()
		LogController:sendUserBehaviorEvent("right", 1, "old3")
	end
end

function BlackFriday2019Icon:updateUI()
	local aniIns = self:getMgrIns()
	local can_show = aniIns:isIconOpen() and not isCrossServerNow() and CCLoadSprite:call("loadDynamicResourceByName", self:getMgrIns():getDynRes()) and FunOpenController:isShow("act_3type")

	self.m_delayTry = self.m_delayTry or 0
	if not can_show and self.m_delayTry < 100 then
		self:setVisible(can_show)
		self.m_delayTry = self.m_delayTry + 1
		self:runAction(utils.getDelayAction(5,function (  )
			self:updateUI()
		end))
		return
	end

	if can_show and not self.m_iconPic then
		
		local tPic,isdef = utils.getSafeSprite(aniIns:getLogoPng(),"ActivityBox_1.png")
		if not isdef then
			self:addChild(tPic)
			tPic:setPosition(cc.p(self.m_iconSize.width/2,self.m_iconSize.height/2))
			self.m_iconPic = tPic
		end
	end

	if can_show and self:getMgrIns():accessNewTitleId() then
		self:getRedDot():setVisible(true)
	else
		self:tryHideRedDot()
	end

	self:setVisible(can_show)
end

function BlackFriday2019Icon:tryHideRedDot(  )
	local redDot = self.m_redDot
	if redDot then
		redDot:setVisible(false)
	end
end

function BlackFriday2019Icon:getRedDot(  )
	local redDot = self.m_redDot
	if not redDot then
		redDot = utils.getExtendClass("redDot"):create()
		self:addChild(redDot)
		redDot:setVisible(false)
		redDot:setPosition(cc.p(self.m_iconSize.width-10,self.m_iconSize.height-10))
		self.m_redDot = redDot
	end
	return redDot
end

return BlackFriday2019Icon