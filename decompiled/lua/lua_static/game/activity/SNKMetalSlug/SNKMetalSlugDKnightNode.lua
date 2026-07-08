local SNKMetalSlugDKnightNode = class("SNKMetalSlugDKnightNode", Drequire("game.FestivalActivities.FestivalActivitiesQuestionNode"))

local ccb_ui = "game.activity.SNKMetalSlug.SNKMetalSlugDKnightNode_ui"

function SNKMetalSlugDKnightNode:create(actId)
	local node = SNKMetalSlugDKnightNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function SNKMetalSlugDKnightNode:initNode()
	return true
end

function SNKMetalSlugDKnightNode:showIntroLabel()
	self.ui.m_descLabel:setString(getLang("9441873"))

	local info = ActivityController.getInstance():getProperty("aActivityInfo")
	if info then
		local actName = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name"))

		-- 这里参考 AllianceActivityView::scheduleHandle 中的处理逻辑
		local now = GlobalData:call("getWorldTime")
		local prevTime   = now                            - info:getProperty("activityST")
		local gapTime    = info:getProperty("activityET") - now
		local gapEnd     = info:getProperty("siegeET")    - now
		local rewardTime = info:getProperty("rewardTime") - now
		if info:getProperty("activityST") <= 0 then
			self.ui.m_contentLabel:setVisible(true)
			self.m_leftTime = 0
			-- 133004=黑暗骑士即将来袭，守住城堡获得奖励！
			-- 105800=活动准备中
			self.ui.m_contentLabel:setString(getLang("133004", actName) .. "\n" .. getLang("105800"))
		elseif prevTime <= 0 and info:getProperty("siegeST") <= 0 then
			self.ui.m_contentLabel:setVisible(true)
			self.m_leftTime = 0 - prevTime
			self.m_updateFunc = function(leftTime)
				-- 133004=黑暗骑士即将来袭，守住城堡获得奖励！
				-- 105804={0}后开始
				self.ui.m_contentLabel:setString(getLang("133004", actName) .. "\n" .. getLang("105804", CC_SECTOA(leftTime)))
			end
		elseif info:getProperty("siegeST") > 0 and rewardTime > 0 and gapEnd <= 0 then
			self.ui.m_contentLabel:setVisible(true)
			self.m_leftTime = rewardTime
			self.m_updateFunc = function(leftTime)
				-- 133081=本联盟活动已经结束，退出联盟将不会获得奖励。
				-- 133082=距离发奖还有{0}
				self.ui.m_contentLabel:setString(getLang("133081") .. "\n" .. getLang("133082", CC_SECTOA(leftTime)))
			end
		elseif info:getProperty("siegeST") <= 0 and gapTime > 0 then
			self.ui.m_contentLabel:setVisible(true)
			self.m_leftTime = gapTime
			self.m_updateFunc = function(leftTime)
				-- 133004=黑暗骑士即将来袭，守住城堡获得奖励！
				-- 105805={0}后结束
				self.ui.m_contentLabel:setString(getLang("133004", actName) .. "\n" .. getLang("105805", CC_SECTOA(leftTime)))
			end
		elseif info:getProperty("siegeST") > 0 and gapTime > 0 then
			self.ui.m_contentLabel:setVisible(true)
			self.m_leftTime = gapEnd
			self.m_updateFunc = function(leftTime)
				-- 133003=黑骑士来袭
				-- 133033={0}后攻城结束
				self.ui.m_contentLabel:setString(getLang("133003", actName) .. "\n" .. getLang("133033", CC_SECTOA(leftTime)))
			end
		else
			self.ui.m_contentLabel:setVisible(false)
			self.m_leftTime = 0
			self.m_updateFunc = nil
		end

		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
			self.entry = nil
		end
		if self.m_leftTime > 0 then
			self:onEnterFrame(0)
			self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
				self:onEnterFrame(dt)
			end, 1, false))
		end
	end
end

function SNKMetalSlugDKnightNode:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	self.m_leftTime = self.m_leftTime - dt
	if self.m_leftTime < 0 then
		self.m_leftTime = 0
		self:showIntroLabel()
	end

	if self.m_updateFunc then
		self.m_updateFunc(self.m_leftTime)
	end
end

function SNKMetalSlugDKnightNode:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function SNKMetalSlugDKnightNode:onClickAnswer()
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_PUSHPOP")
	ActivityController.getInstance():shouActUIById(self.gotoId)
end

return SNKMetalSlugDKnightNode