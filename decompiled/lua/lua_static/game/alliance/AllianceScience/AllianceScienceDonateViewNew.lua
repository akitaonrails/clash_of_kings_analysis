local AllianceScienceDonateViewNew = class("AllianceScienceDonateViewNew", PopupBaseView)
local MSG_AL_SCIENCE_PUSH = "msg_al_science_push"

function AllianceScienceDonateViewNew:create(scienceId)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)

	local view = AllianceScienceDonateViewNew.new()
    Drequire("game.alliance.AllianceScience.AllianceScienceDonateViewNew_ui"):create(view, 0)
	if view:initView(scienceId) then
		return view
	end
end

function AllianceScienceDonateViewNew:onEnter()
    registerScriptObserver(self, self.onDonateEnd, "msg_science_donate")
    registerScriptObserver(self, self.onUpdate, "msg_science_donate_refresh")
    registerScriptObserver(self, self.updateFreeBtn, "AllianceScienceDonateViewNew_updateFreeBtn")
    --self:startSchedule()
    self:reqRefresh()
end

function AllianceScienceDonateViewNew:onExit()
	unregisterScriptObserver(self, "msg_science_donate")
    unregisterScriptObserver(self, "msg_science_donate_refresh")
    unregisterScriptObserver(self, "AllianceScienceDonateViewNew_updateFreeBtn")
	self:endSchedule()
end

function AllianceScienceDonateViewNew:onDonateEnd(dict)
    if dict then
        local params = dictToLuaTable(dict)
        local crit = tonumber(params.crit)
        local contributeValue = params.contributeValue
        if crit == 1 then
            CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", getLang("115808", tostring(contributeValue), tostring(contributeValue)), 3, 300, false)
        else
            CCCommonUtilsForLua:call("flyHint", "Contribution_icon.png", "", getLang("53142861", tostring(crit), tostring(contributeValue), tostring(contributeValue)), 3, 300, false)
        end
    end
    self:updateInfo()
end

function AllianceScienceDonateViewNew:reqRefresh()
    ScienceController:call("startDonateRefreshNew", self.m_scienceId)
end

function AllianceScienceDonateViewNew:startSchedule()
    if not self.entry then
        local function updateTime(dt) self:updateTime(dt) end 
        self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateTime, 1.0, false)
    end
end

function AllianceScienceDonateViewNew:endSchedule()
	if self.entry then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function AllianceScienceDonateViewNew:initView(scienceId)
    self.m_scienceId = scienceId

    local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
    local info = sMap[self.m_scienceId]
    self.m_scienceInfo = info
    local icon = CCLoadSprite:call("createSprite", info:getProperty("icon")..".png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 130, true)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon)

    local scienceId = info:getProperty("scienceId")
    local des = info:getProperty("des")

    self.ui.m_desLabel:setString(getLang(des))
    self.ui.m_curLabel:setString(getLang("115803"))
    self.ui.m_nextLabel:setString(getLang("115804"))
    self.ui.m_titleLabel:setString(getLang("53142805"))
    self.ui.m_goldTime:setString(getLang("53142802"))
    self.ui.m_goldDes:setString(getLang("53142805"))
    self.ui.m_freeDes:setString(getLang("53142805"))
    self.ui.m_title2:setString(getLang("53142801"))

    self.ui.m_curNumLabel:setPositionX(self.ui.m_curLabel:getPositionX() + self.ui.m_curLabel:getContentSize().width + 10)
    self.ui.m_nextNumLabel:setPositionX(self.ui.m_nextLabel:getPositionX() + self.ui.m_nextLabel:getContentSize().width + 10)

    local sumStars = info:getProperty("sumStars")
    self.m_starBar = Drequire("game.alliance.AllianceScience.CCStarBar"):createStarBar(sumStars)
    self.ui.m_starNode:addChild(tolua.cast(self.m_starBar, "cc.Node"))

    local level = info:getProperty("level")
    local maxLv = info:getProperty("maxLv")
    local sumStars = info:getProperty("sumStars")
    if maxLv == 0 then
        self.ui.m_starNode:setVisible(false)
        self.ui.m_tipBtn:setPositionY(self.ui.m_tipBtn:getPositionY() + 30)
        self.ui.m_nodeProgressParent:setPositionY(self.ui.m_nodeProgressParent:getPositionY() + 30)
        self.ui.m_curLabel:setString("")
        self.ui.m_curNumLabel:setString("")
        self.ui.m_nextLabel:setString("")
        self.ui.m_nextNumLabel:setString("")
    elseif (level == maxLv) then
        self.ui.m_nextLabel:setString("")
        self.ui.m_nextNumLabel:setString("")
        self.m_starBar:setProgress(sumStars, 1, true)
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")
    self.ui.m_recNode:setVisible(rank >= 4)

    self.ui.m_recSp:setVisible(false)

    --self:updateInfo()
    self:initCResponseHandler()
    
    return true
end

function AllianceScienceDonateViewNew:updateInfo()
    local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
    local info = sMap[self.m_scienceId]

    local destip = CCCommonUtilsForLua:call("getPropById", tostring(self.m_scienceId), "destip")
    local para2 = info:getProperty("para2")
    self.ui.m_curNumLabel:setString(getLang(destip, para2))
    local nextPara2 = info:getProperty("nextPara2")
    self.ui.m_nextNumLabel:setString(getLang(destip, nextPara2))

    local curStar = info:getProperty("curStar")
	local sumStars = info:getProperty("sumStars")
    local level = info:getProperty("level")
	local maxLv = info:getProperty("maxLv")
    local currentPro = info:getProperty("currentPro")
	local needPro = info:getProperty("needPro")
    local finishTime = info:getProperty("finishTime")
    local isRecommended = info:getProperty("isRecommended")

    if (level ~= maxLv or maxLv == 0) then
		if (currentPro >= needPro and curStar == sumStars) then
			self.m_starBar:setProgress(curStar, currentPro, true)
		else
			self.m_starBar:setProgress(curStar, currentPro)
		end
	end

    if maxLv ~= 0 then
        if (finishTime > getWorldTime() or level == maxLv) or (curStar == sumStars and currentPro >= needPro) then
            self.ui.m_midNode:setVisible(false)
            self.ui.m_bottomNode:setVisible(false)
            self.ui.m_noticeLabel:setVisible(true)
            self.ui.m_recSp:setVisible(isRecommended)
            self.ui.m_recNode:setVisible(false)
            if level == maxLv then
                self.ui.m_nextNumLabel:setString("")
            end
            return
        end
    end

    self.ui.m_barLabel:setString(CC_CMDITOA(currentPro) .. "/" .. CC_CMDITOA(needPro))
    if maxLv == 0 then
        self.ui.m_barLabel:setString("+∞")
        self.ui.m_curNumLabel:setString("")
    end
    local scaleX = tonumber(currentPro) / tonumber(needPro)
    if scaleX > 1 then scaleX = 1 end
    self.ui.m_progressBar:setScaleX(scaleX)


    self.m_isRecommended = isRecommended
    local addRate = ScienceController:call("getInstance"):getProperty("m_addRate")
    local dp = info:getProperty("dp")
    local contributeValue = info:getProperty("contributeValue")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local rank = allianceInfo:getProperty("rank")

    if isRecommended then
        dp = math.floor(dp * (1 + addRate))
        contributeValue = math.floor(contributeValue * (1 + addRate))
        self.ui.m_recSp:setVisible(true)
        self.ui.m_recShow:setVisible(true)
        self.ui.m_notRecShow:setVisible(false)
        self.ui.m_rewardLabel:setString(getLang("53142809", tostring(addRate * 100).."%"))
    else
        self.ui.m_recSp:setVisible(false)
        self.ui.m_recShow:setVisible(false)
        self.ui.m_notRecShow:setVisible(true)
        self.ui.m_rewardLabel:setString("")
        if rank >= 4 then
            self.ui.m_rewardLabel:setString(getLang("53142862", tostring(addRate * 100).."%"))
        end
    end

    self.ui.m_rewardNum1:setString(tostring(dp))
    self.ui.m_rewardNum2:setString(tostring(contributeValue))
    self.ui.m_rewardNum3:setString(tostring(contributeValue))


    local curGold = playerInfo:getProperty("gold")
    local needGold = info:getProperty("needGold")
    self.m_needGold = needGold
    self.ui.m_goldNum:setString(tostring(needGold))
    if curGold < needGold then
        self.ui.m_goldNum:setColor(cc.c3b(255, 0, 0))
        self.ui.m_goldBtn:setEnabled(false)
    else
        self.ui.m_goldNum:setColor(cc.c3b(241, 232, 6))
        self.ui.m_goldBtn:setEnabled(true)
    end

    local resourceCostType = info:getProperty("resourceCostType")
    local resourceCostValue = info:getProperty("resourceCostValue")
    self.m_resourceCostType = resourceCostType
    self.m_resourceCostValue = resourceCostValue
    local icon = CCCommonUtilsForLua:call("getResourceIconByType", tonumber(resourceCostType))
    local iconSp = CCLoadSprite:call("getSF", icon)
    if iconSp then
        self.ui.m_resCostIcon:setSpriteFrame(iconSp)
    end

    self.m_maxNum = ScienceController:call("getInstance"):getProperty("m_asdMaxNum")
    self.m_curNum = ScienceController:call("getInstance"):getProperty("m_asdRemainNum")
    self.m_nextRecoverTime = ScienceController:call("getInstance"):getProperty("m_asdNextRecoverTime")
    if self.m_nextRecoverTime == 0 or self.m_maxNum == self.m_curNum then
        self.ui.m_freeTime:setString(getLang("53142803", tostring(self.m_curNum), tostring(self.m_maxNum)))
        self.ui.m_cdTime:setString("")
        self:endSchedule()
    else 
        self:updateTime(0)
        self:startSchedule()
    end

    self:updateFreeBtn()

    if self.m_cresponseNode then
        self.m_cresponseNode:onResponse({}, true)
    end

end

function AllianceScienceDonateViewNew:updateFreeBtn()
    self.ui.m_resNum:setString(tostring(self.m_resourceCostValue))
    local enough = CCCommonUtilsForLua:call("isEnoughResourceByType", self.m_resourceCostType, self.m_resourceCostValue)
    if not enough then
        self.ui.m_resNum:setColor(cc.c3b(255, 0, 0))
    else 
        self.ui.m_resNum:setColor(cc.c3b(220, 220, 220))
    end
    self.ui.m_freeBtn:setEnabled(enough and self.m_curNum > 0)
end

function AllianceScienceDonateViewNew:onUpdate()
    self:updateInfo()
end

function AllianceScienceDonateViewNew:updateTime(dt)
    local curWorldTime = getTimeStamp()
    local configTime = ScienceController:call("getInstance"):getProperty("m_asdRecoverConfigTime")
    local leftTime 
    if curWorldTime < self.m_nextRecoverTime then
        leftTime = self.m_nextRecoverTime - curWorldTime
    elseif curWorldTime > self.m_nextRecoverTime and curWorldTime - self.m_nextRecoverTime < 1 then
        self.m_curNum = self.m_curNum + 1
        self.m_nextRecoverTime = self.m_nextRecoverTime + configTime
        leftTime = self.m_nextRecoverTime - curWorldTime
        self:updateFreeBtn()

    end

    self.ui.m_freeTime:setString(getLang("53142803", tostring(self.m_curNum), tostring(self.m_maxNum)))
    if self.m_curNum == self.m_maxNum then
        self:endSchedule()
        self.m_nextRecoverTime = 0
        self.ui.m_cdTime:setString("")
    else 
        self.ui.m_cdTime:setString(getLang("53142804", CC_SECTOA(leftTime)))
    end
end

function AllianceScienceDonateViewNew:onClickFree()
    if not self.ui.m_freeBtn:isEnabled() then
        self.ui.m_freeBtn:setEnabled(false)
        return
    end
    self.ui.m_freeBtn:setEnabled(false)
    ScienceController:call("startDonateNew", self.m_scienceId, 2)
    return true
end

function AllianceScienceDonateViewNew:onClickGold()
    local function confirmFunc()
        ScienceController:call("startDonateNew", self.m_scienceId, 1)
	end
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    local key = "GoldUseConfirm_"..uid.."_AllianceScienceDonateViewNew"
    local time = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
    local tomorrowTime = GlobalDataCtr.getTomorrowTime()
    if tomorrowTime > time then
        local name = CCCommonUtilsForLua:call("getResourceNameByType", 5) 
        YesNoDialog:call("showButtonAndGold", getLang("53142807", tostring(self.m_needGold), name), cc.CallFunc:create(confirmFunc), getLang("53142805"), tonumber(self.m_needGold), "", "AllianceScienceDonateViewNew")
    else 
        confirmFunc()
    end

end

function AllianceScienceDonateViewNew:onClickTip()
    local tbl = {}
    tbl.info = getLang("53142860")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(tbl)
    PopupViewController:addPopupView(view)
end

function AllianceScienceDonateViewNew:onClickClose()
	self:closeSelf()
end

function AllianceScienceDonateViewNew:onClickRec()
    local type = self.m_isRecommended and 0 or 1
    local params = {
        {"scienceId", CCString:create(tostring(self.m_scienceId))},
        {"type", CCInteger:create(tonumber(type))}
    }
    utils.requestServer('al.targetscience.set.new', params, nil, function(tbl) 
        local sMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
        local recScienceId = tonumber(tbl.recScienceId)
        local cancelScienceId = tonumber(tbl.cancelScienceId)
        if not string.isNilOrEmpty(recScienceId) and sMap[recScienceId] then
            local scienceInfo = sMap[recScienceId]
            scienceInfo:setProperty("isRecommended", true)
            CCSafeNotificationCenter:postNotification(MSG_AL_SCIENCE_PUSH, CCInteger:create(recScienceId))
            local name = getLang(self.m_scienceInfo:getProperty("name"))
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("53142864", name))
        end
        if not string.isNilOrEmpty(cancelScienceId) and sMap[cancelScienceId] then
            local scienceInfo = sMap[cancelScienceId]
            scienceInfo:setProperty("isRecommended", false)
            local t = {m_scienceId = cancelScienceId, m_isuse = false}
            CCSafeNotificationCenter:postNotification(MSG_AL_SCIENCE_PUSH, CCInteger:create(cancelScienceId))
            if cancelScienceId == self.m_scienceId then
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("53142863"))
            end
        end
        CCSafeNotificationCenter:postNotification("msg_science_donate_refresh")
    end)
end

function AllianceScienceDonateViewNew:initCResponseHandler()
    local params = {}
    params.clickBtn = self.ui.m_freeBtn
    params.moduleType = 20260209
    params.requestFun = function()
        return self:onClickFree()
    end
    params.canRequest = function()
        return self.ui.m_freeBtn:isEnabled()
    end
    params.key = "alliance_science_donate_longpress"
    params.key2 = "alliance_science_donate_longpress"
    params.dsTime = 0.03

    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end



return AllianceScienceDonateViewNew