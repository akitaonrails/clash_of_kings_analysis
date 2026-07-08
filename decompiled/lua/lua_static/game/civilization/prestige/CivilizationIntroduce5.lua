local CivilizationIntroduce5 = class("CivilizationIntroduce5", 
	function() 
		return cc.Node:create() 
	end
)
CivilizationIntroduce5.__index = CivilizationIntroduce5

local page_type_lode = 1
local page_type_kingdom = 2
local page_type_civilization = 3
local heroSprTag = 999

function CivilizationIntroduce5:create(page, callback, pageType, soldierType)
	local view = CivilizationIntroduce5.new()
    Drequire("game.civilization.prestige.CivilizationIntroduce5_ui"):create(view, 1)
	if view:initView(page, callback, pageType, soldierType) then
		return view
	end
end

function CivilizationIntroduce5:initView(page, callback, pageType, soldierType)
	self.page = page
	self.callback = callback
	self.pageType = pageType
	self.soldierType = soldierType
	self.pageIntroduce = ""
	self.pageTitle = ""
	self.pageSprName = ""
	self.isHeroOrDragon = 0  -- 1 hero  2  dragon
	if self.pageType and self.soldierType then
		if self.soldierType == 1 then -- hero
			self.isHeroOrDragon = 1
			if self.pageType == 1 then
				self.pageIntroduce = "5530108"
				self.pageTitle = "5530105"
				self.pageSprName = "53511"
			elseif self.pageType == 2 then
				self.pageIntroduce = "5530108"
				self.pageTitle = "5530106"
				self.pageSprName = "53510"
			elseif self.pageType == 3 then
				self.pageIntroduce = "5530108"
				self.pageTitle = "5530107"
				self.pageSprName = "53509"
			elseif self.pageType == 4 then
				self.pageIntroduce = "5530108"
				self.pageTitle = "5530138"
				self.pageSprName = "53508"
			end
		elseif self.soldierType == 2 then -- dragon
			self.isHeroOrDragon = 2
			if self.pageType == 1 then
				self.pageIntroduce = "5530115"
				self.pageTitle = "5530112"
				self.pageSprName = "guide_dragon_ice.png"
			elseif self.pageType == 2 then
				self.pageIntroduce = "5530115"
				self.pageTitle = "5530113"
				self.pageSprName = "guide_dragon_water.png"
			elseif self.pageType == 3 then
				self.pageIntroduce = "5530115"
				self.pageTitle = "5530114"
				self.pageSprName = "guide_dragon_japan.png"
			elseif self.pageType == 4 then
				self.pageIntroduce = "5530115"
				self.pageTitle = "5530139"
				self.pageSprName = "guide_dragon_kylin.png"
			end
		end

	end
	if (self.page == page_type_lode) then
		self.ui.m_titleLabel:setString(getLang("149904"))
	elseif (self.page == page_type_civilization) then
		self.ui.m_titleLabel:setString(getLang(self.pageTitle))
	else
		self.ui.m_titleLabel:setString(getLang("5530119"))
	end
	self.ui.m_introLabel1:setString(getLang("5530120"))
	self.ui.m_introLabel2:setString(getLang("5530122"))
	if self.page == page_type_civilization and self.pageIntroduce ~= "" then
		self.ui.m_introLabel1:setString(getLang(self.pageIntroduce))
	end
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) and CCLoadSprite:call("loadDynamicResourceByName", "newHero") and CCLoadSprite:call("loadDynamicResourceByName", "dragonNpc") then
		self.ui.m_bgNode:removeChildByTag(heroSprTag)
		self.ui.m_bgSprite:setVisible(true)
		if (self.page == page_type_lode) then
			self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Lode.png"))
			self.ui.m_bgSprite:setScale(1.1)
		elseif (self.page == page_type_civilization) then
			if self.isHeroOrDragon == 1 then
				local heroSpr = HeroManager.createHeroBody(self.pageSprName, 450, false)
				if heroSpr then
					self.ui.m_bgSprite:setVisible(false)
					self.ui.m_bgNode:addChild(heroSpr)
					heroSpr:setTag(heroSprTag)
					heroSpr:setAnchorPoint(cc.p(0.5, 0.5))
				end
			elseif self.isHeroOrDragon == 2 then
				self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", self.pageSprName))
			end
			self.ui.m_bgSprite:setScale(0.6)
			if self.soldierType == 2 then
				self.ui.m_bgSprite:setScale(0.8)
			end
		else
			self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Kingdom.png"))
			self.ui.m_bgSprite:setScale(1.1)
		end
	end
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	end
 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))
 	--控制标签显示1个
 	if (self.page == page_type_civilization) then
 		self.ui.m_introduceBtn2:setVisible(false)
 		self.ui.m_introLabel2:setVisible(false)
 		self.ui.m_introSpr2:setVisible(false)
 	end
	return true
end

function CivilizationIntroduce5:onEnter()
end

function CivilizationIntroduce5:onExit()
end

function CivilizationIntroduce5:onIntroBtn1Click()
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce6"
	package.loaded[luaPath] = nil
	local pageType = (self.page == page_type_lode and 6 or 7)
	if self.pageType and self.pageType > 0 then
		pageType = self.pageType + 1
	end
	local introNode = require(luaPath):create(pageType, 1, callback , self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce5:onIntroBtn2Click()
	self.ui.nodeccb:setVisible(false)
	local function callback() self.ui.nodeccb:setVisible(true) end
	local luaPath = "game.civilization.prestige.CivilizationIntroduce6"
	package.loaded[luaPath] = nil
	local pageType = (self.page == page_type_lode and 6 or 7)
	local introNode = require(luaPath):create(pageType, 2, callback, self.soldierType)
	local parent = self.ui.nodeccb:getParent()
	parent:addChild(introNode)
end

function CivilizationIntroduce5:onReturnBtnClick()
	if self.callback then self.callback() end
	self:removeFromParent()
end

return CivilizationIntroduce5
 