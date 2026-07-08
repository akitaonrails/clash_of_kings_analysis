-- @Author: yanwei
-- @Date: 2021-12-20 16:29:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-12-20 16:29:11
-- 主页taskcell
local BPMainTaskCell = class('BPMainTaskCell', CCTableViewCell)

function BPMainTaskCell:create()
    local cell = BPMainTaskCell.new()
    Drequire("game.activity.BP2021.view.BPMainTaskCell_ui"):create(cell, 1)
    cell:initCell()
    return cell
end

function BPMainTaskCell:initCell()
    self.control = BPActivityController:getInstance()
    self.bpModel = self.control:getBPModel()
    self.cmdManager = self.control:getCmdManager()
end

function BPMainTaskCell:refreshCell(info, idx, unlockInfo)
    -- refresh
    self.m_info = info
    self.m_unlockInfo = unlockInfo
    local taskConfig = info.taskConfig
    self.m_rewards = {taskConfig.free_reward, taskConfig.pay_reward, taskConfig.super_pay_reward}
    self:getReward()

    self.ui.m_titleLabel1:setString(getLang(info.taskConfig.dialogId))
    local cur = tonumber(info.cur)
    local total = tonumber(info.taskConfig.target_num)
    self.ui.m_titleLabel3:setString(table.concat({cur, '/', total}, ''))
    --适配
    self.ui.m_titleLabel2:setPositionX(self.ui.m_titleLabel3:getPositionX()-self.ui.m_titleLabel3:getContentSize().width)

    local status = self.bpModel:getTaskStates(info, unlockInfo)
    for i,v in ipairs(status) do
        -- 1不可领取 2可领取 3已领取
        self.ui['m_btnGet'..i]:setEnabled(v == 2)
        local dialog = '681373' --领取
        if v == 3 then
            dialog = '681374' -- 已领取
        end
        self.ui['m_lblGet'..i]:setString(getLang(dialog))
    end
    --bg
    local statu = status[1]
    self.ui.m_nodeLocked:setVisible(statu == 1)
    self.ui.m_nodeCanReward:setVisible(statu == 2)
    self.ui.m_nodeRewarded:setVisible(statu == 3)
end

function BPMainTaskCell:checkRewardIds()
    local rewardArr = {}
    if self.m_rewards and #self.m_rewards > 0 then
        for k, v in ipairs(self.m_rewards) do
            local reward = v
            local rwd = GlobalData:call("getCachedRewardData", reward)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr,reward)
            end
        end
    end
    if #rewardArr > 0 then
        registerScriptObserver(self, self.showRewards, MSG_GET_REWARD_DETAIL_BACK)
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end
end

function BPMainTaskCell:getReward()
    -- self:checkRewardIds()
    -- self:showRewards()

    -- -- 获取奖励
    XEvtTimer:getMultiReward(self.m_rewards, function()
        self:showRewards()
    end)
end

function BPMainTaskCell:showRewards()
    -- 展示奖励
    for i,v in ipairs(self.m_rewards) do
        XEvtTimer:getRewardById(self.m_rewards[i], function(rwdData)
            local infos = {}
            for _, item in ipairs(rwdData) do
                table.insert(infos, {rwdData = item, unlockInfo = self.m_unlockInfo, rdType = i})
            end
            self.ui:setTableViewDataSource('m_listTableView'..i, infos)
        end)
    end
end

function BPMainTaskCell:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end

function BPMainTaskCell:tableCellTouched(tab, cell)
    -- 触摸cell
    if cell then
        cell:touchCell()
    end
end

function BPMainTaskCell:onClickBtnGet1()
    self.cmdManager:reqTaskReceive(self.m_info.taskId, 0)
end

function BPMainTaskCell:onClickBtnGet2()
    self.cmdManager:reqTaskReceive(self.m_info.taskId, 1)
end

function BPMainTaskCell:onClickBtnGet3()
    self.cmdManager:reqTaskReceive(self.m_info.taskId, 2)
end

return BPMainTaskCell