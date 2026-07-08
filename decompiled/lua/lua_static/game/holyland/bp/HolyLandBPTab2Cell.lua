local HolyLandBPTab2Cell = class("HolyLandBPTab2Cell", cc.TableViewCell)
local HolyLandBPBuyConfig = require("game.holyland.bp.HolyLandBPConfig").getInstance()

function HolyLandBPTab2Cell:create(actId)
    local cell = HolyLandBPTab2Cell.new()
    Drequire("game.holyland.bp.HolyLandBPTab2Cell_ui"):create(cell, 0)
	self.actId = actId
    self.actBlessingCtl = require("game.holyland.bp.HolyLandBPCtl").getInstance()
    return cell
end

function HolyLandBPTab2Cell:ctor()
	self.taskId = "";
	self.cur = 0
	self.target = 0
	self.taskType = 0
	self.points = 0
	self.state = ActivityBlessingRewardStatus.REWARD_STATUS_NO
	self.rewardType = 1
end

function HolyLandBPTab2Cell:refreshCell(info, rewardType)
	if info == nil then
		return
	end

	self.rewardType = rewardType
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
	self.taskConfig = HolyLandBPBuyConfig:getTaskConfig(self.actId, self.taskId)
	if not table.isNilOrEmpty(self.taskConfig) then
		local dialogId = self.taskConfig.dialogId
		if self.taskConfig.task_type == "140" then
			taskDesc = getLang(dialogId, self.taskConfig.target_param)
		else
			taskDesc = getLang(dialogId, self.taskConfig.target_num)
		end
	end

	self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzu04.png"))

	self.ui.m_lblTask:setString(taskDesc)
end

function HolyLandBPTab2Cell:onEnter()
	
end

function HolyLandBPTab2Cell:onExit()
	
end

--前往
function HolyLandBPTab2Cell:onBtnGoClick()
    PopupViewController:call("removeAllPopupView")
	if table.isNilOrEmpty(self.taskConfig) then
		return
	end

	local goType = self.taskConfig.task_go_type
	local goItemId = self.taskConfig.task_go
	CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
end

function HolyLandBPTab2Cell:onBtnGetRewardClick()
	HolyLandController.getInstance():getCmdManager():sendCmdGetTasksReward(self.actId, self.taskId, self.rewardType)
end

return HolyLandBPTab2Cell

