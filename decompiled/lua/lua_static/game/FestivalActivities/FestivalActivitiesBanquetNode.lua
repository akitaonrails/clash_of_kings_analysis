local FestivalActivitiesBanquetNode = class("FestivalActivitiesBanquetNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesBanquetNode_ui"

-- ActvityId: 57434
-- Type: 41

function FestivalActivitiesBanquetNode:create(actId, ccb_ui)
	CCLoadSprite:call("loadDynamicResourceByName", "face_banquet_activity")
	CCLoadSprite:call("loadDynamicResourceByName", "autumn_banquet_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	CCLoadSprite:call("doResourceByCommonIndex", 1, true)
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)
	
	local node = FestivalActivitiesBanquetNode.new(actId, ccb_ui)
	if node:initNode() then
		return node
	end
end

function FestivalActivitiesBanquetNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
end

function FestivalActivitiesBanquetNode:initNode()
	self.ctl = require("game.FestivalActivities.FestivalActivitiesBanquetController"):getInstance()

	registerNodeEventHandler(self)

	 self.help = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"desc_info")
	self.ui.m_btnInfo:setVisible(help ~= "")
    local bgSF = CCLoadSprite:call("getSF","banquet_bg.png")
    
	local bg = nil
	if  bgSF then		 
		bg = cc.Sprite:createWithSpriteFrame(bgSF)
	else 
		bg = CCLoadSprite:createSprite("banquet_bg.png")
		bg:setScale(0.6)
	end
	self.ui.m_bgNode:removeAllChildren()
	self.ui.m_bgNode:addChild(bg)


	Dprint("FestivalActivitiesBanquetNode:initNode", self.actId)

	self.EvtTimerCtl = XEvtTimer:bindNode(self)
	self.EvtTimerCtl:on(
		"FestivalActivitiesBanquetController.cmd.data",
		function()
			self:refreshView()
		end
	)

	self.EvtTimerCtl:on(
		"FestivalActivitiesBanquetController.cmd.start",
		function()
			self.ctl:doReqData()
		end
	)

	self.EvtTimerCtl:on(
		"FestivalActivitiesBanquetController.cmd.join",
		function()
			self.ctl:doReqData()
		end
	)

	self.EvtTimerCtl:on(
		"FestivalActivitiesBanquetController.cmd.lock",
		function()
			self.ctl:doReqData()
		end
	)

	--local aniObj = Drequire("game.avatar.AvatarFaceShowView").new("autumn_banquet_face_lazhu")
	-- local aniObj = AvatarController:getInstance():createNodeByAvatarConfig("autumn_banquet_face_lazhu")
	--self.ui.m_candleAniNode:addChild(aniObj)
	--self.ui.m_candleAniNode:setPosition(ccp(174, 142))
	-- self.ui.m_gotoBtn:setEnabled(false)

	-- self.delayTimer1 = self.EvtTimerCtl:delayTimer(0.2, function()

	-- end)
	self.ctl:doReqData()

	self.ui.m_prepareNode:setVisible(false)
	self.ui.m_banquetNode:setVisible(false)

	-- self.ui.m_gotoBtn:setVisible(false)
	self.ui.m_statusLabel:setVisible(false)
	self.ui.m_buffDescNode:setVisible(false)

	self.ui.m_normalStateNode:setVisible(false)
	self.ui.m_waitForStartNode:setVisible(false)

	local function buffTouchHandle(evt, x, y)
		if self.ui.m_banquetNode:isVisible() == true then
			if evt == "began" then
				if touchInside(self.ui.m_buffTouchNode, x, y) then
					self.ui.m_buffDescNode:setVisible(true)
					return true
				else
					self.ui.m_buffDescNode:setVisible(false)
				end
			elseif evt == "moved" then
				if touchInside(self.ui.m_buffTouchNode, x, y) then
					self.ui.m_buffDescNode:setVisible(true)
				else
					self.ui.m_buffDescNode:setVisible(false)
				end
			else
				self.ui.m_buffDescNode:setVisible(false)
			end
		else
			return false
		end
	end
	self.ui.m_buffTouchNode:registerScriptTouchHandler(buffTouchHandle)
	self.ui.m_buffTouchNode:setTouchEnabled(true)
	self.ui.m_buffTouchNode:setSwallowsTouches(false)



	return true
end

function FestivalActivitiesBanquetNode:onCleanup()
	Dprint("FestivalActivitiesBanquetNode:onCleanup")
	self.EvtTimerCtl:off("FestivalActivitiesBanquetController.cmd.data")

	self.EvtTimerCtl:off("FestivalActivitiesBanquetController.cmd.start")

	self.EvtTimerCtl:off("FestivalActivitiesBanquetController.cmd.join")

	self.EvtTimerCtl:off("FestivalActivitiesBanquetController.cmd.lock")

	if self.timer1 then
		self.EvtTimerCtl:cancelTimer(self.timer1)
		self.timer1 = nil
	end


    if self.entry1 then
	    self:getScheduler():unscheduleScriptEntry(self.entry1)
	     self.entry1 = nil
	 end

	-- if self.delayTimer1 then
	-- 	self.EvtTimerCtl:cancelTimer(self.delayTimer1)
	-- 	self.delayTimer1 = nil
	-- end
end

function FestivalActivitiesBanquetNode:refreshView()
	local banquetState = self.ctl:getBanquetState()
	local joinState = self.ctl:getJoinState()
	if not banquetState then
		return
	end
	-- self.ui.m_gotoBtn:setEnabled(true)

	self.ui.m_prepareNode:setVisible(false)
	self.ui.m_banquetNode:setVisible(false)
	if banquetState == 1 or banquetState == 3 then
		self.ui.m_banquetNode:setVisible(true)
		self:refreshProgress()
		self:refreshBuff()
		self:refreshUser()
	elseif banquetState == 0 or banquetState == 2 then
		self.ui.m_prepareNode:setVisible(true)
		self:refreshOptions()
		self.lastProgress = nil
	end

	self.ui.m_normalStateNode:setVisible(true)
	self.ui.m_waitForStartNode:setVisible(false)
	self.ui.m_statusLabel:setVisible(true)
	self.ui.m_gotoBtn:setEnabled(true)
	if banquetState == 0 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("681047"))
		self.ui.m_statusLabel:setVisible(false)
	elseif banquetState == 1 then
		if joinState == 1 then
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650500"))
		else
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("101464"))
		end
		self.ui.m_gotoBtn:setEnabled(false)
	elseif banquetState == 2 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("681047"))
		self.ui.m_gotoBtn:setEnabled(false)
	elseif banquetState == 3 then
		if self.ctl:isSelfMaster() then
			self.ui.m_waitForStartNode:setVisible(true)
			self.ui.m_normalStateNode:setVisible(false)

			CCCommonUtilsForLua:setButtonTitle(self.ui.m_inviteBtn, getLang("681050"))
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_startBtn, getLang("681052"))
		else
			if joinState == 1 then
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650500"))
				self.ui.m_gotoBtn:setEnabled(false)
			else
				CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("650472"))
				self.ui.m_gotoBtn:setEnabled(true)
			end
		end
	end

	if self.timer1 then
		self.EvtTimerCtl:cancelTimer(self.timer1)
		self.timer1 = nil
	end
	if banquetState == 1 or banquetState == 2 or banquetState == 3 then
		self.timer1 =
			self.EvtTimerCtl:createCounterTimer(
			self.ctl:getTimeEndOfStateAt(),
			function(last)
				if last < 0 then
					if self.timer1 then
						self.EvtTimerCtl:cancelTimer(self.timer1)
						self.timer1 = nil
					end
					self.ui.m_statusLabel:setString("")
					self.ui.m_autoStartTimerLabel:setString("")
					self.ctl:doReqData()
				else
					if banquetState == 3 and self.ctl:isSelfMaster() then
						self.ui.m_autoStartTimerLabel:setString(getLang("681053", format_time(last)))
					else
						if banquetState == 1 then
							self.ui.m_statusLabel:setString(getLang("681054", format_time(last)))
						elseif banquetState == 2 then
							self.ui.m_statusLabel:setString(getLang("681055", format_time(last)))
						elseif banquetState == 3 then
							self.ui.m_statusLabel:setString(getLang("681053", format_time(last)))
						end
					end
				end
			end
		)
	end

	local resHas = self.ctl:getResHasCount() or 0
	local resLimit = self.ctl:getResLimitCount() or 0
	self.ui.m_resCountLabel:setString(getLang("650463", resHas, resLimit))

	--邀请相关
     self.ui.m_inviteBtn:setEnabled(true)
     if self.ctl.inviteEndtime > 0 and self.ctl.inviteEndtime > getTimeStamp() then
     	self.ui.m_inviteBtn:setEnabled(false)

		 if self.entry1 then
		    self:getScheduler():unscheduleScriptEntry(self.entry1)
		     self.entry1 = nil
		 end

     	
		 self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		 self:onUpdateInviteTime(dt)
		       end, 1, false))
	     self:onUpdateInviteTime(0)

     end



	
end
function FestivalActivitiesBanquetNode:onUpdateInviteTime(dt) 
	-- body
	local time = self.ctl.inviteEndtime - getTimeStamp() - dt
	if time > 0 then
           self.ui.m_lbInviteTime:setString(CC_SECTOA( time))
	else
		 self.ui.m_lbInviteTime:setString("")
		 self.ui.m_inviteBtn:setEnabled(true)
		 self:getScheduler():unscheduleScriptEntry(self.entry1)
	     self.entry1 = nil
	end


end

function FestivalActivitiesBanquetNode:refreshOptions()
	local optionIndex = self.ctl:getMyChoice()

	local optionsText = {"A", "B", "C", "D"}
	for i = 1, 4 do
		local option = self.ctl:getOptionByIndex(i)
		if option then
			if i == optionIndex then
				self.ui["m_unselNode" .. i]:setPositionY(16)
				self.ui["m_optionBg" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "banquet_touch.png"))
				self.ui["m_optionBrick" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "banquet_option_selected.png"))
			else
				self.ui["m_unselNode" .. i]:setPositionY(0)
				self.ui["m_optionBg" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "banquet_normal.png"))
				self.ui["m_optionBrick" .. i]:setSpriteFrame(CCLoadSprite:call("loadResource", "banquet_option_normal.png"))
			end
			self.ui["m_planUnselLabel" .. i]:setString(optionsText[i])
			self.ui["m_buffLabel" .. i]:setString(getLang(self.ctl:getBuffText(i)))
			self.ui["m_costLabel" .. i]:setString(getLang("650470", option.cost))
		end
	end
end

function FestivalActivitiesBanquetNode:refreshProgress()
	local progress = self.ctl:getPopularNum()

	if progress == self.lastProgress then
		return
	end
	self.lastProgress = progress

	self.ui.m_popularLabel:setString(getLang("650471", progress))

	local arr = self.ctl:getProgressGroup()
	local rewardArr = {}
	for _, v in pairs(arr or {}) do
		if v then
			local one = {
				target = tonumber(v.progress),
				gained = false,
				reward = v.rewardId,
				dontGetRewardButShow = true
			}
			table.insert(rewardArr, one)
		end
	end
	table.sort(
		rewardArr,
		function(a, b)
			return a.target < b.target
		end
	)

	local view = createACommonProgressView(rewardArr, progress, nil, 500)
	if view then
		self.ui.m_progressNode:removeAllChildren()
		self.ui.m_progressNode:addChild(view)
	end
end

function FestivalActivitiesBanquetNode:refreshBuff()
	if not self.ctl:getCurBuffIndex() then
		return
	end
	local buffSpf = self.ctl:getBuffIcon(self.ctl:getCurBuffIndex())
	local buffTextId = self.ctl:getBuffText(self.ctl:getCurBuffIndex())
	local buffValue = self.ctl:getBuffValue(self.ctl:getCurBuffIndex()) or "0"

	if buffSpf then
		self.ui.m_buffIconSp:setSpriteFrame(CCLoadSprite:call("loadResource", buffSpf))
	end
	CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_buffIconSp, 40, true)
	buffValue = "" .. (buffValue) .. "%"
	self.ui.m_buffNameLabel:setString(getLang(buffTextId))
	self.ui.m_buffValueLabel:setString(buffValue)

	self.ui.m_buffDescLabel:setString(getLang("650473", buffValue))
end

function FestivalActivitiesBanquetNode:refreshUser()
	local master = self.ctl:getMasterUser()
	if master then
		-- self.ui.m_masterPicNode
		local node = Drequire("game.FestivalActivities.FestivalActivitiesUserHeadCell"):create()
		node:refreshCell(master)
		self.ui.m_masterPicNode:removeAllChildren()
		self.ui.m_masterPicNode:addChild(node)
	end
	local guests = self.ctl:getGuestsUser()

	if guests and #guests > 0 then
		self.ui:setTableViewDataSource("m_userListView", guests)
	end
end

function FestivalActivitiesBanquetNode:onSelBtn1Click()
	self:doChoice(1)
end

function FestivalActivitiesBanquetNode:onSelBtn2Click()
	self:doChoice(2)
end

function FestivalActivitiesBanquetNode:onSelBtn3Click()
	self:doChoice(3)
end

function FestivalActivitiesBanquetNode:onSelBtn4Click()
	self:doChoice(4)
end

function FestivalActivitiesBanquetNode:doChoice(idx)
	if self.ctl:getMyChoice() ~= idx then
		self.ctl:setMyChoice(idx)
		self:refreshOptions()
	end
end

function FestivalActivitiesBanquetNode:onClickGoto()
	local banquetState = self.ctl:getBanquetState()
	local joinState = self.ctl:getJoinState()
	if banquetState == 0 then
		if self:checkCanStartBanquet() then
			self.ctl:doReqStartBanquet()
		end
	elseif banquetState == 3 then
		if joinState == 0 then
			if self.ctl:getMyAllianceStatus() ~= 0 then
				self.ctl:doReqJoinBanquet()
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("105323"))
			end
		end
	end
end

function FestivalActivitiesBanquetNode:onClickBtnInfo()
	
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.help))
	if view then
		PopupViewController:addPopupView(view)
	end
end

function FestivalActivitiesBanquetNode:onClickRuleBtn()
	-- local actId = "57405"
	local actId = self.ctl:getActivityId()
	local view = Drequire('game.CommonPopup.RankActComponent.RankActDetailView').create(actId, getLang("681057"), function(cell)
		if cell then
			return true
		end
		return false
	end)
	PopupViewController:addPopupView(view)
end

function FestivalActivitiesBanquetNode:onClickInvite()

	
    self.ui.m_inviteBtn:setEnabled(false)
	self.ctl:reqInvite()
end

function FestivalActivitiesBanquetNode:onClickStartBanquet()
	---正式开宴会添加限制
	 local startNumLimit = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.ctl:getActivityId(), "para5")
	 startNumLimit = startNumLimit == "" and 0 or tonumber(startNumLimit)
	 dump(startNumLimit,"startNumLimit-----")
	 ---联盟人数
	 local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local allianceInfo = playerInfo:getProperty("allianceInfo")
    local allianceNum = allianceInfo:getProperty("currentNum")
	 if allianceNum == 1 or  self.ctl:getPopularNum() < startNumLimit then
	 	 YesNoDialog2(getLang("681493"),getLang("681495",startNumLimit))
	 	 return
	 end
	self.ctl:doReqLockBanquet()
end

function FestivalActivitiesBanquetNode:checkCanStartBanquet()
	if not self.ctl:getMyChoice() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("681063"))
	elseif self.ctl:getMyAllianceStatus() == 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("650483"))
	elseif self.ctl:getMyAllianceStatus() == 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("650483"))
	else
		local option = self.ctl:getOptionByIndex(self.ctl:getMyChoice())
		if not option then
			return false
		end
		if self.ctl:getResHasCount() < tonumber(option.cost or 0) then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("650482"))
		else
			return true
		end
	end
	return false
end


return FestivalActivitiesBanquetNode
