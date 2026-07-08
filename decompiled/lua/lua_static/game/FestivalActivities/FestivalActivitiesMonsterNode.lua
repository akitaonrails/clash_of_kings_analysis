local FestivalActivitiesMonsterNode = class("FestivalActivitiesMonsterNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMonsterNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesMonsterNode_v2_ui"
end

function FestivalActivitiesMonsterNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesMonsterNode:create(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "halloween_knight1_face")
	local node = FestivalActivitiesMonsterNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesMonsterNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesMonsterNode:initBase()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("108525"))

	self.monsterCtl = require("game.FestivalActivities.FestivalActivitiesMonsterController").getInstance()
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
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

    local msgLabel = cc.Label:createWithSystemFont(getLang(self.desc), "Helvetica", 20, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
	self:changeBg()
end

function FestivalActivitiesMonsterNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
	local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	bg:setScale(0.85)
	if self.bgPic and self.bgPic ~= "" then
		frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if frame then
			bg:setScale(1)
			bg:setSpriteFrame(frame)
		end
	end
	self.ui.m_bgNode:addChild(bg)
end

function FestivalActivitiesMonsterNode:reqData()	
	self.monsterCtl:reqData(self.actId)
end

function FestivalActivitiesMonsterNode:updateUI()
	local data = self.monsterCtl:getData(self.actId)
	if data and #data > 0 then 
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data)
		if view then
			self.ui.m_nodeProgress:removeAllChildren()
			self.ui.m_nodeProgress:addChild(view)
		end
	end
end

function FestivalActivitiesMonsterNode:onEnter( )
	self:updateUI()

	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self:onEnter2()
end

function FestivalActivitiesMonsterNode:onEnter2( )
end

function FestivalActivitiesMonsterNode:onExit2( )
end

function FestivalActivitiesMonsterNode:onExit( )
	self.nextMonsterLv = nil
    unregisterScriptObserver(self, MSG_FIND_NO_RESULT)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	self:onExit2()
end

function FestivalActivitiesMonsterNode:redoFindMonster()
	if self.nextMonsterLv then
		local Lv = self.nextMonsterLv
		if Lv == 21 then 
			self.nextMonsterLv = 30
		else 
			self.nextMonsterLv = nil
		end
		local cmd = Drequire("game.command.IFFindResTileCmd").create(7, Lv)
    	cmd:send()
    else
    	unregisterScriptObserver(self, MSG_FIND_NO_RESULT)
	end
end

--前往
function FestivalActivitiesMonsterNode:onClickGoto()
	PopupViewController:call("forceClearAll", true)
	if SceneController:call("getCurrentSceneId") ~= 11 then
		SceneController:call("gotoScene", 11)
	end

    unregisterScriptObserver(self, MSG_FIND_NO_RESULT)
	registerScriptObserver(self, self.redoFindMonster, MSG_FIND_NO_RESULT)
	if self.actId == actId_CnYearMonster then
		local cmd = Drequire("game.command.IFFindResTileCmd").create(7, 12)
        cmd:send()
        self.nextMonsterLv = 21
	end
end

return FestivalActivitiesMonsterNode