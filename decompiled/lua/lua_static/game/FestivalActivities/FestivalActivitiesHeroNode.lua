local FestivalActivitiesHeroNode = class("FestivalActivitiesHeroNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesHeroNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesHeroNode_v2_ui"
end
function FestivalActivitiesHeroNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesHeroNode:create(actId, ccb_ui)
	local node = FestivalActivitiesHeroNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesHeroNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesHeroNode:initBase()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_recruitBtn, getLang("169615"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_extraDebrisBtn, getLang("4249779"))

	self.ui.m_picLabel:setString(getLang("4249781"))

	self.heroId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.heroActId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.introDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")

	self:changeBg()
	self:showIntroLabel()

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function FestivalActivitiesHeroNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		bg:setAnchorPoint(ccp(0, 0))
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesHeroNode:showIntroLabel( )
	if self.introDialog and self.introDialog ~= "" then
		self.ui.m_dialogNode:removeAllChildren()

		local scrollView = cc.ScrollView:create()
	    local viewSize = self.ui.m_dialogNode:getContentSize()
	    scrollView:setViewSize(viewSize)
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(1)
	    scrollView:setClippingToBounds(true)
	    scrollView:setBounceable(true)

	    self.ui.m_dialogNode:addChild(scrollView)

	    local msgLabel = cc.Label:createWithSystemFont(getLang(self.introDialog), "Helvetica", 20, cc.size(viewSize.width,0)) 
	    msgLabel:setColor(cc.c3b(255, 255, 255))
	    msgLabel:setAnchorPoint(cc.p(0, 0))
	    scrollView:addChild(msgLabel)
	    local msgHeight = msgLabel:getContentSize().height
	    if msgHeight <= viewSize.height then
	        scrollView:setTouchEnabled(false)
	    end
	    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
	    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
	end
end

function FestivalActivitiesHeroNode:onEnter( )
	
end

function FestivalActivitiesHeroNode:onExit( )
	
end

function FestivalActivitiesHeroNode:onTouchBegan(x, y)
	if self:isVisible() and isTouchInside(self.ui.m_bgNode, x, y) then
		self.m_touchPoint = ccp(x, y)
		self.m_touchTimeS = GlobalData:call("getTimeStamp")
		return true
	end
end

function FestivalActivitiesHeroNode:onTouchEnded(x, y)
	local timePass = GlobalData:call("getTimeStamp") - self.m_touchTimeS
	local moveDis = ccpDistance(self.m_touchPoint, ccp(x, y))
	if moveDis > 20 or timePass > 1 then return end

	self:openHeroView()
end

function FestivalActivitiesHeroNode:openHeroView()
	if self.heroId then
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")

		local lua_path = "game.hero.NewUI_v2.HeroMainView"
		local data =  
		{ 
			[1]  =  self.heroId
		}
		local view = Drequire(lua_path):create(self.heroId, data, true)
		PopupViewController:call("addPopupInView", view)
	end
end

--招募
function FestivalActivitiesHeroNode:onClickRecruit()
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
	local view = Drequire("game.hero.LuckDraw.HeroLuckDrawView").create()
    PopupViewController:addPopupInView(view)
end

--额外碎片
function FestivalActivitiesHeroNode:onClickExtraDebris()
	--CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
	PopupViewController:call("removeAllPopupView")
	ActivityController.getInstance():shouActUIById(self.heroActId)
end

return FestivalActivitiesHeroNode