-- 答题活动 入口界面
local GameKnowledgeEnterView = class("GameKnowledgeEnterView",
	function()
		return PopupBaseView:create()
	end
)
GameKnowledgeEnterView.__index = GameKnowledgeEnterView

function GameKnowledgeEnterView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "GameKnowledge_face")
    local view = GameKnowledgeEnterView.new()
	Drequire("game.knowledge.GameKnowledgeEnterView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function GameKnowledgeEnterView:initView()
	self.gkCtrl = require("game.knowledge.GameKnowledgeController").getInstance()
    CCLoadSprite:doResourceByCommonIndex(205, true)
	self.rankStartTime = 0
	self.rankEndTime = 0
	self.questionCommitStartTime = 0
	self.questionCommitEndTime = 0
	self:addHead()
	return true
end

function GameKnowledgeEnterView:sendCmdGetData()
	utils.requestServer('study_plan.data', nil, nil, function ( tbl )
			-- dump(tbl, "study_plan.data", 10)
			self:refreshView(tbl)
	end )
end

function GameKnowledgeEnterView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function GameKnowledgeEnterView:onTipBtnClick()
	LuaController:call("showFAQ", "45317")
end

function GameKnowledgeEnterView:refreshView(tbl)
	self.rankStartTime = tonumber(tbl.rankStartTime) or 0
	self.rankEndTime = tonumber(tbl.rankEndTime) or 0
	self.questionCommitStartTime = tonumber(tbl.questionCommitStartTime) or 0
	self.questionCommitEndTime = tonumber(tbl.questionCommitEndTime) or 0
	self.gkCtrl.curPro = atoi(tbl.totalScore)
	self.gkCtrl:setBoxRewardData(tbl.palyerBoxInfo)
	self.ui.m_lblScore:setString(getLang("52101082", tbl.totalScore or 0))
	if atoi(tbl.rank) < 0 then
		self.ui.m_lblPlayer2:setString(getLang("132484", getLang("170042")))
	else
		self.ui.m_lblPlayer2:setString(getLang("132484", tbl.rank or 0))
	end
	
	self.ui.m_lblAnswer2:setString(getLang("52101083", tbl.todayScore or 0, tbl.todayMaxScore or 0))
end

function GameKnowledgeEnterView:addHead()
	self.ui.m_headNode:removeAllChildren()
	local info = {}
	info.uid = utils.getSelfUid() 
	info.pic = GlobalData:call("getPlayerInfo"):getProperty("pic")
	info.picVer = GlobalData:call("getPlayerInfo"):getProperty("picVer")
	info.picfraId = GlobalData:call("getPlayerInfo"):getProperty("pic")
    local pic = info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local picfraId = ""
    if info.picfraId and info.picfraId ~= "" then 
        picfraId = info.picfraId
    end

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 93)
	self.ui.m_headNode:addChild(head)
end

function GameKnowledgeEnterView:updateTime(t)

end

function GameKnowledgeEnterView:onEnter()
	UIComponent:call("showPopupView", 1)
    local function update(dt) self:updateTime(dt) end
	self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
	self:sendCmdGetData()
end

function GameKnowledgeEnterView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function GameKnowledgeEnterView:onClickRank(pSender, event)
	local now = WorldController:call("getInstance"):call("getTime")
	if now >= self.rankStartTime and now < self.rankEndTime then
		local view = Drequire('game.knowledge.GameKnowledgeRank'):create()
		PopupViewController:addPopupInView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52101081"))
	end
end

function GameKnowledgeEnterView:onClickAnswer(pSender, event)
	local view = Drequire("game.knowledge.GameKnowledgeQuestionView"):create(2)
    PopupViewController:addPopupInView(view)
end

function GameKnowledgeEnterView:onClickStudy(pSender, event)
	local view = Drequire("game.blog.PosterMainView"):create(2)
    PopupViewController:addPopupInView(view)
end

function GameKnowledgeEnterView:onClickMake(pSender, event)
	local now = WorldController:call("getInstance"):call("getTime")
	if now >= self.questionCommitStartTime and now < self.questionCommitEndTime then
		local view = Drequire("game.knowledge.GameKnowledgeQuestionView"):create(1)
		PopupViewController:addPopupInView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52101081"))
	end
end

return GameKnowledgeEnterView
