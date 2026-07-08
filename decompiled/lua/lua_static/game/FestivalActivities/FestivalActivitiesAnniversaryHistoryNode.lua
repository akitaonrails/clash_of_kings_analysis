
local FestivalActivitiesAnniversaryHistoryNode = class("FestivalActivitiesAnniversaryHistoryNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesAnniversaryHistoryNode_ui"

-- ActvityId: 57422
-- Type: 35


function FestivalActivitiesAnniversaryHistoryNode:create(actId, ccb_ui)
	CCLoadSprite:call('loadDynamicResourceByName', 'AnniversaryRecord_face')
	local node = FestivalActivitiesAnniversaryHistoryNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesAnniversaryHistoryNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
end

function FestivalActivitiesAnniversaryHistoryNode:initNode( )
	return true
end

function FestivalActivitiesAnniversaryHistoryNode:initBase()
	self.ctl = Drequire("game.activity.AnniversaryHistory.AnniversaryHistoryController").new(self.actId)
	
	registerNodeEventHandler(self)
	
	Dprint('FestivalActivitiesAnniversaryHistoryNode:initBase', self.actId)
	local _bgName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "Advertise_pic")

	local bg = nil
	if _bgName and _bgName ~= "" then
		if CCLoadSprite:call("getSF", _bgName .. ".png") then 
			bg = CCLoadSprite:createSprite(_bgName .. ".png")
		end
	end
	if bg == nil then
		bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
		bg:setScale(0.85)
	end		
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)

	self.ui.m_gotoBtn:setEnabled(false)

	self:doGetSignData()
end

function FestivalActivitiesAnniversaryHistoryNode:onCleanup()
	-- if self.rewardCancelable then
	-- 	self.rewardCancelable()
	-- end
end

function FestivalActivitiesAnniversaryHistoryNode:refreshViewFromData(data)
	self.ui.m_gotoBtn:setEnabled(true)
	local state = self.ctl:getSignState()
	-- self.ui.m_gotoBtn:setEnabled(state == 0)

	if state == 0 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("180188"))
	else
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("180190"))
	end

	-------------------------

	local signCount = tonumber(data.count)
	local awardsStr = data.awards
	local gainedStr = data.already

	local process = signCount
	local progressBarSize = self.ui.m_progressNode:getContentSize()
	local viewWidth = progressBarSize.width - 60

	local hashGained = {}
	local arr = gainedStr and string.split(gainedStr, ",")
	for _, v in pairs(arr or {}) do
		if tonumber(v) then
			hashGained[tonumber(v)] = true
		end
	end

	arr = awardsStr and string.split(awardsStr, "|")

	local rewardArr = {}
	for _, v in pairs(arr or {}) do
		if v then
			local arr2 = string.split(v, ":")
			local days = tonumber(arr2[1])
			local rewardId = arr2[2]
	
			local one = {
				target = days,
				gained = hashGained[days],
				reward = rewardId,
			}
			table.insert(rewardArr, one)
		end
	end
	local view = createACommonProgressView(rewardArr, process, function(one)
		self.ctl:requestDoGetProgressRewards(one.target, function(data)
			local awards = data.awards
			createTableFlyReward(awards)
		end)
	end, viewWidth)
	if view then
		if self.progressView then
			self.ui.m_progressNode:removeChild(self.progressView)
		end
		view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
		self.ui.m_progressNode:addChild(view)
		self.progressView = view
	end
end

function FestivalActivitiesAnniversaryHistoryNode:doGetSignData()
	self.ctl:requestGetSignData(function(data)
		if self.refreshViewFromData then
			self:refreshViewFromData(data)
		end
	end)
end

function FestivalActivitiesAnniversaryHistoryNode:onClickGoto()
	local state = self.ctl:getSignState()
	if state == 0 then
		self.ctl:requestDoSign(function()
			if self.doGetSignData then
				self:doGetSignData()
			end
			local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
			local now = getTimeStamp()
			local mainCityLv = FunBuildController:call("getMainCityLv")
			
		end)
	end

	local view = Drequire("game.activity.AnniversaryHistory.AnniversaryHistoryView"):create(self.actId)
	if view then
		PopupViewController:addPopupView(view)
	end
end


return FestivalActivitiesAnniversaryHistoryNode