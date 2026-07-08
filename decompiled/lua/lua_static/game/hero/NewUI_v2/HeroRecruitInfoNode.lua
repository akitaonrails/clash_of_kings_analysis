local HeroRecruitInfoNode = class("HeroRecruitInfoNode",
	function() 
		return cc.Layer:create()
	end
)

local HeroRecruitRankCtl = require("game.hero.NewUI_v2.HeroRecruitRankController").getInstance()
local SHOW_TIME = 10*24*3600
function HeroRecruitInfoNode:create()
	local view = HeroRecruitInfoNode.new()
	Drequire("game.hero.NewUI_v2.HeroRecruitInfoNode_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function HeroRecruitInfoNode:initView()
	self.m_rewardIdTabs = {}
	self.ui.m_head:removeAllChildren()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)

	self.ui.m_head:addChild(headIcon)

	if playerInfo:call("isUseCustomPic") then
	local headImgNode = HFHeadImgNode:call("create")
		headImgNode:call("initHeadImgUrl2", self.ui.m_head, playerInfo:call("getCustomPicUrl"), 1, 100, true, cc.p(0, 0))
	end

	local pic = HeroRecruitRankCtl:getPosterPic()
	local frame = CCLoadSprite:call("getSF", pic)
	if frame then
		self.ui.m_kingPic:setSpriteFrame(frame)
	end

	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:updateUI()

	return true
end

function HeroRecruitInfoNode:checkEndTime(  )
	--本期结束时间 10天内显示倒计时
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
	local endTime = HeroRecruitRankCtl.m_endResultTime/1000
	local nowTime = getTimeStamp()
	local leftTime = endTime - nowTime
	if leftTime<SHOW_TIME then
		self.ui.m_leftTime:setVisible(true)
		self:updateCutDown()
		self.m_entryId = self:getScheduler():scheduleScriptFunc(
			function(dt) 
				if not tolua.isnull(self) then
					self:updateCutDown(dt) 
				end
			end, 1, false)
	else
		self.ui.m_leftTime:setVisible(false)
	end

end

function HeroRecruitInfoNode:updateCutDown( dt )
	local endTime = HeroRecruitRankCtl.m_endResultTime/1000
	local nowTime = getTimeStamp()
	local leftTime = endTime - nowTime
	if leftTime<0 then
		leftTime = 0
	end
	local _stamp = format_time(leftTime)
    self.ui.m_leftTime:setString(getLang("149323").._stamp)
end

function HeroRecruitInfoNode:getHeroQualityNum()
	-- 等级相同时，按品质降序排列（5金色、1橙色、4紫色、3蓝色、2绿色、0白色）
	local heroQualityMap = {
		["5"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_1"]},
		["1"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_2"]},
		["4"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_3"]},
		["3"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_4"]},
		["2"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_5"]},
		["0"] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum_6"]},
	}

	local heroList = HeroManager:getHeroInfo()
	if heroList ~= nil then
		for k,v in pairs(heroList) do
			if v.obtain == true then
				heroQualityMap[tostring(v.type)]["hasNum"] = heroQualityMap[tostring(v.type)]["hasNum"] + 1
			end
			heroQualityMap[tostring(v.type)]["maxNum"] = heroQualityMap[tostring(v.type)]["maxNum"] + 1
		end
	end
	-- dump(heroQualityMap, "heroQualityMap", 10)
	for k,v in pairs(heroQualityMap) do
		v.lable:setString(tostring(v.hasNum) .. "/" .. tostring(v.maxNum))
	end

end

function HeroRecruitInfoNode:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_HERORECRUIT_RANK_DATA")

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then
			rewardId = ref:getCString()
		end
		if self.m_requestingRewardIdTab and #self.m_requestingRewardIdTab > 0 then
			for i = 1, #self.m_requestingRewardIdTab do
				if rewardId == self.m_requestingRewardIdTab[i] then
					table.remove(self.m_requestingRewardIdTab, i)
					break
				end
			end
			if #self.m_requestingRewardIdTab == 0 then
				GameController:call("removeWaitInterface")
				self:getRewardDataAndOpenView()
			end
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function HeroRecruitInfoNode:onExit()
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_HERORECRUIT_RANK_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function HeroRecruitInfoNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function HeroRecruitInfoNode:onTouchEnded(x, y)
	
end

function HeroRecruitInfoNode:onClickHeroRecruit()
	CCSafeNotificationCenter:postNotification("msg_close_HeroRecruitRankView")
	CCCommonUtilsForLua.jumpToTarget( 7, "25" )
end

function HeroRecruitInfoNode:updateUI()
	self:checkEndTime()
	local rewardScore = HeroRecruitRankCtl:getRewardScore()
	if rewardScore>0 then
		self.ui.m_nodeGoal:setVisible(true)
		self.ui.m_lblGoal1:setString(getLang('5602122'))
		self.ui.m_lblGoal2:setString(getLang('5602123', rewardScore))
		local size1 = self.ui.m_lblGoal1:getContentSize()
		local posy = self.ui.m_lblGoal1:getPositionY()
		self.ui.m_lblGoal2:setPositionY(posy-size1.height-6)
	else
		self.ui.m_nodeGoal:setVisible(false)
	end

	local rankNum = ""
	if tonumber(HeroRecruitRankCtl.m_myRankNum) < 0 then
		rankNum = getLang("108714")
	else
		rankNum = tostring(HeroRecruitRankCtl.m_myRankNum)
	end
	self.ui.m_rank:setString(getLang("221103", rankNum))
	self.ui.m_heroRecruitPoints:setString(getLang("660006", CC_CMDITOA(HeroRecruitRankCtl.m_curHeroReruitPoints)))
	self.ui.m_lblPointDes1:setString(getLang("660013",HeroRecruitRankCtl.m_highRecruitPoist))
	self.ui.m_lblPointDes2:setString(getLang("660013",HeroRecruitRankCtl.m_normalRecruitPoint))
	self:getHeroQualityNum()
end
-----------排名奖励 目标功能------------

function HeroRecruitInfoNode:getMyRank(  )
	if self.viewType == 1 then
		return HeroRecruitRankCtl.m_myRankNum
	else
		return HeroRecruitRankCtl.m_allRankNum
	end
end

-- 获取奖励数据并打开奖励界面
function HeroRecruitInfoNode:getRewardDataAndOpenView()
	local myRank = self:getMyRank() or 0
	local found = false
	local index = 1
	local rewardTab = {}
	if myRank > 0 then
		for i = 1, #(self.m_rewardIdTab or {}) do
			local left = self.m_rewardIdTab[i].left
			local right = self.m_rewardIdTab[i].right
			if left <= myRank and myRank <= right then
				found = true
				index = #rewardTab

				local titleStr = getLang("221120") .. " (" .. getLang("170008") .. ": " .. myRank .. ")"
				rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
				local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
				local rwdData = arrayToLuaTable(rwd)
				for _, v in pairs(rwdData) do
					rewardTab[#rewardTab + 1] = v
				end
				break
			end
		end
	end
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right

		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		rewardTab[#rewardTab + 1] = {type = 1000, label = titleStr}
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			rewardTab[#rewardTab + 1] = v
		end
	end
	if not found then
		index = #rewardTab
		found = true
	end
	local titleName = getLang(self.config:getRewardTitle())
	local tipsDes = getLang(self.config:getRewardTips() or "221122")
	self:showRewardView(rewardTab, index, titleName, tipsDes)
end

function HeroRecruitInfoNode:showRewardView(rewardTab, index, titleName, tipsDes)
	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(rewardTab, index, titleName, tipsDes)
	PopupViewController:call("addPopupView", view)
end

-- 招募之神的排行奖励每期变化
function HeroRecruitInfoNode:getPhaseRewardId()
	local rewardId
	if self.config:getRankName() == "general" then
		if self.config:getRankGroupType() == "local" then -- 本服
			rewardId = HeroRecruitRankCtl.pic_id_2
		else
			rewardId = HeroRecruitRankCtl.pic_id_1
		end
	end
	return rewardId
end

-- 解析奖励
function HeroRecruitInfoNode:parseRewardId()
	if not self.m_rewardIdTabs[self.viewType] then
		self.m_rewardIdTabs[self.viewType] = {}
		rewardIdTabs = self.m_rewardIdTabs[self.viewType]
		local xmlName = self.config:getRewardTbl()
		local equipRewardId = self.config:getRewardId()

		if self.config:getRankName() == "general" then
			local rewardId = self:getPhaseRewardId()
			if rewardId then
				equipRewardId = rewardId
			end
		end

		local reward = CCCommonUtilsForLua:call("getPropByIdGroup", xmlName, equipRewardId, "reward")
		local rwdTab = string.split(reward, "|")
		for i = 1, #rwdTab do
			local rwdItem = string.split(rwdTab[i], ";")
			if #rwdItem >= 2 then
				local rwdIdx = string.split(rwdItem[1], "-")
				if #rwdIdx >= 2 then
					rewardIdTabs[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
				elseif #rwdIdx >= 1 then
					rewardIdTabs[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
				end
			end
		end
	end
	self.m_rewardIdTab = self.m_rewardIdTabs[self.viewType]
end

-- 检查奖励数据
function HeroRecruitInfoNode:checkRewardData()
	self:parseRewardId()

	self.m_requestingRewardIdTab = {}
	for i = 1, #self.m_rewardIdTab do
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		if #rwdData == 0 then
			self.m_requestingRewardIdTab[#self.m_requestingRewardIdTab + 1] = self.m_rewardIdTab[i].rewardId
		end
	end
end	

-- 获取奖励数据（没有时向服务器请求）
function HeroRecruitInfoNode:getRewardDataWithCheck()
	self:checkRewardData()

	if #self.m_requestingRewardIdTab == 0 then
		self:getRewardDataAndOpenView()
	else
		GameController:call("getInstance"):call("showWaitInterface")
		for i = 1, #self.m_requestingRewardIdTab do
			GlobalData:call("requestRewardData", self.m_requestingRewardIdTab[i])
		end
	end
end

function HeroRecruitInfoNode:getRankConfig( viewType )
	local params = {
		type = "general",
		viewType = viewType,-- 1单服,2全服
		pageSize = 200,
		selfId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	}
	local config = Drequire("game.CommonPopup.commonRank.CommonRankConfig"):createWithParams(params)
	return config
end

function HeroRecruitInfoNode:showRank( viewType )
	self.viewType = viewType
	self.config = self:getRankConfig(viewType)
	self:getRewardDataWithCheck()
end

function HeroRecruitInfoNode:onClickRankLocal(  )
	self:showRank(1)
end

function HeroRecruitInfoNode:onClickRankAll(  )
	self:showRank(2)
end

return HeroRecruitInfoNode