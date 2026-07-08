local Utils = Drequire('game.formationTrain.utils.Utils')
local StrongestLordView2025 = class("StrongestLordView2025", cc.Node)

function StrongestLordView2025:create(id, viewSize) 
    CCLoadSprite:call("loadDynamicResourceByName", "StrongestLord2025_face")
    CCLoadSprite:call("loadDynamicResourceByName", "StrongestLord2025_face2")
    local view = StrongestLordView2025.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordView2025_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function StrongestLordView2025:initView(id)
    self.m_id = id
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()

    self.ui.m_lbLeft:setString(getLang("52792784"))
    self.ui.m_lbRight:setString(getLang("52792785"))
    self.ui.m_lbPintLeft:setString(getLang("52792810"))

    self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})

    self.m_data = self.ctrl.m_activityData
    if self.m_data then
        LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", "bestlord_entry")
        self:reqActivityInforCallback()
    end
    return true
end

function StrongestLordView2025:onEnter()
    registerScriptObserver(self, self.reqActivityInforCallback, "StrongestLordController2025_reqActivityInfor_callback")
    registerScriptObserver(self, self.reqActivityInforCallback, "StrongestLordController2025_reqSetTaskChoose_callback")
    registerScriptObserver(self, self.reqActivityInforCallback2, "StrongestLordController2025_reqActivityInfor2_callback")
    registerScriptObserver(self, self.reqActivityInforCallback2, "StrongestLordController2025_reqGetReward_callback")

    self.ctrl:reqActivityInfor()
end

function StrongestLordView2025:onExit()
    unregisterScriptObserver(self, "StrongestLordController2025_reqActivityInfor_callback")
    unregisterScriptObserver(self, "StrongestLordController2025_reqActivityInfor2_callback")
    unregisterScriptObserver(self, "StrongestLordController2025_reqSetTaskChoose_callback")
    unregisterScriptObserver(self, "StrongestLordController2025_reqGetReward_callback")

    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end
-- state 0 进行期,1展示期,2 预告期
function StrongestLordView2025:reqActivityInforCallback()
    self.ui.m_nodeGame:setVisible(false)
    self.ui.m_contentEnd:setVisible(false)
    self.ui.m_contentPre:setVisible(false)

    self.m_data = self.ctrl.m_activityData
    if self.m_data.state ==  "0" then
        self.ui.m_nodeGame:setVisible(true)
        if self.m_data.chooseTasks and #self.m_data.chooseTasks > 0 then
            self.m_taskArray = {}
            for index, value in ipairs(self.m_data.chooseTasks) do
                table.insert(self.m_taskArray, value)
            end
        else
            self.m_taskArray = {
                {
                    ischooseTask = true
                }
            }
        end
        local array = self.ctrl.m_activityData.commonTasks
        for index, value in ipairs(array) do
            table.insert(self.m_taskArray, value)
        end

        self.m_gridView:reloadData()

        self:onLeftClick()
    elseif self.m_data.state == "1" then
        self.ui.m_contentEnd:setVisible(true)
        if tonumber(self.m_data.rank) <= 0 then
            self.ui.m_lbEndRank:setString(getLang("53119818")..getLang("150290"))
        else
            self.ui.m_lbEndRank:setString(getLang("53119818")..atoi(self.m_data.rank))
        end
        self.ui.m_lbEndScore:setString(getLang("53119825")..CC_CMDITOA(atoi(self.m_data.score)))
    elseif self.m_data.state == "2" then
        self.ui.m_contentPre:setVisible(true)
        self.ui.m_lbPreText:setString(getLang("10300007"))
    end
    self:updateView()
end

function StrongestLordView2025:reqActivityInforCallback2()
    self.m_data2 = self.ctrl.m_activityData2
    self.ui.m_lbPint:setPositionX(self.ui.m_lbPintLeft:getPositionX() + self.ui.m_lbPintLeft:getContentSize().width + 2)
    self.ui.m_lbPint:setString(self.m_data2.points)
    -- 积分奖励排序：可领取 > 未完成 > 已完成，同状态按id升序
    local rewards = self.m_data2.rewards
    if rewards then
        local statePriority = {["1"] = 1, ["0"] = 2, ["2"] = 3}
        table.sort(rewards, function(a, b)
            local pa = statePriority[a.state] or 4
            local pb = statePriority[b.state] or 4
            if pa ~= pb then
                return pa < pb
            end
            return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
        end)
    end
    self.ui:setTableViewDataSource("m_tableView", self.m_data2.rewards)
end

function StrongestLordView2025:updateView()
    if not self.updateStamp then
        return
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.m_data.endTime) or 2199990000000) / 1000
    if self.m_data.state == "2" then
        self.v_endTime = self.v_endTime + 3 --预告期加3秒延迟刷新界面
    end
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function StrongestLordView2025:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        if self.m_data.state == "2" then
            utils.attachCDForLabel(self.ui.m_lbPreTime, _time,nil,nil,nil,nil)
        else
            self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
            self.ui.m_labelStamp2:setString(getLang("671104")..format_time(_time))
        end
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        if self.m_data.state == "2" then
            self.ui.m_lbPreTime:setString("00:00:00")
            self.ctrl:reqActivityInfor() -- 预告期结束刷新界面
        end
    end
end

function StrongestLordView2025:onClickTip( )
    if self.m_curShowIndex == 1 then
        LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", "bestlord_rewards_info")
    else
        LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", "bestlord_tasks_info")
    end
    local params = {}
    params.title = getLang("102271")
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "desc")
    params.info = getLang(desc) 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function StrongestLordView2025:onLeftClick()
    self:switchGroup(1)
end

function StrongestLordView2025:onRightClick()
    self:switchGroup(2)
end

function StrongestLordView2025:switchGroup(showIndex)
    if self.m_curShowIndex ~= nil and self.m_curShowIndex == showIndex then 
        return
    end
      
    self.m_curShowIndex = showIndex
   
    self.ui.m_shopBtn:setEnabled(self.m_curShowIndex == 2)
    self.ui.m_furnaceBtn:setEnabled(self.m_curShowIndex == 1)
    self.ui.m_nodeTime:setVisible(self.m_curShowIndex == 1)
    self.ui.m_nodeScore:setVisible(self.m_curShowIndex == 2)
    self.ui.m_nodeGrid:setVisible(self.m_curShowIndex == 1)
    self.ui.m_timeTip:setVisible(self.m_curShowIndex == 1)
    if self.m_curShowIndex == 1 then
        self.ui.m_nodeGrid:setPositionX(0)
    else
        self.ui.m_nodeGrid:setPositionX(100000)
    end

    self.ui.m_tableView:setVisible(self.m_curShowIndex == 2)
    self.ui.m_nodeRanking:setVisible(self.m_curShowIndex == 2)

    if showIndex == 1 then
        self.ui.m_lbRight:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbLeft:setColor(cc.c3b(251, 235, 187))
        local frame = CCLoadSprite:call("getSF", "StrongestLordzuiqianglingzhu_banner_renwu.png")
		if frame then
			self.ui.m_spBanner:setSpriteFrame(frame)
		end
        self.ctrl:reqActivityInfor()
    else
        self.ui.m_lbLeft:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbRight:setColor(cc.c3b(251, 235, 187))
        local frame = CCLoadSprite:call("getSF", "StrongestLordzuiqianglingzhu_banner_jifen.png")
		if frame then
			self.ui.m_spBanner:setSpriteFrame(frame)
		end
        self.ctrl:reqActivityInfor2()
    end
end

function StrongestLordView2025:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx > #self.m_taskArray then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire("game.anniversary11.StrongestLord.StrongestLordMandateCell"):create()
	end
    cell:refreshCell(self.m_taskArray[dataIdx])
	return cell
end

function StrongestLordView2025:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_taskArray / 3)
end

function StrongestLordView2025:numberOfGridsInCell(tab)
	return 3
end

function StrongestLordView2025:gridSizeForTable(tab, idx)
	return 214, 264
end

function StrongestLordView2025:onClickBoxReward()
    LogController:postEventLog("BI_BESTLORD_EVENT_RANK", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
    LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", "bestlord_rewards_leaderboard")
    local view = Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementRankView"):create({rankRewards=nil, ctrl=self.ctrl})
    PopupViewController:addPopupInView(view)
end

return StrongestLordView2025