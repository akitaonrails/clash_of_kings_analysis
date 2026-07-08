local CivilizationIntroduce6 = class("CivilizationIntroduce6", 
	function() 
		return cc.Node:create() 
	end
)
CivilizationIntroduce6.__index = CivilizationIntroduce6

local page_type_knight = 1
local page_type_knight_1 = 2
local page_type_knight_2 = 3
local page_type_knight_3 = 4
local page_type_knight_4 = 5
local page_type_lode = 6 
local page_type_kingdom = 7
local intro_type_background = 1
local intro_type_howtoplay = 2

function CivilizationIntroduce6:create(page, introType, callback, soldierType)
	local view = CivilizationIntroduce6.new()
    Drequire("game.civilization.prestige.CivilizationIntroduce6_ui"):create(view, 1)
	if view:initView(page, introType, callback, soldierType) then
		return view
	end
end

function CivilizationIntroduce6:initView(page, introType, callback, soldierType)
	self.page = page
	self.introType = introType
	self.callback = callback
	self.soldierType = soldierType
	self.opacity = 100
	self.sprFrame = ""
	if (self.introType == intro_type_background) then
		self.ui.m_desLabel1:setString(getLang("5530102"))
	else
		self.ui.m_desLabel1:setString(getLang("149926"))
	end
	if (self.page == page_type_knight) then
		self.ui.m_titleLabel:setString(getLang("5530101"))
		self.ui.m_desLabel2:setString(getLang("5530103"))
		self.opacity = 255
	elseif (self.page == page_type_knight_1) then
		self.ui.m_titleLabel:setString(getLang("5530105"))
		self.ui.m_desLabel2:setString(getLang("5530109"))
		self.ui.m_desLabel1:setString(getLang("5530108"))
		self.sprFrame = "hero_body_12.png"
		if self.soldierType and self.soldierType == 2 then
			self.ui.m_titleLabel:setString(getLang("5530112"))
			self.ui.m_desLabel2:setString(getLang("5530116"))
			self.ui.m_desLabel1:setString(getLang("5530115"))
			self.sprFrame = "guide_dragon_ice.png"
		end
	elseif (self.page == page_type_knight_2) then
		self.ui.m_titleLabel:setString(getLang("5530106"))
		self.ui.m_desLabel2:setString(getLang("5530110"))
		self.ui.m_desLabel1:setString(getLang("5530108"))
		self.sprFrame = "hero_body_11.png"
		if self.soldierType and self.soldierType == 2 then
			self.ui.m_titleLabel:setString(getLang("5530113"))
			self.ui.m_desLabel2:setString(getLang("5530117"))
			self.ui.m_desLabel1:setString(getLang("5530115"))
			self.sprFrame = "guide_dragon_water.png"
		end
	elseif (self.page == page_type_knight_3) then
		self.ui.m_titleLabel:setString(getLang("5530107"))
		self.ui.m_desLabel2:setString(getLang("5530111"))
		self.ui.m_desLabel1:setString(getLang("5530108"))
		self.sprFrame = "hero_body_10.png"
		if self.soldierType and self.soldierType == 2 then
			self.ui.m_titleLabel:setString(getLang("5530114"))
			self.ui.m_desLabel2:setString(getLang("5530118"))
			self.ui.m_desLabel1:setString(getLang("5530115"))
			self.sprFrame = "guide_dragon_japan.png"
		end
	elseif (self.page == page_type_knight_4) then
		self.ui.m_titleLabel:setString(getLang("5530138"))
		self.ui.m_desLabel2:setString(getLang("5530136"))
		self.ui.m_desLabel1:setString(getLang("5530108"))
		self.sprFrame = "hero_body_9.png"
		if self.soldierType and self.soldierType == 2 then
			self.ui.m_titleLabel:setString(getLang("5530139"))
			self.ui.m_desLabel2:setString(getLang("5530134"))
			self.ui.m_desLabel1:setString(getLang("5530115"))
			self.sprFrame = "guide_dragon_kylin.png"
		end
	elseif (self.page == page_type_lode) then
		self.ui.m_titleLabel:setString(getLang("149925"))
		if (self.introType == intro_type_background) then
			self.ui.m_desLabel2:setString(getLang("149927"))
		else
			self.ui.m_desLabel2:setString(getLang("149928"))
		end
		self.opacity = 255
	else
		self.ui.m_titleLabel:setString(getLang("5530119"))
		if (self.introType == intro_type_background) then
			self.ui.m_desLabel2:setString(getLang("5530121"))
		else
			self.ui.m_desLabel2:setString(getLang("5530123"))
		end
		self.opacity = 255
	end
	if (self.page == page_type_kingdom) then
		if self.introType == 1 then
			self.ui.m_desLabel1:setString(getLang("5530120"))
		elseif self.introType == 2 then
			self.ui.m_desLabel1:setString(getLang("5530122"))
		end
	end
	if self.sprFrame and self.sprFrame ~= "" then
		self.ui.m_subSprBg:setSpriteFrame(CCLoadSprite:call("loadResource", self.sprFrame))
		self.ui.m_subSprBg:setScale(0.7)
		self.ui.m_subSprBg:setOpacity(self.opacity)
	end
	local dimensions = self.ui.m_desLabel2:getDimensions()	
	local size = self.ui.m_desLabel2:getContentSize()
	Dprint("dimensions", dimensions.width, dimensions.height, size.height)
	if size.height > 405 then
		self.ui.m_desLabel2:retain()
		self.ui.m_desLabel2:removeFromParent()
		local parent = self.ui.m_desLabel2:getParent()
		local scrollView = cc.ScrollView:create()
		local viewSize = self.ui.m_scrollNode:getContentSize()
	    scrollView:setViewSize(viewSize)
	    scrollView:setPosition(CCPoint(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(1)
	    scrollView:setBounceable(true)
	    scrollView:setClippingToBounds(true)
	    scrollView:setContentSize(size)
	    scrollView:setContentOffset(ccp(0, viewSize.height - size.height))
	    local function scrollViewDidScroll()
	        self:scrollViewDidScroll(scrollView)
	    end
	    scrollView:registerScriptHandler(scrollViewDidScroll, cc.SCROLLVIEW_SCRIPT_SCROLL)
	    scrollView:setDelegate()
	  	self.ui.m_scrollNode:addChild(scrollView)
		scrollView:addChild(self.ui.m_desLabel2)
		self.ui.m_desLabel2:setPosition(0, 0)
		self.ui.m_desLabel2:release()
	end
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) then
	end
	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	end
 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))
	return true
end

function CivilizationIntroduce6:onEnter()
end

function CivilizationIntroduce6:onExit()
end

function CivilizationIntroduce6:scrollViewDidScroll(view)
    local mindy = view:minContainerOffset().y 
    local maxdy = view:maxContainerOffset().y 
    local dy = view:getContentOffset().y
    Dprint("mindy, maxdy, dy", mindy, maxdy, dy)
    if (dy < mindy) then
        view:setContentOffset(cc.p(0, mindy))
    end
end

function CivilizationIntroduce6:onReturnBtnClick()
	if self.callback then self.callback() end
	self:removeFromParent()
end

return CivilizationIntroduce6
 