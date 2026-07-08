local Anniversary12BPTab2Cell = class("Anniversary12BPTab2Cell", cc.TableViewCell)
local HolyLandBPBuyConfig = require("game.holyland.bp.HolyLandBPConfig").getInstance()

function Anniversary12BPTab2Cell:create(actId)
    local cell = Anniversary12BPTab2Cell.new()
    Drequire("game.anniversary12.bp.Anniversary12Tab2Cell_ui"):create(cell, 0)
	
    self.ctl = require("game.anniversary12.bp.Anniversary12BPCtl").getInstance()
	self.actId = self.ctl.activityId
    return cell
end

function Anniversary12BPTab2Cell:ctor()
	self.taskId = "";
	self.cur = 0
	self.target = 0
	self.taskType = 0
	self.points = 0
	self.state = ActivityBP12ewardStatus.REWARD_STATUS_NO
	self.rewardType = 1
	self.rewardData = nil
end

function Anniversary12BPTab2Cell:refreshCell(info, rewardType,giftInfo)
	if info == nil then
		return
	end

	self.giftInfo = giftInfo
	self.rewardType = rewardType
	self.taskId = info.taskId;
	self.cur = tonumber(info.curNum) or 0
	self.target = tonumber(info.target) or 0
	self.taskType = tonumber(info.taskType) or 0
	self.points = tonumber(info.pointsReward) or 0
	self.state = tonumber(info.state) or ActivityBP12ewardStatus.REWARD_STATUS_NO  --0:可领奖 1:未达到领取条件 2:已领取

	local bgSprite = CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_xiao2.png")
	local bgSpriteHL = CCLoadSprite:call("createScale9Sprite", "Common666_butten_lv_xiao2.png")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang("106228"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("140555"))
	if self.state == ActivityBP12ewardStatus.REWARD_STATUS_YES then
		self.ui.m_btnGo:setVisible(false)
		self.ui.m_btnGetReward:setVisible(true)
		self.ui.m_btnGetReward:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("140555"))
	elseif self.state == ActivityBP12ewardStatus.REWARD_STATUS_FINISHED then
		self.ui.m_btnGo:setVisible(false)
		local lang = getLang("101312")
		if tonumber(giftInfo.isBuy) == 0 then
			lang = "继续领取"
			self.ui.m_btnGetReward:setEnabled(true)
			bgSprite = CCLoadSprite:call("createScale9Sprite", "Common666_butten_cheng_xiao2.png")
			bgSpriteHL = CCLoadSprite:call("createScale9Sprite", "Common666_butten_cheng_xiao2.png")
		else
			self.ui.m_btnGetReward:setEnabled(false)
		end
		self.ui.m_btnGetReward:setVisible(true)
		
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, lang)
	else
		self.ui.m_btnGo:setVisible(true)
		self.ui.m_btnGetReward:setVisible(false)
	end
    self.ui.m_addDoubleIcon:setVisible(tonumber(self.giftInfo.isBuy) == 1)	

	self.ui.m_btnGetReward:setBackgroundSpriteForState(bgSprite, CCControlStateNormal)
	self.ui.m_btnGetReward:setBackgroundSpriteForState(bgSpriteHL, CCControlStateHighlighted)

	self.ui.m_lblNum0:setString(self.cur)
	self.ui.m_lblNum:setString("/"..self.target)
	--self.ui.m_lblPointsNum:setString(self.points)
	--self.ui.m_lblPoints:setString(getLang('133114'))

	local taskDesc = ""
	self.taskConfig = self.ctl:getTaskConfig(self.actId, self.taskId)
	if not table.isNilOrEmpty(self.taskConfig) then
		local dialogId = self.taskConfig.desc
		if self.taskConfig.task_type == "140" then
			taskDesc = getLang(dialogId, info.targetParam)
		else
			taskDesc = getLang(dialogId, self.target)
		end
	end

	--self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzu04.png"))
	local allData = {}
	local list = {}
	self.ui.m_lblTask:setString(taskDesc)

	-- m_lblNum 紧跟在 m_lblTask 后面
	local taskPosX = self.ui.m_lblTask:getPositionX()
	local taskWidth = self.ui.m_lblTask:getContentSize().width * self.ui.m_lblTask:getScaleX()
	self.ui.m_lblNum0:setPositionX(taskPosX + taskWidth + 5)
	self.ui.m_lblNum:setPositionX(taskPosX + taskWidth  + 5 + self.ui.m_lblNum0:getContentSize().width)
	local color = tonumber(self.cur) < tonumber(self.target) and cc.c3b(255,90,97) or cc.c3b(255,230,143) 
	self.ui.m_lblNum0:setColor(color)

	local rwd = GlobalData:call("getCachedRewardData", info.rewardId)
    local rwdData = arrayToLuaTable(rwd)
		
	if rwdData and #rwdData > 0 then
		for j,reward in ipairs(rwdData) do
			table.insert(allData,reward)
		end
	else
		table.insert(list,info.rewardId)
	end 
	
	if info.trialPoint then
		local data = {
			value = {	
				id ="36014057",
				num = info.trialPoint
			},
			type = "7"
		}
		table.insert(rwdData, 1, data)
	end
	if next(list) ~= nil then
		GlobalData:call("shared"):call("requestMultiRewardData", list)
	end
	if next(allData) == nil then return end

	-- 奖励展示（TableView）
	if rwdData and #rwdData > 0 then
		self.rewardData = rwdData
		if not self.rewardTableView then
			self:createRewardTableView()
		end
		self.rewardTableView:reloadData()
	end
end

function Anniversary12BPTab2Cell:createRewardTableView()
	local tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.ui.m_listNode:addChild(tableView)
	tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	tableView:setDelegate()
	tableView:registerScriptHandler(function(tab, idx) return self:rewardCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:rewardCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	tableView:registerScriptHandler(function(tab, idx) return self:rewardNumberOfCellsInTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	tableView:reloadData()
	self.rewardTableView = tableView
end

function Anniversary12BPTab2Cell:rewardCellSizeForTable(tab, idx)
	return 80, 85
end

function Anniversary12BPTab2Cell:rewardCellAtIndex(tab, idx)
	idx = idx + 1
	local info = self.rewardData[idx]
	local cell = cc.Layer:create()
	Drequire("game.chapter.ChapterRewardCell_ui"):create(cell)
	LibaoCommonFunc.createRewardItemInfo(info, cell.ui.m_picNode, 96, nil, nil, nil, true)
	cell.ui.m_numLabel:setString('x'..(info.value.count or info.value.num))
	cell:setScale(0.6)
	return cell
end

function Anniversary12BPTab2Cell:rewardNumberOfCellsInTableView(tab, idx)
	if self.rewardData then
		return #self.rewardData
	end
	return 0
end

function Anniversary12BPTab2Cell:onEnter()
	
end

function Anniversary12BPTab2Cell:onExit()
	
end

--前往
function Anniversary12BPTab2Cell:onBtnGoClick()
    PopupViewController:call("removeAllPopupView")
	if table.isNilOrEmpty(self.taskConfig) then
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local goType = self.taskConfig.go_type
	local goItemId = self.taskConfig.task_go
	CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
end

function Anniversary12BPTab2Cell:onBtnGetRewardClick()
	if self.state == ActivityBP12ewardStatus.REWARD_STATUS_FINISHED and tonumber(self.giftInfo.isBuy) == 0 then
		local arr1 = {}
		local arr2 = {}
		arr1,arr2 = require("game.anniversary12.bp.Anniversary12BPCtl").getInstance():getAllItemList()
		local view = Drequire("game.anniversary12.bp.Anniversary12BpPayView"):create(self.giftInfo.exchangeId,arr1,arr2,2)
	    PopupViewController:addPopupView(view)
		return
	end
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	require("game.anniversary12.bp.Anniversary12BPCtl").getInstance():sendCmdGetReward2(self.taskId)
end

return Anniversary12BPTab2Cell

