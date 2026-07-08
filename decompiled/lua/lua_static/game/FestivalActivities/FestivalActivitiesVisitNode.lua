local FestivalActivitiesVisitNode = class("FestivalActivitiesVisitNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesVisitNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesVisitNode_v2_ui"
end
function FestivalActivitiesVisitNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:updateUI()
	self:reqData()
end

function FestivalActivitiesVisitNode:create(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "halloween_candy1_face")
	local node = FestivalActivitiesVisitNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesVisitNode:initNode( )
	dump("override me")
	return true
end

function FestivalActivitiesVisitNode:initBase()
	self.visitCtl = require("game.FestivalActivities.FestivalActivitiesVisitController").getInstance()
	self.rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
	self:changeMonsterInfo()
	self.ui.m_descLabel:setString(getLang("4249830"))
	self.desc_info = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
	self.share_dialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
	self:setReward(self.rewardId)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("108525"))
end

function FestivalActivitiesVisitNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
	local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	bg:setScale(0.85)
	if self.bgPic and self.bgPic ~= "" then
		local frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if frame then
			bg:setScale(1)
			bg:setSpriteFrame(frame)
		end
	end
	self.ui.m_bgNode:addChild(bg)
end

--切分页显示出来的回调
function FestivalActivitiesVisitNode:showFunc()
	-- dump("override me")
end

function FestivalActivitiesVisitNode:onEnter()	
	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:updateUI()
		end
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesVisitNode:onEnterFrame(dt)
	self.m_leftTime = self.m_leftTime or 0
	self.m_leftTime = self.m_leftTime - dt
	if self.m_leftTime < 0 then
		self.m_leftTime = 60
		self:reqData()
	end

	local data = self.visitCtl:getData(self.actId)
	if data then
		self.ui.m_countdownLabel:setVisible(true)
		if data.hasTarget then
			local point = WorldController:call('getPointByIndex', data.positionIndex)
			local dialog = "4249829"
			if self.tipsDialogs and #self.tipsDialogs >= 2 and self.tipsDialogs[2] ~= ""  then
				dialog = self.tipsDialogs[2]
			end
			self.ui.m_countdownLabel:setString(getLang(dialog, "(" .. point.x .. "," .. point.y .. ")", CC_SECTOA(self.m_leftTime)))
		else
			local dialog = "4249828"
			if self.tipsDialogs and #self.tipsDialogs >= 1 and self.tipsDialogs[1] ~= "" then
				dialog = self.tipsDialogs[1]
			end
			self.ui.m_countdownLabel:setString(getLang(dialog, CC_SECTOA(self.m_leftTime)))
		end
		--分享倒计时刷新
		if nil ~= data.nextShareTime then
			local lessTime =  data.nextShareTime - getTimeStamp()
			if lessTime >= 0 then
				self.inShareTimeCD = true
				self.ui.m_shareBtnLabel:setString(CC_SECTOA(lessTime))
			elseif self.inShareTimeCD then
				self:reqData()
				self.inShareTimeCD = false
			end
		end
	else
		self.ui.m_countdownLabel:setVisible(false)
	end
end

function FestivalActivitiesVisitNode:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
end

function FestivalActivitiesVisitNode:updateUI()
	self.ui.m_gotoBtn:setEnabled(false)
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end

	local data = self.visitCtl:getData(self.actId)
	if data then
	
		self:changeMonsterInfo(data.monsterId)
		if data.hasTarget then
			self.ui.m_gotoBtn:setEnabled(true)
		end
		self.m_leftTime = data.refreshTime
		if data.hasTarget and data.nextShareTime then	
			local btnSF		
			--当前可分享
			if getTimeStamp() > data.nextShareTime then
				self.ui.m_shareBtn:setEnabled(true)
				self.ui.m_shareBtnLabel:setString(getLang("151340"))
				btnSF = CCLoadSprite:call("getSF", "BTN_huanganniu.png")						
			--分享刷新倒计时
			else						
				self.ui.m_shareBtn:setEnabled(false)
				-- self.ui.m_shareBtnLabel:setString(CC_SECTOA(data.nextShareTime - getTimeStamp()))
				btnSF = CCLoadSprite:call("getSF", "BTN_huianniu.png")
			end
			if btnSF then
				self.ui.m_shareBtnSprite:setSpriteFrame(btnSF)
			end
		else
			--不需要分享
			self.ui.m_shareBtn:setVisible(false)
		end
	else
		self.m_leftTime = 60
	end
	self:onEnterFrame(0)
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:onEnterFrame(dt)
	end, 1, false))
end

function FestivalActivitiesVisitNode:reqData()
	self.visitCtl:reqData(self.actId)
end

function FestivalActivitiesVisitNode:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		local data = self.visitCtl:getData(self.actId)			
		--稀有道具加特效标志
		if data and next(data.rareItems) then
			for k,v in pairs (data.rareItems) do
				for index,item in pairs(rewardData) do					
					if v == item.value.id then
						item.showParticle = true
					end
				end				
			end
		end
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FestivalActivitiesVisitNode:onClickGoto()
	local data = self.visitCtl:getData(self.actId)
	data.hasTarget = true
	--print("data.hasTarget",data.positionIndex)
	if data and data.hasTarget then
		PopupViewController:call("forceClearAll", true)
		if SceneController:call("getCurrentSceneId") == 11 then
			local point = WorldController:call("getPointByIndex", data.positionIndex)
			WorldMapView:call("gotoTilePoint", point)
			WorldMapView:call("openTilePanel", data.positionIndex)
		else
			SceneController:call("gotoScene", 11, false, true, data.positionIndex)
		end
	end
end

function FestivalActivitiesVisitNode:changeMonsterInfo(monsterId)
	local flag = true
	if monsterId and monsterId ~= "" then
		local monsterInfo = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
		local monsterInfoTbl = string.split(monsterInfo, "|")
		for i = 0, #(monsterInfoTbl or {}) do
			local monsterTbl = string.split(monsterInfoTbl[i], ";")
			if #(monsterTbl or {}) >= 4 and monsterTbl[1] == monsterId then
				flag = false
				self.bgPic = monsterTbl[2]
				self.tipsDialogs = {monsterTbl[3], monsterTbl[4]}
			end
		end
	end
	if flag then
		self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
		self.tipsDialogs = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc"), "|")
	end
	self:changeBg()
end

--点击提示按钮
function FestivalActivitiesVisitNode:onClickTipsBtn()
	local view = Drequire("commonView.commonTipsView"):create({text = getLang(self.desc_info)})
    PopupViewController:addPopupView(view)
end

--点击分享按钮联盟频道
function FestivalActivitiesVisitNode:onClickShareBtn()
	--跳转加入联盟
	if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
		return
	end
	--分享
	local data = self.visitCtl:getData(self.actId)
	if data and data.hasTarget then
		local point = WorldController:call("getPointByIndex", data.positionIndex)
		local param = {
			{
				type = 0,
				text = "(" .. point.x .. "," .. point.y .. ")",
				textColor = "0:0:255"
			},
		} 
		local chat = require("game.controller.ChatSharedController")
		chat.onSharedChatDialog(chat.ChannelMsgType.CHANNEL_TYPE_ALLIANCE, self.share_dialog, param, "festivalVisitType", tostring(data.positionIndex))
		--发送服务器记录时间
		self.visitCtl:sendShareMsg(self.actId)
		self.ui.m_shareBtn:setEnabled(false)
	end	
end

return FestivalActivitiesVisitNode