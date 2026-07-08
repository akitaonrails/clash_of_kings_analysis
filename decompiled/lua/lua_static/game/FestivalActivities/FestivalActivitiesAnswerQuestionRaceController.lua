local FestivalActivitiesAnswerQuestionRaceController = class("FestivalActivitiesAnswerQuestionRaceController")

-------------------------------- cmd begin --------------------------------

local FestivalActivitiesGetData = class("FestivalActivitiesGetData", LuaCommandBase)
function FestivalActivitiesGetData.create(activityId, callback)
	local ret = FestivalActivitiesGetData.new()
	ret.callback = callback
	ret:initWithName("guessing.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function FestivalActivitiesGetData:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, false)
	if type(tbl) == "boolean" then
		return tbl
	end
	dump(tbl, "FestivalActivitiesGetData")
	if self.callback then
		self.callback(tbl)
	end
end

-- local FestivalActivitiesDoCheckIn = class("FestivalActivitiesDoCheckIn", LuaCommandBase)
-- function FestivalActivitiesDoCheckIn.create(raceId, callback)
-- 	local ret = FestivalActivitiesDoCheckIn.new()
-- 	ret.callback = callback
-- 	ret:initWithName("guessing.enter")
-- 	ret:putParam("raceId", CCString:create(raceId))
-- 	return ret
-- end

-- function FestivalActivitiesDoCheckIn:handleReceive(dict)
-- 	local tbl, params = self:parseMsg(dict, false)
-- 	if type(tbl) == "boolean" then
-- 		return tbl
-- 	end
-- 	if self.callback then
-- 		self.callback(tbl)
-- 	end
-- end
-------------------------------- cmd end --------------------------------

local function GotoActivityView(raceId)
	local view = Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceView"):create(raceId)
	if view then
		PopupViewController:addPopupView(view)
	end
end

local function ReqEnterAnswerQuestionRace(raceId)
	Drequire("game.activity.AnswerQuestionRace.AnswerQuestionRaceCmd"):doReqEnter(
		raceId,
		function()
			GotoActivityView(raceId)
		end
	)
end

function FestivalActivitiesAnswerQuestionRaceController:onWillStartPush(tbl)
	-- if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN
	if FunBuildController:call("getMainCityLv") < 5 then
		return
	end

	if not tbl or not tbl.raceId then
		return
	end
	local function Confirm()
		ReqEnterAnswerQuestionRace(tbl.raceId)
	end
	local last = (tonumber(tbl.raceStartTick) or 0) / 1000
	if last < 0 then
		last = 0
	end

	YesNoDialog2(getLang("105609"), "", nil, {
		beUpdate = true,
		contentEndTime = last,
		contentWithTime = "650436",
		oneBtnOK = true,
		})
end

function FestivalActivitiesAnswerQuestionRaceController:ctor(activityId)
	self.activityId = activityId
end

function FestivalActivitiesAnswerQuestionRaceController:reqData()
	FestivalActivitiesGetData.create(
		self:getActivityId(),
		function(data)
			self.curRaceId = data.curRaceId
			self.curRaceEndTick = data.curRaceEndTick and data.curRaceEndTick / 1000 or 0
			self.curRaceStartTick = data.curRaceStartTick and data.curRaceStartTick / 1000 or 0
			self.goldPoolCount = data.goldPoolCount
			self.totalPlayerCount = data.totalPlayerCount
			self.activityState = data.state -- WAIT: 未开始 INIT: 报名 GUESS: 答题 CALC: 结算
			self.curRaceStartAnswerTick = data.curRaceStartAnswerTick and data.curRaceStartAnswerTick / 1000 or 0
			self.hasSignUp = data.signup
			XEvtTimer:post("FestivalActivitiesAnswerQuestionRaceNode.refreshView")
		end
	):send()
end

function FestivalActivitiesAnswerQuestionRaceController:doReqEnter()
	if self:getCurRaceId() then
		if self:getHasSignUp() then
			GotoActivityView(self:getCurRaceId())
		else
			ReqEnterAnswerQuestionRace(self:getCurRaceId())
		end
	end
end

function FestivalActivitiesAnswerQuestionRaceController:getActivityId()
	return self.activityId
end

function FestivalActivitiesAnswerQuestionRaceController:getCurRaceId()
	return self.curRaceId
end

function FestivalActivitiesAnswerQuestionRaceController:getCurRaceEndTick()
	return self.curRaceEndTick
end

function FestivalActivitiesAnswerQuestionRaceController:getCurRaceStartTick()
	return self.curRaceStartTick
end

function FestivalActivitiesAnswerQuestionRaceController:getGoldPoolCount()
	return self.goldPoolCount
end

function FestivalActivitiesAnswerQuestionRaceController:getTotalPlayerCount()
	return self.totalPlayerCount
end

function FestivalActivitiesAnswerQuestionRaceController:getActivityState()
	return self.activityState
end

function FestivalActivitiesAnswerQuestionRaceController:getCurRaceStartAnswerTick()
	return self.curRaceStartAnswerTick
end

function FestivalActivitiesAnswerQuestionRaceController:getHasSignUp()
	return tonumber(self.hasSignUp) == 1
end

return FestivalActivitiesAnswerQuestionRaceController
