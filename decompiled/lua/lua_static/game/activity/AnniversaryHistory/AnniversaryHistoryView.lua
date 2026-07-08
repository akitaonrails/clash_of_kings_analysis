
local AnniversaryHistoryView = class("AnniversaryHistoryView", 
function()
	return PopupBaseView:create()
end)
AnniversaryHistoryView.__index = AnniversaryHistoryView

-- ActvityId: 57422
-- Type: 35

function AnniversaryHistoryView:create(actId)
	local view = AnniversaryHistoryView.new()
	CCLoadSprite:call('loadDynamicResourceByName', 'AnniversaryRecord_face')
	Drequire("game.activity.AnniversaryHistory.AnniversaryHistoryView_ui"):create(view, 1)
	
	if view:initView(actId) == false then
		return nil
	end
	return view
end

function AnniversaryHistoryView:initView(actId)
	Dprint("AnniversaryHistoryView:initView")

	self.ctl = Drequire("game.activity.AnniversaryHistory.AnniversaryHistoryController").new(actId)
	self.ctl:loadConfig()

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("180189"))
	self.ui.m_rewardMaskLabel:setString(getLang("4249602"))
	self.ui.m_rewardFrame:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))

	registerNodeEventHandler(self)

	XEvtTimer:on("AnniversaryHistoryView.refreshView", function(data)
		self:refreshView(data)
	end)

	self.ctl:requestGetShareData()
	return true
end

function AnniversaryHistoryView:onCleanup()
	Dprint("AnniversaryHistoryView:onCleanup")
	XEvtTimer:off("AnniversaryHistoryView.refreshView")
	if self.shareTimer then
		XEvtTimer:cancelTimer(self.shareTimer)
	end
	if self.shareEndTimer then
		XEvtTimer:cancelTimer(self.shareEndTimer)
	end
	if self.rwdCancelable1 then
		self.rwdCancelable1()
		self.rwdCancelable1 = nil
	end
end

function AnniversaryHistoryView:refreshView(data)
	self:refreshShareView()
	self:refreshDayView()
end

function AnniversaryHistoryView:refreshDayView()
	if self.historyCentralRecordView then
		self.ui.m_listNode:removeChild(self.historyCentralRecordView)
	end

	local params = self.ctl:getHistoryRecordParams()
	if params then
		params.viewSize = self.ui.m_listNode:getContentSize()
	
		local view = Drequire("game.activity.AnniversaryHistory.AnniversaryHistoryCentralRecordView"):create(params)
		self.ui.m_listNode:addChild(view)
		self.historyCentralRecordView = view
	end
end

function AnniversaryHistoryView:refreshShareView()
	if self.ctl:getShareState() == 1 then
		-- self.ui.m_shareBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("180191"))
	else
		-- self.ui.m_shareBtn:setEnabled(true)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_shareBtn, getLang("180189"))
	end

	if self.rwdCancelable1 then
		self.rwdCancelable1()
		self.rwdCancelable1 = nil
	end

	local shareEndAt = self.ctl:getShareEndAt()
	if self.ctl:getShareState() == 0 and shareEndAt then
		if self.shareTimer then
			XEvtTimer:cancelTimer(self.shareTimer)
		end
		self.shareTimer = XEvtTimer:intervalTimer(0.5, function(dt)
			local now = getTimeStamp()
			local leftTime = shareEndAt - now
			if leftTime > 0 then
				self.ui.m_timeLbl:setString(getLang("4249505", CC_SECTOA(leftTime)))
			else
				self.ui.m_timeLbl:setString("")
			end
		end)
	else
		self.ui.m_timeLbl:setString("")
	end

	self.rwdCancelable1 = XEvtTimer:getRewardById(self.ctl:getShareRewardId(), function(rwdData)
		self.rwdCancelable1 = nil
		self.ui:setTableViewDataSource("m_listTableView", rwdData)
	end)
end

function AnniversaryHistoryView:onClickClose()
	PopupViewController:call("removePopupView", self)
end

function AnniversaryHistoryView:onClickShare()
	local shareId = self.ctl:getShareId()
	
	local controller = self.ctl
	local function callback(tblData)
		if self.shareEndTimer then
			XEvtTimer:cancelTimer(self.shareEndTimer)
			self.shareEndTimer = nil
		end
		local tryCount = 0
		local bInterupt = false
		self.shareEndTimer = XEvtTimer:intervalTimer(0.5, function()
			if controller:getShareState() == 0 then
				tryCount = tryCount + 1
				controller:requestDoShare(function(data)
					if self.shareEndTimer then
						XEvtTimer:cancelTimer(self.shareEndTimer)
						self.shareEndTimer = nil
					end

					controller:setShareSuccess()
					if self.refreshShareView then
						self:refreshShareView()
					end
					createTableFlyReward(data.awards)

					local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
					local now = getTimeStamp()
					local mainCityLv = FunBuildController:call("getMainCityLv")
					
				end)
			else
				bInterupt = true
				-- LuaController:flyHint("", "", getLang("110251"))
			end

			if bInterupt or tryCount > 3 then
				if self.shareEndTimer then
					XEvtTimer:cancelTimer(self.shareEndTimer)
					self.shareEndTimer = nil
				end
			end
		end)
	end

	local view = Drequire("game.CommonPopup.CommonShareView"):create(1, shareId, nil, callback, "FestivalActivities_" .. self.ctl:getActId())
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)	
	else
		callback()
	end
end

function AnniversaryHistoryView:onNavigatorLeft()
	if self.historyCentralRecordView then
		self.historyCentralRecordView:onTurnLeft()
	end
end

function AnniversaryHistoryView:onNavigatorRight()
	if self.historyCentralRecordView then
		self.historyCentralRecordView:onTurnRight()
	end
end

return AnniversaryHistoryView