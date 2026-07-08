local QueenWorldCupJoinView = class("QueenWorldCupJoinView",
	function() 
		return cc.Layer:create()
	end
)

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupJoinView:create()
	local view = QueenWorldCupJoinView.new()
	Drequire("game.QueenWorldCup.QueenWorldCupJoinView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function QueenWorldCupJoinView:initView()
	CCLoadSprite:call("doResourceByCommonIndex",200, true);
	CCLoadSprite:call("doResourceByCommonIndex",202, true);
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setScale(1)
	end
	self:initData()
	return true
end

function QueenWorldCupJoinView:initData()
	qwcCtl:getClientConfig()
	self.m_data = qwcCtl.m_clientData.tab1 or {}
	self.urlKey = ""
	self.m_nowPicIndex = 1
	self.m_rewardTab = {}
	self:getTimeConfig()
	self:setView()
end

function QueenWorldCupJoinView:getTimeConfig()
	self.time_config = {}
	local new_date = self.m_data.new_date
	local end_date = self.m_data.end_date
	local date_arr = string.split(new_date, "|")
	for i=1, #date_arr do
		local config_str = date_arr[i]
		local config_arr = string.split(config_str, ";")
		local urlKey = "QueenWorldCupSignUp"
		if config_arr[1] ~= "0" then
			urlKey = "QueenWorldCupSignUp_" .. config_arr[1] 
		end
		local one_config = {
			urlKey = urlKey,
			timeTxt = config_arr[2],
			btnTxt = config_arr[3],
			timeStamp = self:getTimeStamp(config_arr[4])
		}
		
		table.insert( self.time_config, #self.time_config+1, one_config )
	end
	-- 结束时间插入
	local endTimeStamp = self:getTimeStamp(end_date)
	local len = #self.time_config
	if len > 0 then
		local data = self.time_config[len]
		local lastData = {
			urlKey = data.urlKey,
			timeTxt = data.timeTxt,
			btnTxt = data.btnTxtbtnTxt,
			timeStamp = endTimeStamp
		}
		table.insert( self.time_config, #self.time_config+1, lastData )
	end

	dump(self.time_config, "self.time_configself.time_config", 10)
end

function QueenWorldCupJoinView:getTimeStamp(timeStr)
	local time = 0
	if timeStr then
		-- 2019-10-17-00-00-00
		local arrTime = string.split(timeStr, "-")
		time = os.time({year=tonumber(arrTime[1] or ""),
							month=tonumber(arrTime[2] or ""),
							day=tonumber(arrTime[3] or ""),
							hour=tonumber(arrTime[4] or ""),
							min=tonumber(arrTime[5] or ""),
							sec=tonumber(arrTime[6] or "")})
	end
	return time 
end

function QueenWorldCupJoinView:setView()
	self:addRankReward()
	self:addPlayerPic()
end

function QueenWorldCupJoinView:addRankReward()
	local tab1ClientData = self.m_data.goodsArr
	if tab1ClientData and #tab1ClientData == 3 then
		local rewardArr = {{pos=ccp(320,100), rank=1, goods=tab1ClientData[1], skinName = self.m_data.skinName, skinPic = self.m_data.skinPic}, 
						{pos=ccp(108,100), rank=2, goods=tab1ClientData[2], skinName = self.m_data.skinName, skinPic = self.m_data.skinPic}, 
						{pos=ccp(532,100), rank=3, goods=tab1ClientData[3], skinName = self.m_data.skinName, skinPic = self.m_data.skinPic}}
		for i=1, #rewardArr do
			local rw = rewardArr[i]
			local cell = Drequire("game.QueenWorldCup.QueenWorldCupRankRewardCell"):create(rw)
			cell:setPosition(rw.pos)
			self.ui.m_layerRankReward:addChild(cell)
		end
	end
end

function QueenWorldCupJoinView:addPlayerPic()
	local picArr = self.m_data.picArr or {}
	if self.m_nowPicIndex >= 1 and self.m_nowPicIndex <= #picArr and picArr[self.m_nowPicIndex] then
		self.ui.m_layerImage:removeAllChildren()
		local scrollViewSize = self.ui.m_layerImage:getContentSize()
		local scrollView = cc.ScrollView:create()
		scrollView:setViewSize(scrollViewSize)
		scrollView:setDirection(kCCScrollViewDirectionVertical)
		self.ui.m_layerImage:addChild(scrollView)

		local spr = CCLoadSprite:call("createSprite", picArr[self.m_nowPicIndex] .. ".png")
		-- CCCommonUtilsForLua:call("setSpriteMaxSize", spr, scrollViewSize.height, true)
		local scrollContentHeight = spr:getContentSize().height
		local offsetWidth = (scrollViewSize.width - spr:getContentSize().width)/2
		scrollView:addChild(spr)
		scrollView:setContentSize(cc.size(scrollViewSize.width, scrollContentHeight))
		scrollView:setContentOffset(cc.p(offsetWidth, scrollViewSize.height - scrollContentHeight))
		if scrollViewSize.height >= scrollContentHeight then
			scrollView:setTouchEnabled(false)
		else
			scrollView:setTouchEnabled(true)
		end
	end
end

function QueenWorldCupJoinView:onClickRankReward()
	self:getRewardDataWithCheck()
end

function QueenWorldCupJoinView:onClickAssistReward()
	local params = {}
    params.title = ""
    params.info = getLang("623418") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function QueenWorldCupJoinView:onClickGotoSignUp()
	local view = Drequire("game.activity.web.WebActivityView"):create(nil, self.urlKey)
	PopupViewController:addPopupInView(view)
	GlobalData:call("shared"):setProperty("paramStrFromShareUrl", "")
end

function QueenWorldCupJoinView:onClickShare()
	local dialogId = "623419"
	local chat = require("game.controller.ChatSharedController")
	chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, dialogId, {}, "Chat_Key_QueenWorldCupJoin")
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("111137"))
end

function QueenWorldCupJoinView:onClickLeft()
	if self.m_nowPicIndex-1 >= 1 then
		self.m_nowPicIndex = math.max(1, self.m_nowPicIndex-1)
		self:addPlayerPic()
	end
end

function QueenWorldCupJoinView:onClickRight()
	local picArr = self.m_data.picArr or {}
	if self.m_nowPicIndex+1 <= #picArr then
		self.m_nowPicIndex = math.min(#picArr, self.m_nowPicIndex+1)
		self:addPlayerPic()
	end
end

function QueenWorldCupJoinView:update(dt)
	-- 1/ 获取客户端当前时间戳、时间table： os.time()  、 os.date("*t",os.time())
	-- 2/ 获取格林尼治此刻时间table :  os.date("!*t", os.time()) 
	-- 3/ 获取客户端当前时区：os.difftime(now, os.time(os.date("!*t", os.time())))/3600
	local now = os.time(os.date("!*t", os.time()))
	local nowState = 0
	local len = #self.time_config
	for i=1, len do
		if now >= self.time_config[i].timeStamp then
			nowState = i
		end
	end
	local timeLeft = 0
	if nowState == len then -- 活动已结束
		self.ui.m_lblSingUpTime:setString(getLang("176075"))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGotoSignUp, getLang("623565"))
		self.urlKey = ""
	else
		local btnTxt = ""
		local timeTxt = ""
		local urlKey = ""
		if nowState == 0 then -- 活动未开始
			local dataNext = self.time_config[nowState+1]
			if dataNext then
				timeLeft = dataNext.timeStamp - now
				btnTxt = "623565" --前往
				timeTxt = "150283" -- 活动开始时间
				urlKey = dataNext.urlKey
			end
		else
			local data = self.time_config[nowState]
			local dataNext = self.time_config[nowState+1]
			if data and dataNext then
				timeLeft = dataNext.timeStamp - now
				btnTxt = data.btnTxt
				timeTxt = data.timeTxt
				urlKey = data.urlKey
			end
		end
		self.ui.m_lblSingUpTime:setString(getLang(timeTxt, CC_SECTOA(timeLeft)))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGotoSignUp, getLang(btnTxt))
		self.urlKey = urlKey
		qwcCtl:setCurStateData(urlKey, btnTxt)
	end
end

function QueenWorldCupJoinView:onEnter()
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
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

function QueenWorldCupJoinView:onExit()
	if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

-- 解析奖励
function QueenWorldCupJoinView:parseRewardId()
	if not self.m_rewardIdTab then
		self.m_rewardIdTab = {}
		local reward = self.m_data.reward or ""
		local rwdTab = string.split(reward, "|")
		for i = 1, #rwdTab do
			local rwdItem = string.split(rwdTab[i], ";")
			if #rwdItem >= 2 then
				local rwdIdx = string.split(rwdItem[1], "-")
				if #rwdIdx >= 2 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[2]), rewardId = rwdItem[2]}
				elseif #rwdIdx >= 1 then
					self.m_rewardIdTab[i] = {left = tonumber(rwdIdx[1]), right = tonumber(rwdIdx[1]), rewardId = rwdItem[2]}
				end
			end
		end
	end
end

-- 检查奖励数据
function QueenWorldCupJoinView:checkRewardData()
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
function QueenWorldCupJoinView:getRewardDataWithCheck()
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

-- 获取奖励数据并打开奖励界面
function QueenWorldCupJoinView:getRewardDataAndOpenView()
	-- local rewardDesTab = {"623414", "623415", "623416"} -- 瓜分奖励描述
	for i = 1, #(self.m_rewardIdTab or {}) do
		local left = self.m_rewardIdTab[i].left
		local right = self.m_rewardIdTab[i].right
		local titleStr = ""
		if left ~= right then
			titleStr = getLang("221119", tostring(left), tostring(right))
		else
			titleStr = getLang("221121", tostring(left))
		end
		self.m_rewardTab[#self.m_rewardTab + 1] = {type = 1000, label = titleStr}
		-- if i <= #rewardDesTab then
		-- 	self.m_rewardTab[#self.m_rewardTab + 1] = {type = 1000, label = getLang(rewardDesTab[i])}
		-- end
		local rwd = GlobalData:call("getCachedRewardData", self.m_rewardIdTab[i].rewardId)
		local rwdData = arrayToLuaTable(rwd)
		for _, v in pairs(rwdData) do
			self.m_rewardTab[#self.m_rewardTab + 1] = v
		end
	end

	local view = Drequire("game.equipment.EquipRank.EquipmentRewardView"):create(self.m_rewardTab, 0, getLang("350245"), getLang("195025"))
	PopupViewController:call("addPopupView", view)
end

return QueenWorldCupJoinView