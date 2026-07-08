local RoomDoorView = class("RoomDoorView", PopupBaseView)

function RoomDoorView:ctor()
    Drequire("game.Battlefield.room.RoomDoorView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    self:initView()
end

function RoomDoorView:initView()
    self.ui.m_nodePhase:setVisible(false)
    self.ui.m_nodeSeason:setVisible(false)
    self.ui.m_nodeSeasonBtn:setVisible(false)
    self.ui.m_listBtn:setVisible(false)

    local picSize = self.ui.m_sprBg:getContentSize()
    local winSize = cc.Director:getInstance():getIFWinSize()
    local scale = math.max(winSize.width / picSize.width, winSize.height / picSize.height)
    self.ui.m_sprBg:setScale(scale)

    self.ctl:reqBaseData()
end

function RoomDoorView:refreshView(param)
    local data = dictToLuaTable(param)
    -- 段位
    if data.phaseId then
        self.ui.m_nodePhase:setVisible(true)

        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","war_trial_rank",data.phaseId,"icon")
        iconName = string.join("", iconName, ".png")
	    CCCommonUtilsForLua:call("setButtonSprite", self.ui.m_btnPhase, iconName)
        self.ui.m_btnPhase:setScale(0.6)

        local phaseName = CCCommonUtilsForLua:call("getPropByIdGroup","war_trial_rank",data.phaseId,"name")
        self.ui.m_labelPhase1:setString(getLang(phaseName, tostring(atoi(data.star) + 1)))
        
        -- 保护值
        local textProtect = string.join("", getLang("52145832"), ": ", CC_ITOA_K(atoi(data.protect)))--52145832=保护分
        self.ui.m_labelPhase2:setString(textProtect)
    else
        self.ui.m_nodePhase:setVisible(false)
    end
    -- 赛季
    if data.seasonId then
        self.ui.m_nodeSeason:setVisible(false)
        self.ui.m_nodeSeasonBtn:setVisible(false)
        self.ui.m_listBtn:setVisible(false)

        local function func(v)
            self.ui.m_nodeSeason:setVisible(true)

            self.seasonState = data.state   --FIGHT作战阶段  PEACE 休战阶段  AWARD发奖
            self.startTime = atoi(data.startTime) / 1000
            self.endTime = atoi(data.endTime) / 1000
            self.duration = atoi(data.duration) / 1000 + self.startTime
            self.startDialog = v.startdialog
            self.endDialog = v.enddialog
            self.ui.m_labelSeason:setString(string.join("", "S", data.seasonId))
            self.ui.m_listBtn:setVisible(self.seasonState == "FIGHT")
            if self.scheduler then
                self:getScheduler():unscheduleScriptEntry(self.scheduler)
                self.scheduler = nil
            end
            self:updateView()
            self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
        end

        local xmldata = CCCommonUtilsForLua:getGroupByKey("war_trial_season")
        local xmlTable = {}
        local isFind = false
        for _,v in pairs(xmldata or {}) do
            table.insert(xmlTable, v)
            if v.seasonid == data.seasonId then
                isFind = true
                func(v)
                break
            end
        end
        if isFind == false then
            table.sort(xmlTable, function(a, b)
                return atoi(a.seasonid) < atoi(b.seasonid)
            end)
            func(xmlTable[#xmlTable])
        end
    else
        self.ui.m_listBtn:setVisible(true)
    end

    -- 可以进战场
    if atoi(data.start) > 0 then
        self.ui.m_listBtn:setEnabled(false)
        BattlefieldController.getInstance():reqAncestralTestEnter()
    -- 已经在房间
    elseif atoi(data.roomId) > 0 or atoi(data.teamId) > 0 then 
        GameController:call("showWaitInterface")
        self.ctl:reqRoomInfo() 
    end
end

function RoomDoorView:updateView()
    local stamp = getTimeStamp()
    if self.seasonState == "FIGHT" then
        if stamp < self.duration then
            self.ui.m_labelSeasonTip:setString(getLang("52145801", format_time(self.duration - stamp))) --52145801=赛季结束时间：{0}
        else
            self.ui.m_listBtn:setVisible(false)
            self.ui.m_labelSeasonTip:setString(getLang("52145802", format_time(self.endTime - stamp))) --52145802=休赛期
        end
    elseif stamp < self.endTime then
        self.ui.m_labelSeasonTip:setString(getLang("52145802", format_time(self.endTime - stamp))) --52145802=休赛期
    else
        self.ctl:reqBaseData()
    end
end

function RoomDoorView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.pubg.baseData")
    if self.seasonState then
        if self.scheduler then
            self:getScheduler():unscheduleScriptEntry(self.scheduler)
            self.scheduler = nil
        end
        self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
    end
end

function RoomDoorView:onExit()
    unregisterScriptObserver(self, "msg.pubg.baseData")
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
        self.scheduler = nil
    end
end

function RoomDoorView:onClickRank()
    local config = {
        seasonState = self.seasonState,
        startTime = self.startTime,
        duration = self.duration,
        endTime = self.endTime,
    }
    local view = Drequire("game.Battlefield.room.PubgSeasonRankView").new(config)
    PopupViewController:addPopupInView(view)
end

function RoomDoorView:onClickShop()
    local view = Drequire("game.Battlefield.room.PubgStoreView").new()
    PopupViewController:addPopupInView(view)
end

function RoomDoorView:onClickList()
    local view = Drequire("game.Battlefield.room.RoomListView").new()
    PopupViewController:addPopupInView(view)
end

function RoomDoorView:onClickBtnInfo()
    FaqHelper:call("showSingleFAQ", "45320")
end

function RoomDoorView:onClickSeason()
    local stamp = getTimeStamp()
    if self.seasonState == "FIGHT" and stamp >= self.startTime and stamp < self.duration then
        local view = Drequire("game.Battlefield.room.RoomSeasonStartDialog").create(self.startDialog)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.Battlefield.room.RoomSeasonEndDialog").create(self.endDialog)
        PopupViewController:addPopupView(view)
    end
end

function RoomDoorView:onClickBtnPhase()
    
end

function RoomDoorView:onClickBtnPhaseInfo()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52145833")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return RoomDoorView