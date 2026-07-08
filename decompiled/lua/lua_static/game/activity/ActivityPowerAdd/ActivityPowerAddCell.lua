----------------------------
-- ActivityPowerAddCell
-- 战力提升活动单条任务 CELL
----------------------------

local ActivityPowerAddCell = class(
    "ActivityPowerAddCell",
    function()
        return cc.TableViewCell:create()
    end
)

ActivityPowerAddCell.__index = ActivityPowerAddCell

function ActivityPowerAddCell.create()
    local cell = ActivityPowerAddCell.new()
    Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddCell_ui"):create(cell, 1)
	cell:initView()
    return cell
end

function ActivityPowerAddCell:initView()
    self.mCtrl = require("game.activity.ActivityPowerAdd.ActivityPowerAddCtl")
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101313"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang("138113"))
end

function ActivityPowerAddCell:refreshCell(data, idx)
    self.data = data or {}

    local cfgPower = tonumber(self.data.power) or 0
    local worth = self.data.worth or "0"
    local state = tonumber(self.data.state) or ActivityPowerAddTaskState.TASK_STATE_NOT

    if self.ui and self.ui.m_lblTargetPower then
        self.ui.m_lblTargetPower:setString(_lang_1("53152914", CC_CMDITOA(cfgPower)))
    end

    if self.ui and self.ui.m_lblValue then
        self.ui.m_lblValue:setString((_lang_1("53152915", tostring(worth))))
    end

    self:updateStateView(state)

    local rwd = GlobalData:call("getCachedRewardData", self.data.rewardId) --"45055229"
    if rwd then
        local rwdData = arrayToLuaTable(rwd) or {}
        for k,v in ipairs(rwdData) do
            v.parentNode = self.data and self.data.parent or nil
        end
        self.ui:setTableViewDataSource("m_tableView", rwdData)
    else
        self.ui:setTableViewDataSource("m_tableView", {})
    end
end

function ActivityPowerAddCell:updateStateView(state)
    state = tonumber(state) or ActivityPowerAddTaskState.TASK_STATE_NOT

    local showGo = false
    local showGet = false
    local showCompleted = false

    if state == ActivityPowerAddTaskState.TASK_STATE_NOT then
        showGo = true
    elseif state == ActivityPowerAddTaskState.TASK_STATE_ENABLE then
        showGet = true
    elseif state == ActivityPowerAddTaskState.TASK_STATE_FINISH then
        showCompleted = true
    end

    if self.ui then
        if self.ui.m_btnGo then
            self.ui.m_btnGo:setVisible(showGo)
            self.ui.m_btnGo:setEnabled(showGo)
        end
        if self.ui.m_btnGetReward then
            self.ui.m_btnGetReward:setVisible(showGet)
            self.ui.m_btnGetReward:setEnabled(showGet)
        end
        if self.ui.m_sprCompleted then
            self.ui.m_sprCompleted:setVisible(showCompleted)
        end
    end
end

-- 前往按钮点击（暂不处理业务，只预留接口）
function ActivityPowerAddCell:onBtnGoClick()
    -- 根据需要补充跳转逻辑
	local state = tonumber(self.data.state) 
	if state == ActivityPowerAddTaskState.TASK_STATE_NOT then
		local view = Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddTaskDlg"):create(self.data.curPower)
		if view ~= nil then
			PopupViewController:addPopupView(view)
		end
	end
end

-- 领取奖励按钮点击（预留接口，具体发协议逻辑可在此补充）
function ActivityPowerAddCell:onBtnGetRewardClick()
    if self.data then
        self.mCtrl.getInstance():sendCmdGetRewardData(self.data.index)
        local totalPower = GlobalData:call("getPlayerInfo"):call("getTotalPower")
        local power1 = self:getTypePower(6)
        local power2 = self:getTypePower(5)
        local power3 = self:getTypePower(1)
        local power4 = self:getTypePower(4)
        local power5 = self:getTypePower(3)
        local power6 = self:getTypePower(2)
        LogController:postEventLog("BI_ACT_POWER_ADD_REWARD", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), power = totalPower, power_lv=power1, power_equip=power2, power_building=power3,power_train=power4,power_science=power5,power_trap=power6})
    end
end

function ActivityPowerAddCell:getTypePower(type)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local power = nil
    if type == 1 then --城堡
        power = playerInfo:getProperty("buildingPower")
    elseif type == 2 then --步兵营
        power = playerInfo:call("getAttributeByKey", "power_troops")
    elseif type == 3 then --学院
        power = playerInfo:getProperty("sciencePower")
    elseif type == 4 then --战争堡垒
        power = playerInfo:getProperty("fortPower")
    elseif type == 5 then --铁匠铺
        power = playerInfo:getProperty("equipPower")
    elseif type == 6 then --领主页
        power = playerInfo:getProperty("playerPower")
    end

    --向上取整
    local finalValue = atoi(string.format("%d", power))
    if math.abs(finalValue-power)<0.001 then
        finalValue = power
    else
        finalValue = math.ceil(power)
    end
    
    return finalValue
end

return ActivityPowerAddCell

