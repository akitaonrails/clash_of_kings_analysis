local HolyLandMileStone= class("HolyLandMileStone", PopupBaseView)
local HolyLandMileStoneCell= class("HolyLandMileStoneCell", cc.Layer)

function HolyLandMileStoneCell:ctor()
    Drequire("game.holyland.ui.HolyLandMileStoneCell_ui"):create(self, 1)
    self.ui.m_pProgress = tolua.cast(self.ui.m_pProgress, "cc.ProgressTimer")
    self.ui.m_pProgress:setPercentage(50)
    self:createTableView()
end

function HolyLandMileStoneCell:onEnter()
    registerScriptObserver(self, self.refreshReward, MSG_GET_REWARD_DETAIL_BACK)
    gNotifierCenter:listen("sanctuary_milestone.san_milestone_reward", self.onGetRewardSuccess, self)
end

function HolyLandMileStoneCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    gNotifierCenter:ignore("sanctuary_milestone.san_milestone_reward", self.onGetRewardSuccess, self)
end

function HolyLandMileStoneCell:onGetRewardSuccess(data)
    if data.uuid == self.uuid then
        self.ui.m_pYesSP:setVisible(true)
        self.ui.m_pGetRewardBtn:setEnabled(false)
        self.ui.m_pBtnTitle:setString("")
    end
end

function HolyLandMileStoneCell:createTableView()
    local tableView = cc.TableView:create(self.ui.m_pRewardList:getContentSize())
    self.ui.m_pRewardList:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:numberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()

    self.tableView = tableView
end

function HolyLandMileStoneCell:cellSizeForTable(tab, idx)
    return 70, 60
end

function HolyLandMileStoneCell:cellAtIndex(tab, idx)
    idx = idx + 1
    local info = self.rewardData[idx]
    local cell = cc.Layer:create()
    Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
    LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
    cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
    cell:setScale(0.55)
    return cell
end

function HolyLandMileStoneCell:numberOfCellsInTableView(tab, idx)
    if self.rewardData then
        return #self.rewardData
    end
    return 0
end

function HolyLandMileStoneCell:refreshCell(index, data)
    self.index = index
    self.uuid = data.uuid

    local mileStoneCfg = HolyLandController:getInstance():getConfigModel():getMilestoneCfgById(data.taskId)
    self.ui.m_pTitle:setString(getLang(mileStoneCfg.name))
    self.ui.m_pDesc:setString(getLang(mileStoneCfg.des, mileStoneCfg.target_num))
    self.ui.m_pProgressLabel:setString(string.format("%d/%s", data.progress, mileStoneCfg.target_num))
    self.ui.m_pProgress:setPercentage(data.progress/tonumber(mileStoneCfg.target_num) * 100)

    self.mileStoneCfg = mileStoneCfg

    local reward = GlobalData:call("getCachedRewardData", mileStoneCfg.reward)
    if not reward then
        GlobalData:call("requestRewardData", mileStoneCfg.reward)
    else
        self:realRefreshReward()
    end

    -- data.state 
    -- 0: 未完成
    -- 1: 已完成
    -- 2: 已领奖
    self.ui.m_pYesSP:setVisible(data.state == 2)
    self.ui.m_pGetRewardBtn:setEnabled(data.state == 1)

    local btnTxt = {getLang("140554"), getLang("140555"), ""}
    self.ui.m_pBtnTitle:setString(btnTxt[data.state + 1])
end

function HolyLandMileStoneCell:refreshReward(ref)
    if ref:getCString() == self.mileStoneCfg.reward then
        self:realRefreshReward()
    end
end

function HolyLandMileStoneCell:realRefreshReward()
    local reward = GlobalData:call("getCachedRewardData", self.mileStoneCfg.reward)
    self.rewardData = arrayToLuaTable(reward)
    self.tableView:reloadData()
end

function HolyLandMileStoneCell:onGetRewardClicked()
    HolyLandController.getInstance():getCmdManager():reqGetMileStoneReward(self.uuid)
end

----------------------------------------------------------------------------

function HolyLandMileStone:ctor()
    Drequire("game.holyland.ui.HolyLandMileStone_ui"):create(self, 1)
end

function HolyLandMileStone:onEnter()
    self.mileStoneData = {}
    self:createTableView()
    self:createTouchLayer()

    self.ui.m_pTitle:setString(getLang("53108167")) -- 霜临纪元

    self:registerEvents()

    HolyLandController.getInstance():getCmdManager():reqMileStoneData()
end

function HolyLandMileStone:onExit()
    self:unregisterEvents()
end

function HolyLandMileStone:registerEvents()
    gNotifierCenter:listen("sanctuary_milestone.get_san_milestone_task", self.onGetMileStoneData, self)
    gNotifierCenter:listen("sanctuary_milestone.san_milestone_reward", self.onGetRewardSuccess, self)
end

function HolyLandMileStone:unregisterEvents()
    gNotifierCenter:ignore("sanctuary_milestone.get_san_milestone_task", self.onGetMileStoneData, self)
    gNotifierCenter:ignore("sanctuary_milestone.san_milestone_reward", self.onGetRewardSuccess, self)
end

function HolyLandMileStone:onGetMileStoneData(data)
    if data.array then
        self.mileStoneData = data.array
        self:sortMileStoneData()
        self.m_tableView:reloadData()
    end
end

function HolyLandMileStone:sortMileStoneData()
    local canGetRewards = {}        -- 已达成,未领取
    local notAchievedRewards = {}   -- 未达成
    local alreadyGetRewards = {}    -- 已领取
    for k,v in pairs(self.mileStoneData) do
        if v.state == 0 then
            table.insert(notAchievedRewards, v)
        elseif v.state == 1 then
            table.insert(canGetRewards, v)
        elseif v.state == 2 then
            table.insert(alreadyGetRewards, v)
        end
    end

    gNotifierCenter:trigger("push.sanctuary.milestone.red", #canGetRewards > 0)

    local model = HolyLandController:getInstance():getConfigModel()
    local sortFunc = function(a, b)
        local aCfg = model:getMilestoneCfgById(a.taskId)
        local bCfg = model:getMilestoneCfgById(b.taskId)
        return tonumber(aCfg.index) < tonumber(bCfg.index)
    end

    table.sort(canGetRewards, sortFunc)
    table.sort(notAchievedRewards, sortFunc)
    table.sort(alreadyGetRewards, sortFunc)

    for k,v in pairs(notAchievedRewards) do
        table.insert(canGetRewards, v)
    end

    for k,v in pairs(alreadyGetRewards) do
        table.insert(canGetRewards, v)
    end
    self.mileStoneData = canGetRewards
end

function HolyLandMileStone:onGetRewardSuccess(data)
    for k,v in pairs(self.mileStoneData) do
        if v.uuid == data.uuid then
            v.state = 2
            local mileStoneCfg = HolyLandController:getInstance():getConfigModel():getMilestoneCfgById(v.taskId)
            local reward = GlobalData:call("getCachedRewardData", mileStoneCfg.reward)
            PortActController:call("flyReward", reward, showBg)
            reward = arrayToLuaTable(reward)
            for k,v in pairs(reward) do
                local info = ToolController:call("getToolInfoByIdForLua",tonumber(v.value.id))
	            local count = info ~= nil and info:call("getCNT") or 0
                info:call("setCNT", count + tonumber(v.value.num))
            end
            self:sortMileStoneData()
            self.m_tableView:reloadData()
            return
        end
    end
end

function HolyLandMileStone:createTouchLayer()
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            if not isTouchInside(self.ui.m_pTableViewNode, x, y) then
                self:closeSelf()
                return true
            end
        end
        return false
    end
    self.ui.m_pTableViewNode:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTableViewNode:setTouchEnabled(true)
    self.ui.m_pTableViewNode:setSwallowsTouches(true)
end

function HolyLandMileStone:createTableView()
    self.m_tableView = cc.TableView:create(self.ui.m_pTableViewNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_pTableViewNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandMileStone:cellSizeForTable(tab, idx)
    return 550, 250
end

function HolyLandMileStone:tableCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandMileStoneCell.new()
    end
    cell:refreshCell(idx, self.mileStoneData[idx])
    return cell
end

function HolyLandMileStone:numberOfCellsInTableView(tab)
    return #self.mileStoneData
end

return HolyLandMileStone