local ActivityBlessingTab1Cell = class("ActivityBlessingTab1Cell", cc.TableViewCell)

function ActivityBlessingTab1Cell:create(actId)
    local cell = ActivityBlessingTab1Cell.new()
    Drequire("game.civilization.BlessingNew.ActivityBlessingTab1Cell_ui"):create(cell, 0)
    self.actBlessingCtl = require("game.civilization.BlessingNew.ActivityBlessingCtl").getInstance()
	self.actId = actId
    return cell
end

function ActivityBlessingTab1Cell:ctor()
	self.level = 0;
	self.rewardId1 = "" --免费奖励
	self.rewardId2 = "" --付费奖励
	self.rewardId3 = "" --超级付费奖励
	self.exp = 0 --当前等级
	self.unlockBP1 = false
	self.unlockBP2 = false
	self.parentNode = nil
	self.receivesStatus = {ActivityBlessingRewardStatus.REWARD_STATUS_NO, ActivityBlessingRewardStatus.REWARD_STATUS_NO, ActivityBlessingRewardStatus.REWARD_STATUS_NO}
	CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "RamadanTheme2024_face")
end

function ActivityBlessingTab1Cell:refreshCell(info, unlockLevel, progress, unlockBP1, unlockBP2, isMaxLevel)
	self.exp = tonumber(info.exp) or 0
	self.level = tonumber(info.level) or 0
	self.rewardId1 = info.freeReward
	self.rewardId2 = info.payReward
	self.rewardId3 = info.superPayReward
	self.unlockBP1 = unlockBP1
	self.unlockBP2 = unlockBP2
	self.parentNode = info.view
	local rwdStatus = info.receives or "0,0,0"
	self.receivesStatus = CCCommonUtilsForLua:splitString(rwdStatus, ",");
	
	--第1组奖励
	if self.rewardCell1 == nil then
		if not self.rewardCell1 then
			self.rewardCell1 = Drequire("game.civilization.BlessingNew.ActivityBlessingRewardCell"):create()
			self.ui.m_nodeItem1:addChild(self.rewardCell1)
		end
	end
	local rwd1 = GlobalData:call("getCachedRewardData", self.rewardId1)
	local rwdData1 = arrayToLuaTable(rwd1) or {}
	if #rwdData1 > 0 then
		rwdData1[1]["group"] = 1
		rwdData1[1]["unlock"] = true
		rwdData1[1]["view"] = self.parentNode
		rwdData1[1]["receives"] = tonumber(self.receivesStatus[1])
		self.rewardCell1:refreshCell(rwdData1[1], 1)
	end

	--第2组奖励
	if self.rewardCell2 == nil then
		if not self.rewardCell2 then
			self.rewardCell2 = Drequire("game.civilization.BlessingNew.ActivityBlessingRewardCell"):create()
			self.ui.m_nodeItem2:addChild(self.rewardCell2)
		end
	end
	local rwd2 = GlobalData:call("getCachedRewardData", self.rewardId2)
	local rwdData2 = arrayToLuaTable(rwd2) or {}
	if #rwdData2 > 0 then
		rwdData2[1]["group"] = 2
		rwdData2[1]["unlock"] = self.unlockBP1
		rwdData2[1]["view"] = self.parentNode
		rwdData2[1]["receives"] = tonumber(self.receivesStatus[2])
		self.rewardCell2:refreshCell(rwdData2[1], 2)
	end

	--第3组奖励
	local rwd3 = GlobalData:call("getCachedRewardData", self.rewardId3)
	local rwdData3 = arrayToLuaTable(rwd3) or {}
	for i = 1, #rwdData3 do
		rwdData3[i]["group"] = 3
		rwdData3[i]["unlock"] = self.unlockBP2
		rwdData3[i]["view"] = self.parentNode
		rwdData3[i]["receives"] = tonumber(self.receivesStatus[3])
	end
	self.ui:setTableViewDataSource("m_tableView", rwdData3)

	self.ui.m_lblPoint:setString(tostring(self.exp))
	if isMaxLevel then
		self.ui.m_lblLevel:setString("MAX")
	else
		self.ui.m_lblLevel:setString(tostring(self.level))
	end

	--积分背景
	if self.actId == ActivityBlessingType.BLESS_TYPE_1 then
		self.ui.m_sprPointsClose:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzu07.png"))
		self.ui.m_sprPointsOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzu06.png"))
		self.ui.m_sprPointsClose:setScale(0.7)
		self.ui.m_sprPointsOpen:setScale(0.7)
		self.ui.m_nodeLiang:setScale(0.7)
	else
		self.ui.m_sprPointsClose:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzhe06.png"))
		self.ui.m_sprPointsOpen:setSpriteFrame(CCLoadSprite:call("loadResource", "xianzhe05.png"))
		self.ui.m_sprPointsClose:setScale(1)
		self.ui.m_sprPointsOpen:setScale(1)
		self.ui.m_nodeLiang:setScale(1)
	end

	--进度条缩放进度
	local status = ActivityBlessingPointsIconStatus.CLOSE
	if self.level < unlockLevel then
		status = ActivityBlessingPointsIconStatus.OPEN
		self.ui.m_sprProgress1:setScaleY(1)
		self.ui.m_sprProgress2:setScaleY(1)
	elseif self.level == unlockLevel then
		status = ActivityBlessingPointsIconStatus.LIGHT
		self.ui.m_sprProgress1:setScaleY(1)
		self.ui.m_sprProgress2:setScaleY(1)
		if progress <= 0.5 then
			self.ui.m_sprProgress2:setScaleY(progress*2)
		end
	else
		status = ActivityBlessingPointsIconStatus.CLOSE
		self.ui.m_sprProgress1:setScaleY(0)
		self.ui.m_sprProgress2:setScaleY(0)
		if self.level == unlockLevel + 1 and progress > 0.5 then
			self.ui.m_sprProgress1:setScaleY((progress-0.5)*2)
		end
	end

	--设置积分背景显示状态
	self:setBookStatus(status)
end

function ActivityBlessingTab1Cell:initLang()
end

function ActivityBlessingTab1Cell:onEnter()
	
end

function ActivityBlessingTab1Cell:onExit()

end

function ActivityBlessingTab1Cell:setBookStatus(status)
	if not self.progressAni then
        local ani = utils.createSpine( "ActivityBlessing_points"..self.actBlessingCtl:getAniIdxByActId(self.actId), "animation")
        if ani then
            self.ui.m_nodeLiang:addChild(ani)
            self.progressAni = ani
        end
    end

	if ActivityBlessingPointsIconStatus.LIGHT == status then
		self.ui.m_nodeLiang:setVisible(true)
		self.ui.m_sprPointsOpen:setVisible(true)
		self.ui.m_sprPointsClose:setVisible(false)
		self.ui.m_lblLevel:setColor(cc.c3b(0, 0, 0))
	elseif ActivityBlessingPointsIconStatus.OPEN == status then
		self.ui.m_nodeLiang:setVisible(false)
		self.ui.m_sprPointsOpen:setVisible(true)
		self.ui.m_sprPointsClose:setVisible(false)
		self.ui.m_lblLevel:setColor(cc.c3b(0, 0, 0))
	else
		self.ui.m_nodeLiang:setVisible(false)
		self.ui.m_sprPointsOpen:setVisible(false)
		self.ui.m_sprPointsClose:setVisible(true)
		self.ui.m_lblLevel:setColor(cc.c3b(255, 255, 255))
	end
end

return ActivityBlessingTab1Cell

