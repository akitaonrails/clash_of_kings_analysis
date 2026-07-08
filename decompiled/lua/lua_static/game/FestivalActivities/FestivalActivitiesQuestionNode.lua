local FestivalActivitiesQuestionNode = class("FestivalActivitiesQuestionNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesQuestionNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesQuestionNode_v2_ui"
end
function FestivalActivitiesQuestionNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesQuestionNode:create(actId, ccb_ui)
	local node = FestivalActivitiesQuestionNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesQuestionNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesQuestionNode:initBase()
	self.gotoId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	-- 兼容旧版本
	if not self.gotoId or self.gotoId == "" then
		self.gotoId = "57254"
	end
	local obj = ActivityController:call("getActObj", self.gotoId)
	if obj == nil then 
		self.ui.m_answerBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_answerBtn, getLang("146337"))
		
	else
		local rewardIds = obj:getProperty("rewardIds")
		dump(rewardIds,"sdfsdgfdg")
		local listData = {}
		for i=1, #rewardIds do
			local listObj = {}
			listObj.quiz = true
			listObj.itemId = tostring(rewardIds[i])
			listData[#listData+1] = listObj
		end
		self.ui:setTableViewDataSource("m_listTableView", listData)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_answerBtn, getLang("108525"))
	end

	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	self.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	self:changeBg()
	self:showIntroLabel()
end

function FestivalActivitiesQuestionNode:changeBg()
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

function FestivalActivitiesQuestionNode:showIntroLabel( )
	if self.desc and self.desc ~= "" then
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
	end
end

function FestivalActivitiesQuestionNode:onEnter( )
	dump("override me")
end

function FestivalActivitiesQuestionNode:onExit( )
	dump("override me")
end

--招募
function FestivalActivitiesQuestionNode:onClickAnswer()

	myRequire("game.CommonPopup.ActivityViewPlus")
	local view = ActivityViewPlus.create("57254")
	PopupViewController:call("addPopupView", view)
end

return FestivalActivitiesQuestionNode