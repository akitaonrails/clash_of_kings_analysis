local Glory6Introduce6 = class("Glory6Introduce6", 
	function() 
		return cc.Node:create() 
	end
)
Glory6Introduce6.__index = Glory6Introduce6

local page_type_knight = 1
local page_type_knight_1 = 2
local page_type_knight_2 = 3
local page_type_knight_3 = 4
local page_type_knight_4 = 5
local page_type_lode = 6 
local page_type_kingdom = 7

local intro_type_background = 1
local intro_type_howtoplay = 2

function Glory6Introduce6:create(page, introType, callback)
	-- body
	local view = Glory6Introduce6.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6Introduce6_ui"):create(view, 1)
	if view:initView(page, introType, callback) then
		return view
	end
end

function Glory6Introduce6:initView(page, introType, callback)
	self.page = page
	self.introType = introType
	self.callback = callback

	if (self.introType == intro_type_background) then
		self.ui.m_desLabel1:setString(getLang("149908"))
	else
		self.ui.m_desLabel1:setString(getLang("149926"))
	end

	if (self.page == page_type_knight) then
		self.ui.m_titleLabel:setString(getLang("149901"))
		self.ui.m_desLabel2:setString(getLang("149909"))
	elseif (self.page == page_type_knight_1) then
		self.ui.m_titleLabel:setString(getLang("149917"))
		self.ui.m_desLabel2:setString(getLang("149918"))
	elseif (self.page == page_type_knight_2) then
		self.ui.m_titleLabel:setString(getLang("149919"))
		self.ui.m_desLabel2:setString(getLang("149920"))
	elseif (self.page == page_type_knight_3) then
		self.ui.m_titleLabel:setString(getLang("149921"))
		self.ui.m_desLabel2:setString(getLang("149922"))
	elseif (self.page == page_type_knight_4) then
		self.ui.m_titleLabel:setString(getLang("149923"))
		self.ui.m_desLabel2:setString(getLang("149924"))
	elseif (self.page == page_type_lode) then
		self.ui.m_titleLabel:setString(getLang("149925"))
		if (self.introType == intro_type_background) then
			self.ui.m_desLabel2:setString(getLang("149927"))
		else
			self.ui.m_desLabel2:setString(getLang("149928"))
		end
	else
		self.ui.m_titleLabel:setString(getLang("149905"))
		if (self.introType == intro_type_background) then
			self.ui.m_desLabel2:setString(getLang("149929"))
		else
			self.ui.m_desLabel2:setString(getLang("149930"))
		end
	end

	local dimensions = self.ui.m_desLabel2:getDimensions()	
	
	local size = self.ui.m_desLabel2:getContentSize()
	Dprint("dimensions", dimensions.width, dimensions.height, size.height)

	--magic number 405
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

	-- self.ui.m_introLabel1:setString(getLang("149908"))
	-- self.ui.m_introLabel2:setString(getLang("149926"))

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6")) then
		-- if (self.page == page_type_lode) then
		-- 	self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Lode.png"))
		-- else
		-- 	self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "glory6Kingdom.png"))
		-- end
	end

	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
		-- CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_introduceBtn1, "glory6RedBtn.png")
		--CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_returnBtn, "glory6BlackBtn.png")
	end
 	
 	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_returnBtn, getLang("149907"))
	return true
end

function Glory6Introduce6:onEnter()
	-- body
end

function Glory6Introduce6:onExit()
	-- body
end

function Glory6Introduce6:scrollViewDidScroll(view)
    local mindy = view:minContainerOffset().y 
    local maxdy = view:maxContainerOffset().y 
    local dy = view:getContentOffset().y
    Dprint("mindy, maxdy, dy", mindy, maxdy, dy)
    if (dy < mindy) then
        view:setContentOffset(cc.p(0, mindy))
    end
    -- if (dy > maxdy) then
    --     view:setContentOffset(cc.p(0, maxdy))
    -- end
end

function Glory6Introduce6:onReturnBtnClick()
	-- body
	--PopupViewController:call("removePopupView", self)
	if self.callback then self.callback() end
	self:removeFromParent()
end

return Glory6Introduce6
 