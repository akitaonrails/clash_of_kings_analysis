--[[
	先祖战场入口界面
	2018.6.27	Awen
]]

local AncestralTrialView = class("AncestralTrialView", function()
    return cc.Layer:create()
end)
AncestralTrialView.__index = AncestralTrialView

------------------------------------------ AncestralTrialView：主界面 Start --------------------------------------------
function AncestralTrialView.create()
	local view = AncestralTrialView.new()
	Drequire("game.Battlefield.AncestralTrialView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function AncestralTrialView:initView()
	Dprint("AncestralTrialView:initView")
	
	registerScriptObserver(self, self.refresh, 'AncestralTrialView:refresh')

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_boxButton, getLang('3200004'))		--3200004=查看奖励
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_recordButton, getLang('3200005'))	--3200005=战绩
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnShop, getLang('9441976'))		--杀戮商店
	local sf = CCLoadSprite:call("getSF", "NeutralShop.png")
    if sf then
        self.ui.m_sprShopIcon:setSpriteFrame(sf)
    end
    local war_trial_shop = CCCommonUtilsForLua:isFunOpenByKey("war_trial_shop")
    self.ui.m_btnShop:setEnabled(war_trial_shop)
    self.ui.m_btnShop2:setEnabled(war_trial_shop)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprShopIcon, not war_trial_shop)

	self.ui.m_titleLabel1:setString(getLang('3200002'))	--3200002=战斗信息
	self.ui.m_titleLabel2:setString(getLang('3200003'))	--3200003=战斗准备
	self.ui.m_desLabel:setString(getLang('3200007'))	--3200007=所有参战领主均在相同条件下参与混战，无需消耗兵力，和来自其他王国的领主一决胜负

	local _banner = CCLoadSprite:createSprite('ancestralTrial_ad.png')
	if _banner then
		self.ui.m_picNode:addChild(_banner)		
	end

	if isAndroid() then
		self.ui.m_btnVideo:setVisible(CCCommonUtilsForLua:isFunOpenByKey("video_help_Andriod"))
	elseif isIOS() then 
		self.ui.m_btnVideo:setVisible(CCCommonUtilsForLua:isFunOpenByKey("video_help_iOS"))
	else
		self.ui.m_btnVideo:setVisible(false)
	end
	self:refresh()
	--战绩分享开关
	if CCCommonUtilsForLua:isFunOpenByKey("war_trial_share") then
		self.ui.m_shareBtn:setVisible(true)
	end
	return true
end

function AncestralTrialView:refresh(  )
	-- 平均排名
	self.ui.m_mesLabel:setString(getLang('3200006', BattlefieldController.getInstance().v_ancestralAvgRank))	--3200006=平均排名：第{0}名

	self.ui.m_goButton:setEnabled(false)
	local _time = BattlefieldController.getInstance().v_ancestralTime - GlobalData:call("getTimeStamp")
	local _state = BattlefieldController.getInstance().v_ancestralState
	if _state == 1 then 		-- 1:Ready未开始倒计时
		self.ui.m_noLabel:setString(getLang('3200008'))		--3200008=当前无法匹配
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang('3200010'))	--3200010=申请匹配
	elseif _state == 2 then 	-- 2:Apply匹配申请
		self.ui.m_noLabel:setString(getLang('3200052'))		--3200052=可以申请匹配了
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang('3200010'))	--3200010=申请匹配
		self.ui.m_goButton:setEnabled(true)
	elseif _state == 3 then 	-- 3:ApplySuc匹配申请成功
		-- 因为此时后端无法返回具体人数，这时由前端模拟
		if _time > 240 then
			self.v_ancestralCurPerson = math.random(1,5)
		elseif _time > 180 then
			self.v_ancestralCurPerson = math.random(5,10)
		elseif _time > 120 then
			self.v_ancestralCurPerson = math.random(10,12)
		elseif _time > 60 then
			self.v_ancestralCurPerson = math.random(15,18)
		else
			self.v_ancestralCurPerson = math.random(18,19)
		end

		self.ui.m_noLabel:setString(getLang('3200036',		--3200036={0}名/{1}名已申请
			self.v_ancestralCurPerson, BattlefieldController.getInstance().v_ancestralTotalPerson))
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, getLang('3200038'))	--3200038=申请成功
	elseif _state == 4 then		-- 4:Confirm
		_time = 0
		self.ui.m_timeLabel:setString(getLang('3200037', CC_SECTOA(_time)))	--3200037={0}后申请结束
		self.ui.m_noLabel:setString(getLang('3200036',		--3200036={0}名/{1}名已申请
			BattlefieldController.getInstance().v_ancestralTotalPerson, 
			BattlefieldController.getInstance().v_ancestralTotalPerson))
	end

	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
	Dprint('AncestralTrialView:refresh ',_time,_state)
	if _time > 0 then
		if _state==1 then 		-- 1:Ready未开始倒计时
			self.ui.m_timeLabel:setString(getLang('3200009', CC_SECTOA(_time)))	--3200009={0}后可匹配
		elseif _state == 2 or _state == 3 then 	-- 2:Apply 匹配申请	3:ApplySuc
			self.ui.m_timeLabel:setString(getLang('3200037', CC_SECTOA(_time)))	--3200037={0}后申请结束
		end
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
	else
		self:update()
	end
end

-- 刷新已申请人数
function AncestralTrialView:refreshPersonNum(  )
	local _cur = tonumber(self.v_ancestralCurPerson) or 0
	local _total = tonumber(BattlefieldController.getInstance().v_ancestralTotalPerson) or 0
	if _cur > _total then
		self.v_ancestralCurPerson = BattlefieldController.getInstance().v_ancestralTotalPerson
	end
	self.ui.m_noLabel:setString(getLang('3200036',		--3200036={0}名/{1}名已申请
			self.v_ancestralCurPerson, BattlefieldController.getInstance().v_ancestralTotalPerson))
end

function AncestralTrialView:update(  )
	local _state = BattlefieldController.getInstance().v_ancestralState
	local _time = BattlefieldController.getInstance().v_ancestralTime - GlobalData:call("getTimeStamp")
	Dprint('AncestralTrialView:update',_state, _time)
	_time = _time - 1
	if _time > 0 then
		if _state==1 then 	-- 1:Ready	准备阶段，倒计时结束后可申请匹配
			self.ui.m_timeLabel:setString(getLang('3200009', CC_SECTOA(_time)))	--3200009={0}后可匹配
		elseif _state == 2 or _state == 3 then 	-- 2:Apply 匹配申请	3:ApplySuc
			self.ui.m_timeLabel:setString(getLang('3200037', CC_SECTOA(_time)))	--3200037={0}后申请结束
			
			-- 前端假数据模拟申请人数
			if _state == 3 then 	--3:ApplySuc
				if _time < 10 then
					if (self.v_ancestralCurPerson < BattlefieldController.getInstance().v_ancestralTotalPerson - 1)  then
						self.v_ancestralCurPerson = self.v_ancestralCurPerson + 1
					end
				elseif (self.v_ancestralCurPerson < BattlefieldController.getInstance().v_ancestralTotalPerson - 5) then
					local _mul = math.ceil(_time / 60)
					if math.random(10 * _mul) < 6  then
						self.v_ancestralCurPerson = self.v_ancestralCurPerson + 1
					end
				end
				self:refreshPersonNum()
			end
		end
	else
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
		Dprint('AncestralTrialView:update-2',_time,_state)
		-- 倒计时结束后重新请求数据，核对状态
		if _state == 1 or _state == 2 then 	--1:Ready	2:Apply		3:ApplySuc
			BattlefieldController.getInstance():reqInfo()
		end
	end
end

function AncestralTrialView:openShareView(dict)
	--数据解析，选择最近的一次战绩
	dump("hxq AncestralTrialView:openShareView")
	local _data = dictToLuaTable(dict)
	if self.onClickShareBtn and _data and _data.params then
		_data = _data.params
		if _data.history and #_data.history > 0 then

			table.sort(_data.history, function(a, b)
				local _timeA = tonumber(a.endTime) or 0
				local _timeB = tonumber(b.endTime) or 0
				return _timeA > _timeB
			end)

			--只取最近一次的战绩
			local last_endTime = _data.history[1].endTime
			local rank = _data.history[1].rank
			local killnum = _data.history[1].killnum
			dump(last_endTime,"hxq last_endTime is")
			local view = Drequire('game.Battlefield.AncestralTrialResultShareView').create(rank, killnum, last_endTime)
			PopupViewController:addPopupView(view)
		else
			--还没有战绩 3200098
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("3200098")) 
		end		
	end
end

function AncestralTrialView:onEnter()
	Dprint('AncestralTrialView:onEnter')
	registerScriptObserver(self, self.refresh, 'AncestralTrialView:refresh')
	registerScriptObserver(self, self.openShareView, 'AncestralTrialView:showShareBtn')
end

function AncestralTrialView:onExit(  )
	Dprint('AncestralTrialView:onExit')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
	unregisterScriptObserver(self, 'AncestralTrialView:refresh')
	unregisterScriptObserver(self, 'AncestralTrialView:showShareBtn')
end

-- 点击帮助说明
function AncestralTrialView:onHelpButtonClick(  )
	local AncestralTrialHelpView = Drequire('game.Battlefield.AncestralTrialHelpView')
    local view = AncestralTrialHelpView.create(Battlefield.Ancestral, POS_ANCESTRAL_HELP)
	PopupViewController:addPopupView(view)
end

-- 点击视频
function AncestralTrialView:onClickBtnVideo()
	Dprint("AncestralTrialView:onClickBtnVideo")
	local AncestralTrialHelpView = Drequire('game.Battlefield.AncestralTrialHelpView')
    local view = AncestralTrialHelpView.create(Battlefield.Ancestral, POS_ANCESTRAL_VIDEO)
	PopupViewController:addPopupView(view)
end

-- 点击奖励
function AncestralTrialView:onBoxButtonClick(  )
	local view = Drequire('game.Battlefield.AncestralTrialRewardView').create(Battlefield.Ancestral)
	PopupViewController:addPopupView(view)
end

-- 点击战绩
function AncestralTrialView:onRecordButtonClick(  )
	local view = Drequire('game.Battlefield.AncestralTrialRecordView').create()
	self.onClickShareBtn = false
	PopupViewController:addPopupView(view)
end

-- 点击匹配
function AncestralTrialView:onGoButtonClick(  )
	if BattlefieldController.getInstance().v_ancestralState == 2 then
		BattlefieldController.getInstance():reqAncestralApply()
	end
end

--商店
function AncestralTrialView:onShopButtonClick(  )
	local view = Drequire("game.shop.AllStoreView"):create()
	if view then 
		view:setCurrentPage("26")
		PopupViewController:addPopupInView(view)
	end
end


--点击分享
function AncestralTrialView:onShareBtnClick()
	--最近一次的数据排名
	self.onClickShareBtn = true
	BattlefieldController.getInstance():reqAncestralRecord( )
end



return AncestralTrialView