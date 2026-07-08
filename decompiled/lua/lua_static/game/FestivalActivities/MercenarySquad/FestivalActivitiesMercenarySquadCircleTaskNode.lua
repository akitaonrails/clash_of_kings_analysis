-- 佣兵小队环任务node
local FestivalActivitiesMercenarySquadCircleTaskNode = class("FestivalActivitiesMercenarySquadCircleTaskNode", cc.Node)

function FestivalActivitiesMercenarySquadCircleTaskNode:create()
	local view = FestivalActivitiesMercenarySquadCircleTaskNode.new()
    Drequire("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadCircleTaskNode_ui"):create(view, 0)
    if view:initView() then
        return view
    else
    	return nil
    end
end

function FestivalActivitiesMercenarySquadCircleTaskNode:initView( )
	self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
	self.roundScore = 0
	self:sendCmdGetData()
	return true
end

function FestivalActivitiesMercenarySquadCircleTaskNode:sendCmdGetData()
    self.msCtrl:requestData("linkTask")
end

function FestivalActivitiesMercenarySquadCircleTaskNode:onEnter()
	registerScriptObserver(self, self.refreshView, "MsgMercenarySquadLinkTaskCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgMercenarySquadLinkRefreshCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgMercenarySquadRemindCommand")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function FestivalActivitiesMercenarySquadCircleTaskNode:onExit()
	unregisterScriptObserver(self, "MsgMercenarySquadLinkTaskCommand")
	unregisterScriptObserver(self, "MsgMercenarySquadLinkRefreshCommand")
	unregisterScriptObserver(self, "MsgMercenarySquadRemindCommand")
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
end

function FestivalActivitiesMercenarySquadCircleTaskNode:update(t)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.linkEndTime and now/1000 < self.linkEndTime then
		local leftTime = self.linkEndTime - now/1000
		leftTime = math.max(0, leftTime)
		local totalTime = self.linkEndTime - self.linkStartTime 
		self.ui.m_progressTime:setScaleX(math.max(0, totalTime-leftTime)/totalTime)
		self.ui.m_lblCircleTime:setString(getLang("42804541", CC_SECTOA(leftTime)))
	end

	if self.remindEndTime and now/1000 < self.remindEndTime and self.remindTime > 0 then
		local leftTime = self.remindEndTime - now/1000
		self.ui.m_lblRemindTime:setString(CC_SECTOA(leftTime))
		self.ui.m_btnNotice:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNotice, getLang("623726"))
	else
		self.ui.m_btnNotice:setEnabled(true)
		self.ui.m_lblRemindTime:setString("")
	end
end

function FestivalActivitiesMercenarySquadCircleTaskNode:refreshView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "FestivalActivitiesMercenarySquadCircleTaskNode", 10)
	self.ui.m_lblCanCircleNum:setString(getLang("42804534", tbl.curLink, tbl.maxLink))
	self.ui.m_lblCircleNum:setString(getLang("42804535", tbl.curRound, tbl.maxRound))
	self.roundScore = atoi(tbl.roundScore)
	self.ui.m_btnReward:setVisible(true)
	self.ui.m_lblCirclePer:setString(self.roundScore)
	self.m_allPlayerdata = {}
	for i=1, self.msCtrl.getTeamMemMaxNum() do
		local oneData = {}
		if i <= #tbl.linkAry then
			table.insert(self.m_allPlayerdata, #self.m_allPlayerdata+1, tbl.linkAry[i])
		else
			table.insert(self.m_allPlayerdata, #self.m_allPlayerdata+1, oneData)
		end
	end
	self.ui:setTableViewDataSource("m_listHeadTableView", self.m_allPlayerdata)
	self.isFinishLinkTask = false
	self.isMine = (tbl.curUid == utils.getSelfUid()) -- 当前轮到自己
	self.ui.m_btnRefresh:setVisible(self.isMine)
	self.ui.m_btnNotice:setVisible(not self.isMine)
	self.taskInfo = self.msCtrl:getLinkTaskInfoById(tbl.curTask)
	self.ui.m_lblTaskDes:setString(getLang(self.taskInfo.description, self.taskInfo.target_num))
	self.ui.m_lblNowProcess:setString(tbl.curValue .. "/" .. (self.taskInfo.target_num or 0))
	self.ui.m_progressNow:setScaleX(math.max(0, math.min(1, tonumber(tbl.curValue)/tonumber(self.taskInfo.target_num or "1"))))
	self.curPlayerInfo = self:getActPlayerInfo(tbl)
	self.ui.m_nameTitle:setString(self.curPlayerInfo.name or "")
	self.ui.m_lblRefreshGold:setString(self.msCtrl:getRefreshGoldNum())
	self:setHead()
	self.linkEndTime = tonumber(tbl.outTime) or 0
	self.linkStartTime = tonumber(tbl.curStart) or 0
	self.remindEndTime = tonumber(tbl.remindDelay) + tonumber(tbl.remindTime)
	self.remindTime = tonumber(tbl.remindTime) or 0
	local now = WorldController:call("getInstance"):call("getTime")
	if self.remindEndTime > 0 and now/1000 > self.remindEndTime and self.remindTime > 0 then
		self.ui.m_btnNotice:setEnabled(false)
	else
		self.ui.m_btnNotice:setEnabled(true)
	end
	
	self.ui.m_nodePlayer:setVisible(not self.isFinishLinkTask)
	self.ui.m_nodeCircleProcess:setVisible(not self.isFinishLinkTask)
	self.ui.m_nodeTaskProcess:setVisible(not self.isFinishLinkTask)
	self.ui.m_lblFinishCircle:setVisible(self.isFinishLinkTask)
end

function FestivalActivitiesMercenarySquadCircleTaskNode:getActPlayerInfo(tbl)
	local playerInfo = {}
	if tbl.linkAry then
		for i=1, #tbl.linkAry do
			if tbl.linkAry[i].uid == tbl.curUid then
				if not (tbl.curRound == tbl.maxRound 
				and tbl.curLink == tbl.maxLink 
				and atoi(tbl.curValue) >= atoi(self.taskInfo.target_num)) then 
					playerInfo = tbl.linkAry[i]
				else
					self.isFinishLinkTask = true
				end
			end
		end
	end
	return playerInfo
end

function FestivalActivitiesMercenarySquadCircleTaskNode:setHead()
    self.ui.m_picNode:removeAllChildren()
    if self.curPlayerInfo.pic then
        local picName = self.curPlayerInfo.pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
        self.ui.m_picNode:addChild(pic)

        local picVer = atoi(self.curPlayerInfo.picVer)
        local uid = self.curPlayerInfo.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
        end
    end
end

function FestivalActivitiesMercenarySquadCircleTaskNode:onClickReward()
	self.msCtrl:openTaskPointRewardView(self.roundScore)
end

function FestivalActivitiesMercenarySquadCircleTaskNode:onClickRefresh()
	self.msCtrl:requestData("linkRefresh")
end

function FestivalActivitiesMercenarySquadCircleTaskNode:onClickNotice()
	self.ui.m_btnNotice:setEnabled(false)
	self.msCtrl:requestData("msRemind")
end

return FestivalActivitiesMercenarySquadCircleTaskNode