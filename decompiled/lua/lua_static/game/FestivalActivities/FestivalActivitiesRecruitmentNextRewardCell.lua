local FestivalActivitiesRecruitmentNextRewardCell = class("FestivalActivitiesRecruitmentNextRewardCell", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentNextRewardCell_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesRecruitmentNextRewardCell_v2_ui"
end

local default_max_title_witdh = 434
function FestivalActivitiesRecruitmentNextRewardCell:create(info)
	local node = FestivalActivitiesRecruitmentNextRewardCell.new()
	Drequire(default_ccb_ui):create(node, 0)
	if node:initNode(info)then
		return node
	end
end

function FestivalActivitiesRecruitmentNextRewardCell:initNode(info)
	self.m_info = info
	self:updateNode()
	return true
end

function FestivalActivitiesRecruitmentNextRewardCell:updateNode()
	if self.m_info.luckyReturnType == 0 then --非回归
		self.ui.m_titleLabel:setString(getLang("4250075",self.m_info.nextCount))
	elseif self.m_info.luckyReturnType == 1 then --回归
		self.ui.m_titleLabel:setString(getLang("4250072"))
	end
	local fontsize = 18 + 1
	repeat
		fontsize = fontsize - 1
		self.ui.m_titleLabel:setSystemFontSize(fontsize)
	until(self.ui.m_titleLabel:getContentSize().width <= default_max_title_witdh or fontsize <= 10)
		
	if self.m_info.luckyReturnType == 0 and self.m_info.newReward then
		self.ui.m_newNode:setVisible(true)
		self.ui.m_listView:setVisible(false)
		self.ui.m_newDesTxt:setString(getLang("182255"))
		self.ui.m_rewardButton:setSwallowsTouches(false)

		local rewardT = splitString(self.m_info.awardId, ";")
		GlobalData:call("requestMultiRewardData", rewardT)

	else
		self.ui.m_newNode:setVisible(false)
		self.ui.m_listView:setVisible(true)
		self:setReward(self.m_info.awardId, true)
	end
end

function FestivalActivitiesRecruitmentNextRewardCell:setData(info)
	self.m_info = info
	self:updateNode()
end

function FestivalActivitiesRecruitmentNextRewardCell:setReward( rewardId, requestFromServer )
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listView", rewardData)
    elseif requestFromServer then
        -- self.m_requestedRewardId = rewardId
        GlobalData:call("requestRewardData", rewardId)
    end
end

function FestivalActivitiesRecruitmentNextRewardCell:onEnter(  )
	local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.m_info.awardId and self.m_info.awardId == rewardId then
            self:setReward(rewardId, false)
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesRecruitmentNextRewardCell:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesRecruitmentNextRewardCell:onRewardButtonClick()
	local mbLimit = splitString(self.m_info.mbLimit, "|")
	local rewardT = splitString(self.m_info.awardId, ";")
	local mCount = table.getn(mbLimit)
	local rCount = table.getn(rewardT)
	if mCount == rCount then
		local showReward = true
		local rewardTab = {}
		for index = 1, mCount do
			local mb = mbLimit[index]
			local rw = rewardT[index]
			local lSlots = splitString(mb, ";")
			local title = ""
			if #lSlots == 2 then
				local lStr = atoi(lSlots[1]) > 30  and getLang("160001") .. tostring(atoi(lSlots[1]) - 30) or lSlots[1]
				local rStr = atoi(lSlots[2]) > 30  and getLang("160001") .. tostring(atoi(lSlots[2]) - 30) or lSlots[2]
				local finalStr = lStr .. "-" .. rStr
				if lSlots[1] == lSlots[2] then finalStr = lStr end
				title = getLang("182261", finalStr)
			end
			table.insert(rewardTab, {type = 1000, label = title})

			local reward = GlobalData:call("getCachedRewardData", tostring(rw))
			local rewardData = arrayToLuaTable(reward) 
			if #rewardData > 0 then
				for _, rwd in ipairs(rewardData) do
					table.insert(rewardTab, rwd)
				end
			else
				showReward = false
				break
			end
		end

		if showReward then
			local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, 0, getLang("182256"), "")
			PopupViewController:call("addPopupView", view)
		end
	end
end

return FestivalActivitiesRecruitmentNextRewardCell