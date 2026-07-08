local FestivalActivitiesVoidBattlefieldNode = class("FestivalActivitiesVoidBattlefieldNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesVoidBattlefieldNode_ui"

function FestivalActivitiesVoidBattlefieldNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesVoidBattlefieldNode:create(actId, ccb_ui)
	local node = FestivalActivitiesVoidBattlefieldNode.new(actId, shareId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesVoidBattlefieldNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesVoidBattlefieldNode:initBase()
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_gotoBtn, getLang("164952"))
    self:changeBg()
	self:setReward(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para4"))
	local state = 1
	local str = "4514073"
	local startTime = ActivityController:call("getInstance"):getProperty("despotBattleOpt")
	local middleTime = ActivityController:call("getInstance"):getProperty("despotBattleSt")
	local endTime = ActivityController:call("getInstance"):getProperty("despotBattleEt")
	local curTime = getTimeStamp()
	if curTime > startTime and curTime < middleTime then
		state = 2
		str = "4514075"
	elseif curTime > middleTime and curTime < endTime then
		state = 3
		str = "4514076"
	end
	self.ui.m_battleTimeLabel:setString(getLang(str))
end

function FestivalActivitiesVoidBattlefieldNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
		self.ui.m_bgNode:addChild(bg)
	end
end

function FestivalActivitiesVoidBattlefieldNode:onEnter()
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
end

function FestivalActivitiesVoidBattlefieldNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesVoidBattlefieldNode:setReward(rewardId)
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

function FestivalActivitiesVoidBattlefieldNode:getStateText() 
	local str = ""
    if self.m_state == 1 then
        str = _lang("4514073") 
    elseif self.m_state == 2 then
        str = _lang("4514074") 
    elseif self.m_state == 3 then  
        str = _lang("4514076") 
	elseif self.m_state == 4 then  
        str = _lang("4514078") 
    else
        str = _lang("4514073") 
    end 
	return str
end

function FestivalActivitiesVoidBattlefieldNode:onClickGoto()
	PopupViewController:call("removeAllPopupView")
	ActivityController.getInstance():call("shouActUIById", CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5"))
end

--点击说明
function FestivalActivitiesVoidBattlefieldNode:onClickDesc()
	local des = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
	PopupViewController:call("addPopupView", view)
end

return FestivalActivitiesVoidBattlefieldNode