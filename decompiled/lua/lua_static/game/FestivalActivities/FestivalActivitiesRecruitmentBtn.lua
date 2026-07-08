local FestivalActivitiesRecruitmentBtn = class("FestivalActivitiesRecruitmentBtn", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentBtn_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentBtn_v2_ui"
end

function FestivalActivitiesRecruitmentBtn:create(parent, activityId)
	local node = FestivalActivitiesRecruitmentBtn.new(activityId)
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(parent)then
		return node
	end
end

function FestivalActivitiesRecruitmentBtn:ctor(activityId)
	self.m_activityId = activityId
end

function FestivalActivitiesRecruitmentBtn:initNode(parent)
	self.m_parentNode = parent
	if not self.touchLayer then
		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer,-1)
		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
	        elseif eventType == "moved" then  
	            return self:onTouchMoved(x, y)  
	        else  
	            return self:onTouchEnded(x, y)  
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)
	end
	self:setData()

	return true
end

function FestivalActivitiesRecruitmentBtn:setData()
	-- -- 计算 reward 及 免费金币总数
	-- self.m_rewardIds = ""
	-- self.m_goldCount = 0
	local status = ToNewServerController.getInstance().status
	-- local XMLData = CCCommonUtilsForLua:getGroupByKey("lucky_return_exchange")
	-- for k, v in pairs(XMLData or {}) do
	if (status == 1) or (status == 5) then
		self.ui.m_descLabel:setString(getLang("4249961")) -- 4249961=领主大人，欢迎您回来，将会为您开启“王者归来”活动，可获得总价值500万金币的奖励
	elseif (status ~= 5 and status ~= 1) then
		self.ui.m_descLabel:setString(getLang("4250105")) --
	end
	-- end

	local gold = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
	self.ui.m_getGoldNumText:setString(CC_CMDITOA(atoi(gold)))
	self.ui.m_particleNode:setVisible(false)
	self.ui.m_btnNode:setPositionY(self.ui.m_descLabel:getPositionY() + self.ui.m_descLabel:getContentSize().height + 5)
	self.ui.m_baseInfoNode:setVisible(atoi(gold) > 0)

	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_eventBtn, getLang("4249894")) -- 4249894=进入活动
	if status == 5 or status == 1 then
		self.ui.m_tipsButton:setVisible(true)
		self.ui.m_eventBtn:setVisible(true)
	else
		self.ui.m_tipsButton:setVisible(false)
		self.ui.m_eventBtn:setVisible(false)
	end
	local height = self.ui.m_btnNode:getPositionY() + 229 - 5
	-- self.ui.m_bgPic:setPreferredSize(cc.size(self.ui.m_bgPic:getPreferredSize().width, height))
	local bgSize = self.ui.m_bgPic:getContentSize()
	self.ui.m_bgPic:setPreferredSize(cc.size(bgSize.width, height))

	if self.m_activityId then
        CCLoadSprite:call("doResourceByCommonIndex", 209, true)
		local bg = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "picture")
		local frame = CCLoadSprite:call("loadResource", bg .. ".png")
		if frame then self.ui.m_titleSpr:setSpriteFrame(frame) end
	end
end

function FestivalActivitiesRecruitmentBtn:onClickRewardBtn(pSender, event)
	-- 打开奖励界面
	local params = {
		showType = "xml",
		itemId = "",
		reward = self.m_rewardIds,
		gold = tostring(self.m_goldCount),
		value = "",
		price = ""
	}
	local view = Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnLiBaoShowView"):create(params, nil, true)
	PopupViewController:addPopupView(view)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
end

function FestivalActivitiesRecruitmentBtn:onClickEventBtn(pSender, event)
	local status = ToNewServerController.getInstance().status
	if status ~= 0 then
		local view = Drequire("game.activity.toNewServer.KingReturnView"):create()
		PopupViewController:addPopupInView(view)
		CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("friend_mission"))
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_CLOSE")
	end
end

function FestivalActivitiesRecruitmentBtn:onTipsButtonClick()
	local status = ToNewServerController.getInstance().status
	local view = Drequire("game.FestivalActivities.FestivalActivitiesRecruitmentTipsView"):create(status == 1 or status == 5)
	PopupViewController:addPopupInView(view)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
end

function FestivalActivitiesRecruitmentBtn:onTouchBegan(x, y)
	-- self.m_touchPoint = ccp(x, y)
	-- return self.ui.m_touchNode:isVisible(true)
end

function FestivalActivitiesRecruitmentBtn:onTouchMoved(x, y)
end

function FestivalActivitiesRecruitmentBtn:onTouchEnded(x, y)
	-- if
	-- 	math.abs(x - self.m_touchPoint.x) < 30 and math.abs(y - self.m_touchPoint.y) < 30 and
	-- 		isTouchInside(self.ui.m_touchNode, x, y) and
	-- 		isTouchInside(self.m_parentNode, x, y)
	--  then
	-- 	self:onClickRewardBtn()
	-- end
end

function FestivalActivitiesRecruitmentBtn:getHeight()
	return self.ui.m_bgPic:getPreferredSize().height + self.ui.m_bgPic:getPositionY() * 2
end

-- function FestivalActivitiesRecruitmentBtn:onEnter(  )
-- 	self.touchLayer:setTouchEnabled(true)
-- end

-- function FestivalActivitiesRecruitmentBtn:onExit()

-- end

return FestivalActivitiesRecruitmentBtn
