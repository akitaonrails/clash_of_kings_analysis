--主题导航 列王之旅卡集
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local JourneyOfKingCardPage = class("JourneyOfKingCardPage", cc.Layer)



function  JourneyOfKingCardPage:ctor()
   self.ctrl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
end

function JourneyOfKingCardPage:create(config)
	local view = JourneyOfKingCardPage.new()
	Drequire("game.ThemeGuide.JourneyOfKingCardPage_ui"):create(view,0,viewSize)
	if view:initNode(config,title) then return view end
end

function JourneyOfKingCardPage:initNode(config) 
	self.config = config
	self.themeJuqing = nil
	tolua.cast(self.ui.m_pClippingRectangleNode2, "cc.ClippingRectangleNode")
	self:refreshUI(self.config)
	return true
end

function JourneyOfKingCardPage:refreshUI(config)
	Dprint("JourneyOfKingCardPage refreshUI")
	
	self.ui.m_sprCard:setVisible(not config.journey_card_pic)
	if config.journey_card_pic then
		--展示卡片
		self.ui.m_sprCard:setSpriteFrame( CCLoadSprite:call("getSF", config.journey_card_pic..".png"))
	elseif config.spine then
		local spine = string.split(config.spine,"|")
		self.themeJuqing = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
		self.ui.m_nodeAni:addChild(self.themeJuqing)
			--展示常驻spin
		self.themeJuqing:setPlayAni({spineGuideID = spine[2]})
		--是否能播放重放
	end
	--是否获得，是否喜欢状态
	local zhuxianSign = ThemeGuideCtl:getZhuxianSign()
	local isGet= zhuxianSign[config.unlock_para]
	self.ui.m_lbState:setString(isGet and getLang("152214")or getLang("150299"))
	local cardsCollect = ThemeGuideCtl:getCardsCollect()
	local  pngName = (not cardsCollect[config.id]) and "ThemeGuide_xin_gray.png" or "ThemeGuide_xin.png"
	self.ui.m_lbName:setString(getLang(config.journey_name))
end


function JourneyOfKingCardPage:setPlayAni(parma)

	 if self.themeJuqing then
		-- body
		self.themeJuqing:setPlayAni(parma)
	 end
end 

function JourneyOfKingCardPage:onEnter( )

end
function JourneyOfKingCardPage:onExit( )
	
end
return JourneyOfKingCardPage