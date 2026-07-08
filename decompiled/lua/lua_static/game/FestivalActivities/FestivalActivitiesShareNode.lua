local FestivalActivitiesShareNode = class("FestivalActivitiesShareNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesShareNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesShareNode_v2_ui"
end

function FestivalActivitiesShareNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FestivalActivitiesShareNode:create(actId, ccb_ui)
	local node = FestivalActivitiesShareNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesShareNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesShareNode:initBase()
	self.shareCtl = require("game.FestivalActivities.FestivalActivitiesShareController").getInstance()
	self.shareId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self.shareCtl:setActityAndShardId(self.actId, self.shareId)
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
	end
	self.randomDialogs = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc"), "|")
	self:changeBg()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("4249506"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_adBtn, getLang("4100048").."("..getLang("4100049")..")") -- 4100049=看广告
	self.ui.m_haveGetLabel:setString(getLang("4249602"))
	self.ui.m_haveGetNode:setZOrder(168)

	-- 57376 Ramadan
	-- 57388 Godzila

	if tonumber(self.actId) == 57376 then
		CCLoadSprite:call("loadDynamicResourceByName", "Ramadan_face")
		self.m_speakNode = self.ui.m_speakNode1
		self.m_dialogNode = self.ui.m_dialogNode1
		self.ui.m_speakNode2:setVisible(false)
	else -- if tonumber(self.actId) == 57388 then
		self.m_speakNode = self.ui.m_speakNode2
		self.m_dialogNode = self.ui.m_dialogNode2
		self.ui.m_speakNode1:setVisible(false)
	end

	
	self.m_speakNode:setVisible(true)

	for i=1,#self.randomDialogs do
		 if self.randomDialogs[i] == "" then
            self.m_speakNode:setVisible(false)
		 	break
		 end
	end
	
end

function FestivalActivitiesShareNode:changeBg()
	--广告图
	local frame = self.actObj ~= nil and self.actObj:getAdFrame()  or nil
	local bg = nil
	if frame then		 
		bg = cc.Sprite:createWithSpriteFrame(frame)		
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)
end

--切分页显示出来的回调
function FestivalActivitiesShareNode:showFunc()
	-- body
	self:showRandomDialog()
end

function FestivalActivitiesShareNode:onEnter( )
	self:showRandomDialog()
	self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:showRandomDialog(dt) end, 60, false)

	self:onEnterFrame(0)
	if self.entry2 then
		self:getScheduler():unscheduleScriptEntry(self.entry2)
	end
	self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesShareNode:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or (self:getTomorrowTime() - GlobalData:call("getTimeStamp"))
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
	else
		self:updateUI()
		self:reqData()
		self.m_leftTime = self:getTomorrowTime() - GlobalData:call("getTimeStamp")
	end
	self.ui.m_shareTimeLabel:setString(getLang("4249505", CC_SECTOA(self.m_leftTime)))
end

function FestivalActivitiesShareNode:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.entry)
	if self.entry2 then
		self:getScheduler():unscheduleScriptEntry(self.entry2)
		self.entry2 = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesShareNode:showRandomDialog()
	if self.randomDialogs then
		local dialogNum = table.getn(self.randomDialogs)
		local random = math.random(1, dialogNum)
		local randomDialog = self.randomDialogs[random]

		self.m_speakNode:setScale(0.0)
		self.m_dialogNode:removeAllChildren()

		local scrollView = cc.ScrollView:create()
	    local viewSize = self.m_dialogNode:getContentSize()
	    scrollView:setViewSize(viewSize)
	    scrollView:setPosition(cc.p(0,0))
	    scrollView:setScale(1.0)
	    scrollView:ignoreAnchorPointForPosition(true)
	    scrollView:setDirection(1)
	    scrollView:setClippingToBounds(true)
	    scrollView:setBounceable(true)

	    self.m_dialogNode:addChild(scrollView)

	    local msgLabel = cc.Label:createWithSystemFont(getLang(randomDialog), "Helvetica", 16, cc.size(viewSize.width,0)) 
	    msgLabel:setColor(cc.c3b(255, 255, 255))
	    msgLabel:setAnchorPoint(cc.p(0, 0))
	    scrollView:addChild(msgLabel)
	    local msgHeight = msgLabel:getContentSize().height
	    if msgHeight <= viewSize.height then
	        scrollView:setTouchEnabled(false)
	    end
	    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
	    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))

		local scaleTo = cc.ScaleTo:create(0.4, 1)
		self.m_speakNode:stopAllActions()
		self.m_speakNode:runAction(scaleTo)
	end
end

function FestivalActivitiesShareNode:updateUI()
	--默认隐藏
	self.ui.m_haveGetNode:setVisible(false)

	local data = self.shareCtl:getData(self.actId)
	if data then
		self:setReward(data.rewardId)
		local tomorrow = self:getTomorrowTime()
		if tomorrow - 86400 <= data.lastShareTime and data.lastShareTime < tomorrow then
			self.ui.m_shareBtn:setEnabled(false)
			self.ui.m_haveGetNode:setVisible(true)
		else
			self.ui.m_shareBtn:setEnabled(true)
		end
	else
		self.ui:setTableViewDataSource("m_listTableView", {})
		self.ui.m_shareBtn:setEnabled(false)
	end
end

function FestivalActivitiesShareNode:reqData()
	self.shareCtl:reqData(self.actId)
end

function FestivalActivitiesShareNode:getTomorrowTime()
	local tomorrow = GlobalDataCtr.getTomorrowTime()
	local now = GlobalData:call("getTimeStamp")
	if tomorrow <= now then
		tomorrow = now + 60
	end
	return tomorrow
end

function FestivalActivitiesShareNode:setReward(rewardId, double)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		if double then
			for i=1,#rewardData do
				rewardData[i].double = 1
			end
		end
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FestivalActivitiesShareNode:onClickShare()
	local function callback(tblData)
		local function delay_req()
			self.shareCtl:reqReward(self.actId)
		end
		if tblData.shareResult == 1 then
			performWithDelay(self,delay_req,0.45)			
		end
	end
	local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self.shareId, nil, callback, "FestivalActivities_" .. self.actId)
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)	
	else
		callback({shareResult=1})
	end
end

return FestivalActivitiesShareNode