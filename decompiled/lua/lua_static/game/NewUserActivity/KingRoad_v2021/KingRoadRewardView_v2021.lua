--[[
    KingRoadRewardView_v2021
    预览里程碑奖励
]]
local KingRoadRewardView_v2021 = class("KingRoadRewardView_v2021", PopupBaseView)

function KingRoadRewardView_v2021:create(mileStone)
    local view = KingRoadRewardView_v2021.new()
    Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardView_v2021_ui"):create(view)
    if view:initView(mileStone) then
        return view
    end

    return nil
end

function KingRoadRewardView_v2021:initView(mileStone)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

    self.m_taskDescArr = {self.ui.m_taskDesc1,  self.ui.m_taskDesc2}
    self.m_taskNumArr = {self.ui.m_taskNum1,  self.ui.m_taskNum2}

    self.m_mileStone = mileStone
    --[[
        <kingroad_milestone> (里程碑按显示顺序配置)
            id
            type  类型，0=王者之路，1=进阶之路
            title 里程碑名字
            position 显示位置，参照赛事中心表<glory_review>
            relation 节点连线相关，参照赛事中心表<glory_review>
    ]]
    local config = self.m_mileStone and self.m_mileStone.config 
    if config then
        self.ui.m_titleLabel:setString(getLang(config.title))
    end

    self.ui.m_randLabel:setString(getLang("52132223")) -- 52132223=您将获得以下物品
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("101189")) -- 101189=我知道了

    -- 刷新任务信息
    self:initTaskInfo()

    -- 刷新奖励数据
    self:initRewardInfo()
    return true
end

function KingRoadRewardView_v2021:initTaskInfo()
    -- 刷新任务信息
        --[[
        taskList (Array)  任务列表
            id (String)      任务的配置id
            type             任务类型
            process (long)       已完成的数量
            targetNum (long) 完成任务所需目标值
            config   任务前端配置
                id
                task_type   任务类型
                task_dialog 任务描述
                task_target 任务目标

                如果需要跳转，配置一下两项：
                task_go_type
                task_go
    ]]
    local taskList = self.m_mileStone.taskList or {}
    for index, taskDesc in ipairs(self.m_taskDescArr) do
        local taskData = taskList[index]
        if taskData then
            local params = string.split(taskData.config.task_target, "|")
            taskDesc:setString(getLang(taskData.config.task_dialog, unpack(params)))
            self.m_taskNumArr[index]:setString(string.format("%d/%d", taskData.process, taskData.targetNum))

            if taskData.process >= taskData.targetNum then
                -- 已完成
                taskDesc:setColor(cc.c3b(20, 255, 20))
                self.m_taskNumArr[index]:setColor(cc.c3b(20, 255, 20))
            else
                -- 未完成
                taskDesc:setColor(cc.c3b(255, 255, 255))
                self.m_taskNumArr[index]:setColor(cc.c3b(255, 255, 255))
            end
        else
            taskDesc:setString("")
            self.m_taskNumArr[index]:setString("")
        end
    end
end

function KingRoadRewardView_v2021:initRewardInfo()
    self.m_rewards = {}

    -- 添加列表
    local delegate = {}
    delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end

    local list_size  = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(kCCTableViewFillTopDown)
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(0, 0))
    self.m_tableView:setAnchorPoint(cc.p(0, 0))
    self.m_tableView:reloadData()

    self:refreshRewardList()
end

function KingRoadRewardView_v2021:onEnter()
    registerScriptObserver(self, self.refreshRewardList, MSG_GET_REWARD_DETAIL_BACK)
end

function KingRoadRewardView_v2021:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function KingRoadRewardView_v2021:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_rewards then
        return nil
    end

    local reward = self.m_rewards[idx]

    local grid = tab:dequeueGrid()
    if grid ~= nil then
        grid:setData(reward, idx)
     else
         grid = Drequire("game.NewUserActivity.KingRoad_v2021.KingRoadRewardCell_v2021"):create(reward, idx)
     end

    return grid
end

function KingRoadRewardView_v2021:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_rewards/5)
end

function KingRoadRewardView_v2021:numberOfGridsInCell( tab )
    return 5
end

function KingRoadRewardView_v2021:cellSizeForTable(tab, idx)
    return 110, 110
end

function KingRoadRewardView_v2021:refreshRewardList()
    local rwd = GlobalData:call("getCachedRewardData", self.m_mileStone.rewardId)
    self.m_rewards = arrayToLuaTable(rwd)

    if #self.m_rewards == 0 then
        GlobalData:call("checkAndRequestRewardData", self.m_mileStone.rewardId)
        return
    end

    -- 刷新奖励列表
    self.m_tableView:reloadData()
end

function KingRoadRewardView_v2021:onOKButtonClick()
    PopupViewController:call("removePopupView", self)
end

function KingRoadRewardView_v2021:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return KingRoadRewardView_v2021