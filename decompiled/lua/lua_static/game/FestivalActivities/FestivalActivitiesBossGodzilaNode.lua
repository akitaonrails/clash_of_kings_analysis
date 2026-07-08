local FestivalActivitiesBossGodzilaNode = class("FestivalActivitiesBossGodzilaNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBossGodzilaNode_ui"

function FestivalActivitiesBossGodzilaNode:ctor(actId)
	local ccb_ui = default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FestivalActivitiesBossGodzilaNode:create(actId)
	local node = FestivalActivitiesBossGodzilaNode.new(actId)
	if node:initNode() then return node end
end

function FestivalActivitiesBossGodzilaNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesBossGodzilaNode:initBase()
	self.bossCtl = require("game.FestivalActivities.FestivalActivitiesBossGodzilaController").getInstance()
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")

	self:changeBg()
	
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("108525"))
end

function FestivalActivitiesBossGodzilaNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()
		local bg = nil
        if CCLoadSprite:call("getSF", self.bgPic .. ".png") then 
        	bg = CCLoadSprite:createSprite(self.bgPic .. ".png")
        else
        	bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
        	bg:setScale(0.85)
        end		
		self.ui.m_bgNode:addChild(bg)
	end
end

--切分页显示出来的回调
function FestivalActivitiesBossGodzilaNode:showFunc()
	-- body
end

function FestivalActivitiesBossGodzilaNode:onEnter( )
	self:onEnterFrame(0)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
	end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end

	CCSafeNotificationCenter:registerScriptObserver(self, self:registerHandler(onGetRewardDetailBack), "MSG_GET_REWARD_DETAIL_BACK")

	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	CCSafeNotificationCenter:registerScriptObserver(self, self:registerHandler(callback), "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesBossGodzilaNode:onEnterFrame(dt)
	-- 机械巨兽还未出现
	local timeStr = getLang("650089")
	if self.m_data then
		if not self.m_data.hasNPC then
			local now = getTimeStamp()
			if self.m_data.timeAt and tonumber(self.m_data.timeAt) > now then
				-- {0}后机械巨兽出现
				timeStr = getLang("650087", format_time(tonumber(self.m_data.timeAt) - now))
			else
				
			end
		else
			-- 机械巨兽已经出现在{0}，快去消灭它吧!
			-- timeStr = "机械巨兽已经出现在{0}，快去消灭它吧!" --getLang("650088")
			local point = WorldController:call("getPointByIndex", self.m_data.positionindex)
			local posStr = "("..point.x..","..point.y..")"
			timeStr = getLang("650088", posStr)
		end
	end
	self.ui.m_bossTimeLabel:setString(timeStr)
end

function FestivalActivitiesBossGodzilaNode:onExit( )
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesBossGodzilaNode:updateUI()
	--默认隐藏
	self.ui.m_gotoBtn:setVisible(false)

	local data = self.bossCtl:getData(self.actId)
	if data then
		self.m_data = data
		self:setReward(data.reward)
		if data.hasNPC and data.positionindex then
			self.ui.m_gotoBtn:setVisible(true)
		end
	else
		self.ui:setTableViewDataSource("m_listTableView", {})
	end
end

function FestivalActivitiesBossGodzilaNode:reqData()
	self.bossCtl:reqData(self.actId)
end

function FestivalActivitiesBossGodzilaNode:setReward(rewardId)
	if not rewardId or rewardId == "" then
		self.ui:setTableViewDataSource("m_listTableView", {})
		return 
	end
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FestivalActivitiesBossGodzilaNode:onClickGoto()
	local posIndex = self.m_data.positionindex
    if SceneController:call("getCurrentSceneId") == 11 then
        local point = WorldController:call("getPointByIndex", tonumber(posIndex))
        WorldMapView:call("gotoTilePoint", point)
		WorldMapView:call("openTilePanel", pointIndex)
    else
        SceneController:call("gotoScene", 11, false, true, tonumber(posIndex))
    end
	PopupViewController:call("forceClearAll", true)
end

function FestivalActivitiesBossGodzilaNode:onClickTip()
	local descDialogId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(descDialogId))
	PopupViewController:addPopupView(view)
end

return FestivalActivitiesBossGodzilaNode