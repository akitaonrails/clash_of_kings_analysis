-- 周年庆本期任务新兵种
local CurrentTaskNAView = class("CurrentTaskNAView", cc.Node)

function CurrentTaskNAView:create(id, viewSize) 
    local view = CurrentTaskNAView.new()
    Drequire("game.anniversary11.CurrentTaskNA.CurrentTaskNAView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function CurrentTaskNAView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NACurTask_face")
    self.ctrl = require("game.anniversary11.CurrentTaskNA.CurrentTaskNAController").getInstance()
    self.m_id = id
    local actObj = ActivityController:call("getActObj", tostring(id))
	if not actObj then
		return false
	end
    self.actObj = actObj
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    self.curSel = -1
    self.m_rewardData = {}
    self.m_floatAct = {}
    self.m_isInit = true
    self.maxPoint = -1
    self.curPoint = 0
    self.ctrl:reqData()

    return true
end

function CurrentTaskNAView:refreshView(isForce)
    -- state --1预告期 2灰度 3进行中 4结算
    self.m_info = self.ctrl:getInfo()
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_endTime)/1000)
    local state = self.ctrl.m_state
    self.ui.m_content:setVisible(state == ANNI11_ACT_STATE.RUNNING)
    local showPre = state <= ANNI11_ACT_STATE.PREVIEW_REWARD
    self.ui.m_preContentNode:setVisible(showPre)
    if not showPre then
        self.ui.m_preContentNode:removeAllChildren()
    end
    self.ui.m_bg:setVisible(state ~= ANNI11_ACT_STATE.RUNNING)
    self.ui.m_timeNode:setVisible(state > ANNI11_ACT_STATE.PREVIEW_REWARD)
    self:updateActityTime()

    if state == ANNI11_ACT_STATE.RUNNING then
        self.stageList = self.ctrl:getStageList()
        if not self.tabNode and not table.isNilOrEmpty(self.stageList) then
            local params = {
                ccbi = "CurrentTaskNATabBtn.ccbi",
                tabList = self.stageList,
                m_tabNode = self.ui.m_tabNode,
                changeTabSelect = function(idx)
                    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
                    self:changeTabSelect(idx)
                end
            }
            self.tabNode = Drequire("game.anniversary11.Anniversary11TabNode"):create(params)
            self.ui.m_tabNode:addChild(self.tabNode)
            for index, value in ipairs(self.stageList) do
                if value.redNum > 0 then
                    self.curSel = index -- 跳转到有红点的页签
                    break
                else
                    self.curSel = -1
                end
            end
            if self.curSel == -1 then
                for index, value in ipairs(self.stageList) do
                    if value.isDone == false then
                        self.curSel = index -- 跳转到未完成任务的页签
                        break
                    end
                end
            end
        end
        self:updateRewardBox()
        local idx = self.curSel == -1 and 1 or self.curSel
        self:changeTabSelect(idx, isForce)
    elseif (state == ANNI11_ACT_STATE.PREVIEW or state == ANNI11_ACT_STATE.PREVIEW_REWARD) then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function confirmFunc ()
            self.ctrl:reqSupplyReward()
        end
        local function reqDataFunc ()
            self.ctrl:reqData()
        end
        local rewardRuleStr = getLang("53119873",self.m_info.subMaxTimes,self.m_info.subTimeInterval)
        local preParams = {actId=self.m_id,ctrl=self.ctrl,rewardTitle=getLang("53119874"),rewardContent=getLang("53119875"),rewardRule=rewardRuleStr,confirmFunc=confirmFunc,msgKey="MSG_CURRENTTASKNA_SUPPLYREWARD",timeoffReqFunc=reqDataFunc}
        if not preNode then
            preNode = Drequire("game.anniversary11.Anniversary11PreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    end
end

function CurrentTaskNAView:updateRewardBox()
    local maxPoint = 0
    local rewards = self.ctrl:getRewardsData()
    self.m_rewardData = rewards
    local startPosX = self.ui.m_sprProcess:getPositionX()
    local width = self.ui.m_sprProcess:getContentSize().width
    for i, v in ipairs(rewards) do
        if self.ui["m_getRewardBtn"..i] then
            local boxIcon = string.format("anni11NA_currenttask_box%s.png", v.state)
            self.ui["m_rewardBox"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", boxIcon))
            -- self.ui["m_yesSpr"..i]:setVisible(v.state == "2")
            self.ui["m_rewardScore"..i]:setString(v.point)

            if self.m_floatAct[i] and v.state ~= "1" then
                self.ui["m_rewardBox"..i]:stopAction(self.m_floatAct[i])
            end
            if v.state == "1" and not self.m_floatAct[i] then
                self.m_floatAct[i] = self.ui["m_rewardBox"..i]:runAction(self:playShake(0.1, 5))
            end
        end
        local point = atoi(v.point)
        if point > maxPoint then
            maxPoint = point
        end
    end
    for i, v in ipairs(rewards) do
        local posX = startPosX + width * (atoi(v.point)/maxPoint)
        if self.ui["m_getRewardBtn"..i] then
            self.ui["m_getRewardBtn"..i]:setPositionX(posX)
            self.ui["m_rigthLine"..i]:setPositionX(posX)
            self.ui["m_rewardScore"..i]:setPositionX(posX)
        end
    end
    self.maxPoint = maxPoint
    local oldPoint = self.curPoint
    self.curPoint = self.ctrl.m_points
    self:showProgressAni(oldPoint, self.ctrl.m_points, 1, false)
end

function CurrentTaskNAView:changeTabSelect(idx, isForce)
    if self.curSel == idx and not isForce then
        return
    end
    self.curSel = idx
    local topTableView = self.tabNode and self.tabNode.topTableView or {}
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
        topTableView[i]:updateRedPt(self.stageList[i].redNum)
    end

    local cellListData = self.ctrl:getShowDataByStage(self.curSel)
    local offest = self.ui.m_contentTable:getContentOffset()
	self.ui:setTableViewDataSource("m_contentTable", cellListData)
    if not self.m_isInit then
        self.ui.m_contentTable:setContentOffset(cc.p(offest.x,offest.y))
    end
    self.m_isInit = true
end

function CurrentTaskNAView:refreshViewForce()
    self:refreshView(true)
end

function CurrentTaskNAView:updateActityTime()
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function CurrentTaskNAView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = self.ctrl:getGameTimeStr(self.ctrl.m_state, self.v_endTime)
        self.ui.m_labelStamp:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function CurrentTaskNAView:onGetReward(pSender, event)
    local tag = pSender:getTag()
    local data = self.m_rewardData[tag]
    if not data then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    
    if self.ctrl.m_points >= atoi(data.point) and data.state == "1" then
        self.ctrl:reqGetBoxReward(tonumber(data.stage))
    else
        local params = {index=tag,rewardId=data.reward}
        local view = Drequire("game.anniversary11.Anniversary11BoxInfoView"):create(params)
	    PopupViewController:addPopupView(view)
    end
end

function CurrentTaskNAView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

    local params = {}
    params.title = getLang("102271")
    params.info = self.ctrl:getActDesc()
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function CurrentTaskNAView:onEnter()
    registerScriptObserver(self, self.refreshViewForce, 'MSG_CURRENTTASKNA_DATA')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_CURRENTTASKNA_REWARD')
    registerScriptObserver(self, self.refreshViewForce, 'MSG_CURRENTTASKNA_BOXREWARD')

    self:refreshView(true)
    self:updateActityTime()
    self.ctrl:saveRedPoint()
end

function CurrentTaskNAView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "MSG_CURRENTTASKNA_DATA")
    unregisterScriptObserver(self,  "MSG_CURRENTTASKNA_REWARD")
    unregisterScriptObserver(self,  "MSG_CURRENTTASKNA_BOXREWARD")
end

function CurrentTaskNAView:playShake(sdt, dtShake)
    local dely = cc.DelayTime:create(dtShake)
    local ro1 = cc.RotateTo:create(sdt, -10)
    local ro2 = cc.RotateTo:create(sdt, 10)
    local ro3 = cc.RotateTo:create(sdt, 0)

    local seq = cc.Sequence:create(ro1, ro2, ro3, dely)
    local ani = CCRepeatForever:create(seq)
    return ani
end

--显示等级动画
function CurrentTaskNAView:showLevelAni(curExp, tagNum)
    self.ui.m_sprLevel:stopAllActions()
    self.ui.m_sprLevel:setScale(1)
    if curExp == tagNum then return end
    local scaleTo = cc.ScaleTo:create(0.2,1.3)
    local scaleToBack = cc.ScaleTo:create(0.2,1)
    local sequence = cc.Sequence:create(scaleTo,cc.DelayTime:create(1),scaleToBack)
	self.ui.m_sprLevel:runAction(sequence)
end

--进度条动画
function CurrentTaskNAView:showProgressAni(curExp, tagNum, showTime, resetZero)
    self:showLevelAni(curExp, tagNum)

	local curProgress = curExp/self.maxPoint
	local tagProgress = tagNum/self.maxPoint
    curProgress = math.numInRange(curProgress,0,1)
    tagProgress = math.numInRange(tagProgress,0,1)
	self.ui.m_sprProcess:setScaleX(curProgress)

	local action = cc.Sequence:create(cc.ScaleTo:create(showTime, tagProgress, 1), cc.CallFunc:create(function ()
		if resetZero then
			self.ui.m_sprProcess:setScaleX(0)
		end
    end))
	self.ui.m_sprProcess:stopAllActions()
	self.ui.m_sprProcess:runAction(action)

	self:setProgressTextAni(curExp, tagNum, showTime, resetZero)
end

--设置进度文本动画
function CurrentTaskNAView:setProgressTextAni(curExp, tagNum, showTime, resetZero)
	self.ui.m_lblProgress:stopAllActions()
    self.ui.m_lblProgress:setScale(1)
	local tempNum = curExp
	local callFunc1 = cc.CallFunc:create(function ()
		tempNum = tempNum + 1
		self.ui.m_lblProgress:setString(tempNum.."/"..self.maxPoint)
   	end)

	local callFunc2 = cc.CallFunc:create(function ()
		self.ui.m_lblProgress:stopAllActions()
		self.ui.m_lblProgress:setString(tagNum.."/"..self.maxPoint)
		self.ui.m_lblProgress:setScale(1)
		if resetZero then
			self.ui.m_lblProgress:setString("0/"..self.maxPoint)
		end
		if tagNum >= self.maxPoint then
            self.ui.m_lblProgress:setString("MAX")
		end
   	end)
	local times = tagNum - curExp
	local oneTime = showTime/times
	local sc1 = cc.ScaleTo:create(oneTime/2, 1.1)
	local sc2 = cc.ScaleTo:create(oneTime/2, 1)
	local fadeAction = cc.Sequence:create(sc1, sc2, callFunc1)
	local repeatAction = cc.Repeat:create(fadeAction, times)
	self.ui.m_lblProgress:runAction(cc.Sequence:create(repeatAction, callFunc2))
end

return CurrentTaskNAView