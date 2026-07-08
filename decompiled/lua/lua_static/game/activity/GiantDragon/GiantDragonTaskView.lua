-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 任务页面

local GiantDragonTaskView = class("GiantDragonTaskView", PopupBaseView)

local SHOP_NUM = 3
function GiantDragonTaskView:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonTaskView.ccbi",0,nil,true,
    {"onClickBtnFaq", "onOpenCooperation", "onBtnOpenBox", "onClickTaskRwd", "onClickLineTaskRwd"})
	self:initView(data)
end

function GiantDragonTaskView:initView(data)
    self:getMgrIns():getEvent('refreshViewEvent'):add(self.refreshView,self)
    self:getMgrIns():getEvent('refreshCooperation'):add(self.refreshCooperation,self)
    self:initStaticTxt()
    self:initAnimAndParNode()
    self.m_curGourpIdx = 1

    if self:getMgrIns():checkOpen() then
        self:getMgrIns():reqData()
    else
        self:refreshView(data)
    end
    return true
end

function GiantDragonTaskView:initFlagNodes(groupList)
    self.m_flagNodeTbl = {}
    local posTbl = {
        ccp(-220, 150), ccp(220, 150),
        ccp(-220, -100), ccp(220, -100),
    }
    for idx, pos in ipairs(posTbl) do
        local _node = Drequire('game.activity.GiantDragon.GiantDragonTaskNode'):create()
        local params = {
            pareIns = self,
            nodeData = groupList[idx],
        }
        _node:refreshCell(params, idx)
        _node:setPosition(pos)
        self.ui.m_flagBase:addChild(_node)
        table.insert(self.m_flagNodeTbl, _node)
    end
end

function GiantDragonTaskView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_taskTitle, '52247001'},
        {self.ui.m_lineTaskTitle, '52247002'},
        {self.ui.m_boxDes, '52246998'},
        {self.ui.m_gotText1, '164236'},
        {self.ui.m_gotText2, '164236'},
        {self.ui.m_gotText3, '164236'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end
    local itemId = self:getMgrIns():getOpenTaskItemId()
    local itemName = utils.getItemNameByItemId(itemId)
    self.ui.m_lineTaskDes:setString(getLang('52247003', itemName))
end

function GiantDragonTaskView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

--特殊特效动画在这里添加
function GiantDragonTaskView:initAnimAndParNode( )
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode1:addChild(particle1)
            self.ui.m_parNode1:setVisible(false)
        end
        local particle2 = ParticleController:call("createParticle", resName)
        if particle2 then
            self.ui.m_parNode2:addChild(particle2)
            self.ui.m_parNode2:setVisible(false)
        end
        local particle3 = ParticleController:call("createParticle", resName)
        if particle3 then
            self.ui.m_parNode3:addChild(particle3)
            self.ui.m_parNode3:setVisible(false)
        end
    end
end

function GiantDragonTaskView:refreshView(data)
    if not table.isNilOrEmpty(data) then
        self.m_data = data
    end
    local groupList = data.taskGroup.groupList
    table.sort(groupList, function(a, b)
        return atoi(a.groupIndex) < atoi(b.groupIndex)
    end)
    if not self.m_hadInit then
        self.m_hadInit = true
        self:initFlagNodes(groupList)
    else
        self:refreshFlagNodes(groupList)
    end
    self:toggleIdx(self.m_curGourpIdx)

    local getStatus = self:getMgrIns():getCurDataMem('allGroupAwardStatus')
    local canGet = self:getMgrIns():checkBoxCanGetReward()
    self.ui.m_parNode1:setVisible(canGet and getStatus == '0')
    self.ui.m_redDot:setVisible(canGet and getStatus == '0')
    self.ui.m_gotNode1:setVisible(getStatus == '1')
end

function GiantDragonTaskView:toggleIdx( curGourpIdx )
    if self.m_curGourpIdx ~= curGourpIdx then
        self.m_curGourpIdx = curGourpIdx
    end

    for _, flagNode in ipairs(self.m_flagNodeTbl) do
        flagNode:refreshSelected(curGourpIdx)
    end

    self.ui.m_lineTaskTime:setVisible(false)
    local groupTxtTbl = self:getMgrIns():getGroupTxtTbl()
    local titleTxt = table.concat({getLang(groupTxtTbl[curGourpIdx][1]), ' ', getLang(groupTxtTbl[curGourpIdx][2])})
    self.ui.m_groupTitleTxt:setString(titleTxt)

    local groupList = self.m_data.taskGroup.groupList
    local groupData = groupList[curGourpIdx]
    local finishCount = 0
    for i = 1, 2 do
        local taskData = self:getMgrIns():getTaskDataById(groupData['groupTaskId' .. i])
        local dialogNode = self.ui['m_taskDialog'..i]
        dialogNode:setString('')
        local processNode = self.ui['m_process'..i]
        processNode:setString('')
        if self:getMgrIns():checkGoupTaskOpen(curGourpIdx) then
            self:setTaskNode(taskData, dialogNode, processNode)
            local process = atoi(taskData.process)
            local targetNum = atoi(taskData.targetNum)
            if process >= targetNum then
                finishCount = finishCount + 1
            end
        end
    end
    -- 普通任务完成数
    self.m_taskFinishCount = finishCount
    -- self.ui.m_btnTaskRwd:setEnabled(groupData.groupAwardStatus == '0')
    self.ui.m_parNode2:setVisible(finishCount >= 2 and groupData.groupAwardStatus == '0')
    self.ui.m_gotNode2:setVisible(groupData.groupAwardStatus == '1')
    -- self.ui.m_btnLineTaskRwd:setEnabled(groupData.lineAwardStatus == '0')
    self.ui.m_parNode3:setVisible(self:checkCanGetLineReward() and groupData.lineAwardStatus == '0')
    self.ui.m_gotNode3:setVisible(groupData.lineAwardStatus == '1')
    self.ui.m_processAll:setString(finishCount .. "/2")
    self.ui.m_taskRedDot:setVisible(finishCount == 2 and groupData.groupAwardStatus == '0')
    self.ui.m_lineTaskRedDot:setVisible(self:checkCanGetLineReward() and groupData.lineAwardStatus == '0')
    self.ui.m_lineTaskRwdNode:setVisible(self:checkCanShowLineRwd())


    local acLineTask = self:getMgrIns():checkActiviyLineData(groupData.groupIndex)
    local showOpenIcon = acLineTask or self:getMgrIns():checkGroupUuidValid(groupData)
    local sprName = showOpenIcon and 'GiantDragon_openIcon.png' or 'GiantDragon_plusIcon.png'
    local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
    if picFrame then
        self.ui.m_plusSpr:setSpriteFrame(picFrame)
    end

    self.ui.m_lineTaskDialog:setString('')
    self.ui.m_lineTaskProcess:setString('')
    self.m_myLineNodeData = nil
    self.ui.m_lineTaskDes:setVisible(not acLineTask)
    self.ui.m_inviteRedDot:setVisible(acLineTask and self:getMgrIns():checkCanInvitePlayer())
    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if acLineTask then
        local myLineNodeData = self:getMgrIns():getMyLineNodeData(lineData)
        if table.isNilOrEmpty(myLineNodeData) then  
            --当前协作任务找不到自己信息就是被踢了
            LuaController:flyHint("", "", getLang("52247012"))
            self:getMgrIns():resetLineData()
            local curData = self:getMgrIns():getData()
            self:refreshView(curData)
            return
        end
        local taskData = self:getMgrIns():getTaskDataById(myLineNodeData[1])
        self:setTaskNode(taskData, self.ui.m_lineTaskDialog, self.ui.m_lineTaskProcess)
        self.m_myLineNodeData = myLineNodeData
        self:refreshLineTaskProcess()
    elseif self:getMgrIns():checkGroupUuidValid(groupData) then
        self.ui.m_lineTaskDes:setString(getLang('107519'))
    elseif not table.isNilOrEmpty(lineData) and lineData.status == '0' then
        self.ui.m_lineTaskDes:setString(getLang('52247027'))
    else
        local itemId = self:getMgrIns():getOpenTaskItemId()
        local itemName = utils.getItemNameByItemId(itemId)
        self.ui.m_lineTaskDes:setString(getLang('52247003', itemName))
    end
end

function GiantDragonTaskView:setTaskNode( taskData, taskDialogNode, processNode )
    if not table.isNilOrEmpty(taskData)  then
        local process = atoi(taskData.process)
        local targetNum = atoi(taskData.targetNum)
        if atoi(taskData.task_type) == 53 or atoi(taskData.task_type) == 161 then
            -- 任务类型53  后端是使用加速多少秒，前端要转换
            process = math.floor(process/60)
            targetNum = math.floor(targetNum/60)
        end
        taskDialogNode:setString(getLang(taskData.name, targetNum))
        processNode:setString(string.format("%d/%d", process, targetNum))
    end
end

function GiantDragonTaskView:refreshFlagNodes(groupList)
    for idx, _node in ipairs(self.m_flagNodeTbl) do
        local params = {
            pareIns = self,
            nodeData = groupList[idx],
        }
        _node:refreshCell(params, idx)
    end
end

function GiantDragonTaskView:onCleanup()
    self:getMgrIns():getEvent('refreshViewEvent'):remove(self.refreshView,self)
    self:getMgrIns():getEvent('refreshCooperation'):remove(self.refreshCooperation,self)
end

function GiantDragonTaskView:onEnter()
    local nameId = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "name")
    if string.isNilOrEmpty(nameId) then
        nameId = "52246971"
    end
    self.ui.m_titleTxt:setString(getLang(nameId))
    UIComponent:call("showPopupView", 1)
    self:updateTimer()
end

function GiantDragonTaskView:onExit()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function GiantDragonTaskView:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52246988")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GiantDragonTaskView:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(getLang("52097713"))
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end

        if not table.isNilOrEmpty(self.m_myLineNodeData) then
            local gourpData = self:getMgrIns():getGroupDataByIndex(self.m_curGourpIdx)
            local curTime = getTimeStamp()
            local endTime = atoi(self.m_myLineNodeData[2]) / 1000
            local lastTime = endTime - curTime
            if lastTime > 0 and self.m_myLineNodeData[3] == '0' then
                self.ui.m_lineTaskTime:setVisible(true)
                self.m_needRefresh = true
                local processTxt = getLang('52247005') .. format_time(lastTime)
                self.ui.m_lineTaskTime:setString(processTxt)
            elseif self.m_needRefresh then
                self.m_needRefresh = false
                self:refreshLineTaskProcess()
            end
        end
    end)
end

function GiantDragonTaskView:refreshLineTaskProcess()
    if not self.m_myLineNodeData then
        return
    end
    local curTime = getTimeStamp()
    local endTime = atoi(self.m_myLineNodeData[2]) / 1000
    if curTime < endTime and self.m_myLineNodeData[3] == '0'  then
        return
    end
    self.ui.m_lineTaskTime:setVisible(true)
    self.ui.m_lineTaskTime:setColor(cc.c3b(85, 63, 31))
    local processTxt = getLang('52247012')
    local allProcess = self:getMgrIns():getLineDataAllProcess()
    if allProcess == 4 then
        processTxt = getLang('107519')
    elseif self.m_myLineNodeData[3] == '1' and self:getMgrIns():checkLineTaskNotFail() then
        processTxt = table.concat({getLang('52247006'), ':', allProcess, '/4'})
    else
        self.ui.m_lineTaskTime:setColor(cc.c3b(139, 29, 20))
    end
    self.ui.m_lineTaskTime:setString(processTxt)
end

function GiantDragonTaskView:onOpenCooperation( pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local groupList = self.m_data.taskGroup.groupList
    local groupData = groupList[self.m_curGourpIdx]
    local acLineTask = self:getMgrIns():checkActiviyLineData(groupData.groupIndex)
    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if not acLineTask and not self:getMgrIns():checkGroupUuidValid(groupData) then
        if not table.isNilOrEmpty(lineData) and lineData.status == '0' then
            LuaController:flyHint("", "", getLang("52247027"))
            return
        end
        local function cb()
            self:getMgrIns():reqStartLine(self.m_curGourpIdx)
        end
        local param = {
            id = self:getMgrIns():getOpenTaskItemId(),
            callback = cb,
        }
        local view = Drequire("game.activity.GiantDragon.GiantDragonConfirm"):create(param)
        PopupViewController:addPopupView(view)
    else
        local view = Drequire("game.activity.GiantDragon.GiantDragonCooperation"):create({groupData = groupData, refreshData = true})
        PopupViewController:addPopupView(view)
    end
end

function GiantDragonTaskView:onBtnOpenBox( pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local view = Drequire("game.activity.GiantDragon.GiantDragonTaskReward"):create(params)
    PopupViewController:addPopupView(view)
end

function GiantDragonTaskView:refreshCooperation(data)
    if table.isNilOrEmpty(data) then
        return
    end
    local curData = self:getMgrIns():getData()
    self:refreshView(curData)
end

function GiantDragonTaskView:onClickTaskRwd(pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local groupList = self.m_data.taskGroup.groupList
    local groupData = groupList[self.m_curGourpIdx]
    if self.m_taskFinishCount and self.m_taskFinishCount >= 2 and groupData.groupAwardStatus == '0' then
        self:getMgrIns():reqGetReward( 1, self.m_curGourpIdx)
    else
        -- 奖励预览
        local rewardData = self:getMgrIns():getCurDataMem('rewardList')[self.m_curGourpIdx]
        local rewardId = rewardData.groupRewardId
        local rwd_data = self:getMgrIns():getRewards(rewardId)

        local isSpecial, parseData = self:getMgrIns():checkSpecialReward(rwd_data)
        if isSpecial then
            local view = Drequire("commonView.RewardListShowViewAll"):create(parseData)
            PopupViewController:addPopupView(view)
        else
            local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
            view:setRateBtnStatus(false)
            PopupViewController:addPopupView(view)
        end
    end
end

function GiantDragonTaskView:onClickLineTaskRwd(pSender )
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if table.isNilOrEmpty(lineData) then
        return
    end
    if self:checkCanGetLineReward() then
        self:getMgrIns():reqGetReward(3,self.m_curGourpIdx)
    elseif atoi(lineData.groupIndex) == self.m_curGourpIdx then
        local ownerUid = lineData.uid1
        local myUid = PlayerInfoController:getUid()
        local rewardData = self:getMgrIns():getCurDataMem('rewardList')[self.m_curGourpIdx]
        local rewardId = ownerUid == myUid and rewardData.createRewardId or rewardData.assistorRewardId
        local rwd_data = self:getMgrIns():getRewards(rewardId)
        local isSpecial, parseData = self:getMgrIns():checkSpecialReward(rwd_data)
        if isSpecial then
            local view = Drequire("commonView.RewardListShowViewAll"):create(parseData)
            PopupViewController:addPopupView(view)
        else
            local view = Drequire("commonView.RewardListShowView"):create({reward = rwd_data.data})
            view:setRateBtnStatus(false)
            PopupViewController:addPopupView(view)
        end
    end
end

function GiantDragonTaskView:checkCanGetLineReward()
    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if table.isNilOrEmpty(lineData) then
        return false
    end
    local groupList = self.m_data.taskGroup.groupList
    local groupData = groupList[self.m_curGourpIdx]
    if groupData.lineAwardStatus == '1' then
        return false
    end
    if self:getMgrIns():checkGroupUuidValid(groupData)
    and (atoi(lineData.groupIndex) ~= self.m_curGourpIdx or lineData.status == '1') then
        return true
    end
    return false
end

function GiantDragonTaskView:checkCanShowLineRwd()
    if table.isNilOrEmpty(self.m_data) then
        return false
    end
    local lineData = self:getMgrIns():getCurDataMem('lineData')
    if table.isNilOrEmpty(lineData) then
        return false
    end
    local groupList = self.m_data.taskGroup.groupList
    local groupData = groupList[self.m_curGourpIdx]
    if self:getMgrIns():checkGroupUuidValid(groupData)
    or atoi(lineData.groupIndex) == self.m_curGourpIdx then
        return true
    end
    return false
end

return GiantDragonTaskView
