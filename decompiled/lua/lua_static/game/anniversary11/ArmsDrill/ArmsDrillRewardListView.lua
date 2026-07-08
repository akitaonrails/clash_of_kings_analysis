local ArmsDrillRewardListView = class("ArmsDrillRewardListView", PopupBaseView)

function ArmsDrillRewardListView:create(tab) 
    local view = ArmsDrillRewardListView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRewardListView_ui"):create(view, 0)
    if view:initView(tab) == false then
        return nil
    end
    return view
end

function ArmsDrillRewardListView:initView(tab)
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    self.ui.m_titleLabel:setString(getLang("52512566"))
    self.ui.m_labelStamp1:setString(getLang("106051"))
    self.ui.m_labelStamp2:setString(getLang("53119851"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("53119849"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("53119850"))
    self.ui.m_node1:setVisible(false)
    self.ui.m_node2:setVisible(false)
    if tab == 2 then
        self:updateTabView(2)
    else
        self:updateTabView(1)
    end
    
    registerTouchHandler(self)
    return true
end

function ArmsDrillRewardListView:onEnter()
    registerScriptObserver(self, self.refreshRateReward, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function ArmsDrillRewardListView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function ArmsDrillRewardListView:setWipeOutData()
    if self.m_wipeOutData then
        return self.m_wipeOutData
    end
    local lowLevel = string.split(self.ctrl.m_activityData.lowerDeathProb,";")
    local lowTotal = 0
    for index, value in ipairs(lowLevel) do
        lowTotal = lowTotal + tonumber(value)
    end
    local highLevel = string.split(self.ctrl.m_activityData.higherDeathProb,";")
    local highTotal = 0
    for index, value in ipairs(highLevel) do
        highTotal = highTotal + tonumber(value)
    end
    local array = {
        {
            legion = {
                title = "53119814"
            },
        },
        {
            titleData = {
                title = "53119864",
                icon = "anni11NA_ArmsDrill_box1.png",
                probability = lowLevel[1],
                total = lowTotal
            }
        },
        {
            titleData = {
                title = "53119865",
                icon = "anni11NA_ArmsDrill_box2.png",
                probability = lowLevel[2],
                total = lowTotal
            }
        },
        {
            legion = {
                title = "53119815"
            },
        },
        {
            titleData = {
                title = "53119866",
                icon = "anni11NA_ArmsDrill_box3.png",
                probability = highLevel[3],
                total = highTotal
            }
        },
        {
            titleData = {
                title = "53119867",
                icon = "anni11NA_ArmsDrill_box4.png",
                probability = highLevel[4],
                total = highTotal
            }
        }
    }
    self.m_wipeOutData = array
    return self.m_wipeOutData
end

function ArmsDrillRewardListView:setTab1()
    self.ui.m_node2:setVisible(false)
    self.ui.m_node1:setVisible(true)
    self.rewardId = self.ctrl.m_activityData.rewardId
    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rewardData = arrayToLuaTable(reward)
		        if not table.isNilOrEmpty(rewardData) then
                    self:setTab1Data(rewardData)
                    self.m_tabData1 = rewardData
                    self.ui:setTableViewDataSource("m_tableView1", rewardData)
                end
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self:setTab1Data(rewardData)
            self.m_tabData1 = rewardData
            self.ui:setTableViewDataSource("m_tableView1", rewardData)
        end
    end
end

function ArmsDrillRewardListView:setTab1Data(array)
    for index, value in ipairs(array) do
        value.setRate = true
    end
end

function ArmsDrillRewardListView:setTab2()
    self.ui.m_node1:setVisible(false)
    self.ui.m_node2:setVisible(true)
    self:setTab2Data()
end

function ArmsDrillRewardListView:setTab2Data()
    local wipeOutData = self:setWipeOutData()
    local rewardArr = {}
    local rewardData = {}
    for k, v in ipairs(self.ctrl.m_activityData.boxInfo) do
        local reward = v.rewardId
        local rwd = GlobalData:call("getCachedRewardData", reward)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then
            table.insert(rewardArr, reward)
        else
            table.insert(rewardData, rwdData)
        end
    end
    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
        self.m_tabData2 = wipeOutData
        self.ui:setTableViewDataSource("m_tableView2", wipeOutData)
    else
        local array = {}
        local count = 1
        local rewardIndex = 1
        for i=1,2 do
            table.insert(array, wipeOutData[count])
            count = count + 1
            table.insert(array, wipeOutData[count])
            for index, value in ipairs(rewardData[rewardIndex]) do
                table.insert(array, value)
            end
            rewardIndex = rewardIndex + 1
            count = count + 1
            table.insert(array, wipeOutData[count])
            for index, value in ipairs(rewardData[rewardIndex]) do
                table.insert(array, value)
            end
            rewardIndex = rewardIndex + 1
            count = count + 1
        end
        self.m_tabData2 = array
        self.ui:setTableViewDataSource("m_tableView2", array)
    end
end

function ArmsDrillRewardListView:refreshRateReward()
    if self.m_tab == 1 then
        return
    end
    self:setTab2Data()
end

function ArmsDrillRewardListView:cellSizeForTable(tab, idx)
    if self.m_tab == 1 then
        return 640,86
    end

    if self.m_tabData2 and self.m_tabData2[idx+1].titleData then
        return 640,70
    elseif self.m_tabData2 and self.m_tabData2[idx+1].legion then
        return 640,50
    else
        return 640,86
    end
end

function ArmsDrillRewardListView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function ArmsDrillRewardListView:onTouchMoved(x, y)
end

function ArmsDrillRewardListView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:onClickClose()
    end
end

function ArmsDrillRewardListView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:call("closeSelf")
end

function ArmsDrillRewardListView:onBtnTab1Click()
    if self.m_tab == 1 then 
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:updateTabView(1)
end

function ArmsDrillRewardListView:onBtnTab2Click()
    if self.m_tab == 2 then 
        return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:updateTabView(2)
end

function ArmsDrillRewardListView:updateTabView(tab)
	self.m_tab = tab;
	self.ui.m_btnTab1:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnTab2:setEnabled(self.m_tab ~= 2)

    if self.m_tab == 1 then
        self:setTab1()
    elseif self.m_tab == 2 then
        self:setTab2()
    end
end

return ArmsDrillRewardListView