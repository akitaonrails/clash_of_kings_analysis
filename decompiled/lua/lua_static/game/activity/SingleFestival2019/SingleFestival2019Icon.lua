local superClass = require("game.LiBao.AnniversaryLibao.AnniversaryIcon")
local SingleFestival2019Icon = class("SingleFestival2019Icon", superClass)

function SingleFestival2019Icon.create(iconSize, contentSize)
	CCLoadSprite:call("loadDynamicResourceByName", "Single2019_face")
	local view = SingleFestival2019Icon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function SingleFestival2019Icon:getMgrIns(  )
	return require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance()
end

function SingleFestival2019Icon:touchEvent()
	SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
	self:getMgrIns():showMainView()
end

function SingleFestival2019Icon:updateUI()
	local aniIns = self:getMgrIns()
	local can_show = aniIns:isOpen() and not isCrossServerNow() and CCLoadSprite:call("loadDynamicResourceByName", "Single2019_face")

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

	self:setVisible(can_show)
end

return SingleFestival2019Icon