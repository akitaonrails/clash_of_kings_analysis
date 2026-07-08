local FestivalActivitiesAnswerQuestionRaceNode = class("FestivalActivitiesAnswerQuestionRaceNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesAnswerQuestionRaceNode_ui"

-- ActvityId: 57429
-- Type: 39

function FestivalActivitiesAnswerQuestionRaceNode:create(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "festival_answer_question_race_face")
	local node = FestivalActivitiesAnswerQuestionRaceNode.new(actId, ccb_ui)
	if node:initNode() then
		return node
	end
end

function FestivalActivitiesAnswerQuestionRaceNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
end

function FestivalActivitiesAnswerQuestionRaceNode:initNode()
	self.ctl = Drequire("game.FestivalActivities.FestivalActivitiesAnswerQuestionRaceController").new(self.actId)

	registerNodeEventHandler(self)

	Dprint("FestivalActivitiesAnswerQuestionRaceNode:initNode", self.actId)
	local _bgName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "Advertise_pic")

	local bg = nil
	if _bgName and _bgName ~= "" then
		if CCLoadSprite:call("getSF", _bgName .. ".png") then
			bg = CCLoadSprite:createSprite(_bgName .. ".png")
		end
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)
	end
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	XEvtTimer:on(
		"FestivalActivitiesAnswerQuestionRaceNode.refreshView",
		function()
			self:refreshView()
		end
	)
	XEvtTimer:on("AnswerQuestionRaceView:onCleanup", function ()
		self.ctl:reqData()
	end)

	self.ui.m_gotoBtn:setEnabled(false)

	local readyMinutes = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "ready_time")
	self.ui.m_pLabelTTF18:setString(getLang("650448", readyMinutes))
	
	
	-- self.ctl:reqData()

	-- debug test
	-- XEvtTimer:delayTimer(0.5, function()
	-- 	Drequire("game.FestivalActivities.FestivalActivitiesAnswerQuestionRaceController"):onWillStartPush({
	-- 		raceId = "33730030",
	-- 		raceStartTick = getTimeStamp() + 10000
	-- 	})
	-- end)
	return true
end

function FestivalActivitiesAnswerQuestionRaceNode:onCleanup()
	XEvtTimer:off("FestivalActivitiesAnswerQuestionRaceNode.refreshView")
	XEvtTimer:off("AnswerQuestionRaceView:onCleanup")
	if self.timerId then
		XEvtTimer:cancelTimer(self.timerId)
	end
end

function FestivalActivitiesAnswerQuestionRaceNode:onEnter()
	Dprint("FestivalActivitiesAnswerQuestionRaceNode:onEnter")
	self.ctl:reqData()
end

function FestivalActivitiesAnswerQuestionRaceNode:refreshView()
	-- if self.ctl:getActivityState() == "WAIT"
	-- 	or self.ctl:getActivityState() == "CALC"
	-- 	or self.ctl:getActivityState() == "GUESS" and not self.ctl:getHasSignUp() then
	-- 	self.ui.m_gotoBtn:setEnabled(false)
	-- else
	-- 	self.ui.m_gotoBtn:setEnabled(true)
	-- end
	self.ui.m_goldPoolCountLabel:setString(self.ctl:getGoldPoolCount())
	self.ui.m_totalPlayerCountLabel:setString(self.ctl:getTotalPlayerCount())

	local now = getTimeStamp()

	self.ui.m_gotoBtn:setEnabled(true)

	local timerOrder = 1
	local tick = self.ctl:getCurRaceStartTick()
	if tick <= now then
		timerOrder = 2
		tick = self.ctl:getCurRaceStartAnswerTick()
		if tick <= now then
			timerOrder = 3
			tick = self.ctl:getCurRaceEndTick()
			if tick <= now then
				self.ui.m_timerLabel:setString("")
			else
				if not self.ctl:getHasSignUp() then
					self.ui.m_gotoBtn:setEnabled(false)
				end
			end
		end
	else
		self.ui.m_gotoBtn:setEnabled(false)
	end
	if tick > now then
		if self.timerId then
			XEvtTimer:cancelTimer(self.timerId)
			self.timerId = nil
		end
		self.timerId =
			XEvtTimer:createCounterTimer(
			tick,
			function(last)
				if last < 0 then
					if self.timerId then
						XEvtTimer:cancelTimer(self.timerId)
						self.timerId = nil
					end
					self.ui.m_timerLabel:setString("")
					self.ctl:reqData()
				else
					if timerOrder == 1 then
						self.ui.m_timerLabel:setString(getLang("650452") .. format_time(last))
					elseif timerOrder == 2 then
						self.ui.m_timerLabel:setString(getLang("650453") .. format_time(last))
					else
						self.ui.m_timerLabel:setString(getLang("650449", format_time(last)))
					end
				end
			end
		)
	end

	-- local _items = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "item")
	-- if _items then
	-- 	local _tableData = {}
	-- 	for k, v in ipairs(string.split(_items, ";") or {}) do
	-- 		local _cell = {quiz = true, itemId = v}
	-- 		table.insert(_tableData, _cell)
	-- 	end
	-- 	self.ui:setTableViewDataSource("m_listTableView", _tableData)
	-- end
end

function FestivalActivitiesAnswerQuestionRaceNode:onClickGoto()
	self.ctl:doReqEnter()
end

function FestivalActivitiesAnswerQuestionRaceNode:onClickBtnInfo()
	local text = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	local readyMinutes = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "ready_time")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(text, readyMinutes))
	if view then
		PopupViewController:addPopupView(view)
	end
end

function FestivalActivitiesAnswerQuestionRaceNode:onClickListBtn()
	local view = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceListView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

return FestivalActivitiesAnswerQuestionRaceNode
