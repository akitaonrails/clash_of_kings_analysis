local ActivityBlessingTab2Cell = class("ActivityBlessingTab2Cell", cc.TableViewCell)
local ActBlessingConfig = require("game.civilization.BlessingNew.ActivityBlessingConfig").getInstance()

function ActivityBlessingTab2Cell:create(actId)
    local cell = ActivityBlessingTab2Cell.new()
    Drequire("game.civilization.BlessingNew.ActivityBlessingTab2Cell_ui"):create(cell, 0)
	self.actId = actId
    self.actBlessingCtl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
    return cell
end

function ActivityBlessingTab2Cell:ctor()
	self.taskId = "";
	self.cur = 0
	self.target = 0
	self.taskType = 0
	self.points = 0
	self.state = ActivityBlessingRewardStatus.REWARD_STATUS_NO
	self.tab = 2
end

function ActivityBlessingTab2Cell:refreshCell(info, tab)
	if info == nil then
		return
	end

	self.tab = tab
	self.taskId = info.taskId;
	self.cur = tonumber(info.cur) or 0
	self.target = tonumber(info.target) or 0
	self.taskType = tonumber(info.taskType) or 0
	self.points = tonumber(info.pointsReward) or 0
	self.state = tonumber(info.state) or ActivityBlessingRewardStatus.REWARD_STATUS_NO  --0:可领奖 1:未达到领取条件 2:已领取

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang("106228"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("140555"))
	if self.state == ActivityBlessingRewardStatus.REWARD_STATUS_YES then
		self.ui.m_btnGo:setVisible(false)
		self.ui.m_btnGetReward:setVisible(true)
		self.ui.m_btnGetReward:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("140555"))
	elseif self.state == ActivityBlessingRewardStatus.REWARD_STATUS_FINISHED then
		self.ui.m_btnGo:setVisible(false)
		self.ui.m_btnGetReward:setVisible(true)
		self.ui.m_btnGetReward:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101312"))
	else
		self.ui.m_btnGo:setVisible(true)
		self.ui.m_btnGetReward:setVisible(false)
	end
	self.ui.m_lblNum:setString(self.cur.."/"..self.target)
	self.ui.m_lblPointsNum:setString(self.points)
	self.ui.m_lblPoints:setString(getLang('133114'))

	local taskDesc = ""
	self.taskConfig = ActBlessingConfig:getTaskConfig(self.actId, self.taskId)
	if not table.isNilOrEmpty(self.taskConfig) then
		local dialogId = self.taskConfig.dialogId
		taskDesc = getLang(dialogId, tostring(self.target))
	end

	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzu04.png"))
	else
		self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzhe04.png"))
	end

	self.ui.m_lblTask:setString(taskDesc)
end

function ActivityBlessingTab2Cell:onEnter()
	
end

function ActivityBlessingTab2Cell:onExit()
	
end

--前往
function ActivityBlessingTab2Cell:onBtnGoClick()
    PopupViewController:call("removeAllPopupView")
	if table.isNilOrEmpty(self.taskConfig) then
		return
	end

	local goType = self.taskConfig.task_go_type
	local goItemId = self.taskConfig.task_go
	CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
end

function ActivityBlessingTab2Cell:onBtnGetRewardClick()
	self.actBlessingCtl:sendCmdGetTasksReward(self.actId, self.taskId, self.tab-1)
end

return ActivityBlessingTab2Cell

