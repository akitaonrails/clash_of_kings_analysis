HeroUseSkillView = class("HeroUseSkillView", function()
        return PopupBaseView:create()
    end
)
HeroUseSkillView.__index = HeroUseSkillView

-- package.loaded["game.hero.HeroManager"] = nil
local HeroManager = require("game.hero.HeroManager")
------------------------------------------ HeroUseSkillView Start --------------------------------------------

function HeroUseSkillView:create(itemId)
	local view = HeroUseSkillView.new()
	if view:initView(itemId) == false then
		return nil
	end
  	return view
end

function HeroUseSkillView:initView(itemId)
	if self:init(true, 0) == false then
		MyPrint("HeroUseSkillView init error")
    	return false
	end
	
	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/HeroUseSkillView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("HeroUseSkillView loadccb error")
		return false
	end

	self.m_itemId = itemId

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	self:refreshView()

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end

	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        -- touchif:comFunc("setSwallowsTouches", dic1)
        MyPrint("HeroUseSkillView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end

    return true
end

function HeroUseSkillView:refreshView()
	local obtain = false
	local skillTable = HeroManager.getHeroSkillInfo()
	local skillInfo = {}

	if skillTable ~= nil then
		if skillTable[self.m_itemId] ~= nil then
			dump(skillTable[self.m_itemId], "HeroSkillCell skill with itemId "..self.m_itemId)
			skillInfo = skillTable[self.m_itemId]
			obtain = true
		else
			MyPrint("HeroSkillCell skill with itemId is nil")
		end
	else
		MyPrint("HeroSkillCell getHeroSkillInfo is nil")
	end
	MyPrint("HeroSkillCell obtain is "..tostring(obtain))

--[[
	local des = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "description")
	local base = CCCommonUtilsForLua:call("getPropById", self.m_itemId, "base")
	local v = string.split(base, "|")
	self.m_descTxt:setString(getLangWithTable(des, v))
]]
	local activeSkillInfo = HeroManager.getActiveSkillInfoById(tostring(self.m_itemId))
	if activeSkillInfo then
		self.m_descTxt:setString(activeSkillInfo:getDesStr())
	end


	self.m_descTxt:setColor(cc.c3b(96,49,0))
	self.m_descTxt:setVisible(true)
	self.m_descTxt:setDimensions(415, 0)
	self.m_skillName:setString(CCCommonUtilsForLua:call("getNameById", self.m_itemId));

	if self.m_descScrollNode ~= nil then
		self.m_descScrollNode:removeAllChildren()
	end

	if self.m_descScrollNode ~= nil and self.m_descTxt:getContentSize().height > self.m_descScrollNode:getContentSize().height then
		local scrollView = cc.ScrollView:create()
		scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_descScrollNode:addChild(scrollView)
        local descLabel = cc.Label:createWithSystemFont(self.m_descTxt:getString(), "Helvetica", self.m_descTxt:getFontSize())
        self.m_descTxt:setVisible(false)
        descLabel:setColor(cc.c3b(96, 49, 0))
        descLabel:setDimensions(self.m_descScrollNode:getContentSize().width, 0)
        descLabel:setAnchorPoint(cc.p(0, 0))
        scrollView:addChild(descLabel)
        scrollView:setContentSize(descLabel:getContentSize())
        scrollView:setPositionY(scrollView:getViewSize().height-scrollView:getContentSize().height)
    end

    local sprName = CCCommonUtilsForLua:call("getIcon", self.m_itemId)
    sprName = sprName..".png"
    self.m_head:removeAllChildren()
    MyPrint("HeroSkillCell skill pic is "..sprName)
	local spr = CCLoadSprite:createSprite(sprName)
	self.m_head:addChild(spr)
	CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 80, true)
	CCCommonUtilsForLua:call("setSpriteGray", spr, not(obtain))
	self.m_lock:setVisible(not(obtain))
	self.m_viewBtn:setVisible(not(obtain))
	self.m_useBtn:setVisible(obtain)
	self.m_tipsTxt:setString(getLang())
	self.m_useBtn:setEnabled(true)

	--计时
	local now = LuaController:call("getTimeStamp")
	MyPrint("HeroSkillCell now time is "..tostring(now))
	local endTime = 0
	if obtain and skillInfo.endTime ~= nil then
		dump(skillInfo, "HeroSkillCell skillInfo is ")
		endTime = tonumber(skillInfo.endTime)
	end

	local function onEnterFrame( dt )
		now = LuaController:call("getTimeStamp")
		if endTime > now then
			local left = endTime - now
			MyPrint("HeroSkillCell onEnterFrame left time is "..left)
			left = math.max(left, 0)
			self.m_tipsTxt:setString(format_time(left))
		else
			self.m_tipsTxt:setVisible(false)
			self.m_useBtn:setEnabled(true)
			if self.entry ~= nil then
				local scheduler = cc.Director:getInstance():getScheduler()
				scheduler:unscheduleScriptEntry(self.entry)
			end
		end
	end

	MyPrint("HeroSkillCell skill endTime is ",endTime)
	if endTime > now then
		self.m_useBtn:setEnabled(false)
		self.m_tipsTxt:setVisible(true)
		onEnterFrame(0)
		local scheduler = cc.Director:getInstance():getScheduler()
		self.entry = scheduler:scheduleScriptFunc(onEnterFrame, 1.0, false)
	else
		self.m_useBtn:setEnabled(true)
		self.m_tipsTxt:setVisible(false)
	end
end

function HeroUseSkillView:onEnter()
end

function HeroUseSkillView:onExit()
end

function HeroUseSkillView:onTouchBegan(x, y)
	return true
end

function HeroUseSkillView:onTouchMoved(x, y)
end

function HeroUseSkillView:onTouchEnded(x, y)
	if touchInside(self.m_clickArea, x, y) == false then
		MyPrint("HeroUseSkillView:onTouchEnded touchInside m_clickArea")
		self:call("closeSelf")
	end
end

function HeroUseSkillView:onUseClick()
	MyPrint(__FUNC__())
end

function HeroUseSkillView:onUseView()
	MyPrint(__FUNC__())
end

return HeroUseSkillView







