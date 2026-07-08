--[[
	先祖战场：结算
	2018.8.2	Awen	
]]

local AncestralTrialResultView = class("AncestralTrialResultView", function()
    return PopupBaseView:create()
end)
AncestralTrialResultView.__index = AncestralTrialResultView

local CustomUtility = Drequire("Editor.CustomUtility")

--------------------------------------------------------------------------
local SPINE_ARLAS = "sk_BattlefieldSpine_face.atlas"
-- rank：奖励排名
-- kill：击杀排名
-- count：剩余可领取奖励次数
function AncestralTrialResultView.create( rank,kill,count,alrank)
	local view = AncestralTrialResultView.new()
	Drequire("game.Battlefield.AncestralTrialResultView_ui"):create(view, 0)

	view:initView( rank,kill,count,alrank )
  	return view
end

function AncestralTrialResultView:initView( rank,kill,count,alrank )
	Dprint("AncestralTrialResultView:initView")
	
	self.v_rank = tonumber(rank) or 20
	self.v_kill = tonumber(kill) or 0
	self.v_count = tonumber(count) or 0

	self.ui.m_btn:setOpacity(0)
	self.ui.m_nodeReward1:setVisible(false)
	self.ui.m_nodeReward2:setVisible(false)
	self.ui.m_labelRank:setVisible(false)
	self.ui.m_labelRank:setString(getLang('165225', self.v_rank))		--165225=第{0}名
	self.ui.m_labelRemainCnt:setVisible(false)
	self.ui.m_labelRemainCnt:setString(getLang('3200123',self.v_count))	--3200123=剩余可领取奖励次数：{0}次
	self.ui.m_labelReward1:setString(getLang('3200028'))				--3200028=排名奖励
	-- if self.v_kill > 0 then
	-- 	self.ui.m_labelReward2:setString(getLang('3200029'))				--3200029=消灭奖励
	-- else
	-- 	self.ui.m_labelReward2:setString(getLang('3200084'))				--3200084=您未击败其他玩家，未获得击杀奖励
	-- end
	self.ui.m_labelReward2:setString(getLang('3200031'))

	if alrank then
		self.ui.m_teamListView:setTouchEnabled(false)
		self.ui:setTableViewDataSource("m_teamListView", alrank)
	end

	self.v_utils = cc.FileUtils:getInstance()
	local _dpath = self.v_utils:getWritablePath() .. "dresource/"
	local _json = _dpath .. "BattlefieldAnim/chneg_bai.json"
	local _atlas = _dpath .. SPINE_ARLAS
	if self.v_utils:isFileExist(_json) and self.v_utils:isFileExist(_atlas) then
		local _spineBg = IFSkeletonAnimation:call("create", _json, _atlas)
		if _spineBg then
			self.ui.m_nodeSpine:addChild(_spineBg)
			local _animName1 = (self.v_rank == 1 and "cg_chuxian" or "sb_chuxian")
			local _animName2 = (self.v_rank == 1 and "cg_xunhuan" or "sb_xuanhuan")
			_spineBg:setAnimation(0, _animName1, false)
			local function CallBack(event)
				Dprint("AncestralTrialResultView:initView anim complete ",event.animation)
				if event.animation == _animName1 then
					Dprint("AncestralTrialResultView:initView anim complete11 ")
					_spineBg:setAnimation(1, _animName2, true)
					self:spineFinish()
				end
			end
			_spineBg:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
		end

		-- 读取数据
		local _xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_reward")
		if _xmlData then

			self.rewardT = {}
			for k,v in pairs(_xmlData) do
				local _battleType = tonumber(v.battlefield) or 0
				if _battleType == Battlefield.Ancestral then
					local _rank = tonumber(v.rank) or 0
					if _rank == self.v_rank and v.type == '0' then
						self:setRewardData( v.type, v.reward )
					elseif _rank == self.v_kill and v.type == '1' then
						self:setRewardData( v.type, v.reward )
					end
				end
			end

			local data = {}
			for _, rwd in pairs(self.rewardT) do
				table.insert(data, rwd)
			end
			self.ui:setTableViewDataSource('m_tableViewReward1', data)
		end
	else
		Dprint("AncestralTrialResultView:initView【error】not download",tostring(self.v_utils:isFileExist(_json)),tostring(self.v_utils:isFileExist(_atlas)))
	end
end

-- 设置奖励列表
function AncestralTrialResultView:setRewardData( type, rewardId )
	local _data = arrayToLuaTable(GlobalData:call("getCachedRewardData", rewardId))
	if #_data > 0 then
		-- self.ui:setTableViewDataSource('m_tableViewReward'..type, _data)
		for _, rwd in ipairs(_data) do
			if rwd.value and rwd.value.id then
				if self.rewardT[rwd.value.id] then
					self.rewardT[rwd.value.id].value.num = atoi(self.rewardT[rwd.value.id].value.num) + atoi(rwd.value.num)
				else
					self.rewardT[rwd.value.id] = rwd
				end
			end
		end
	end
end

-- 第一波spine结束
function AncestralTrialResultView:spineFinish()
	local _dpath = self.v_utils:getWritablePath() .. "dresource/"
	-- 失败时播放粒子
	if self.v_rank ~= 1 then
		local _path = _dpath .. "BattlefieldAnim/"
		for i=1,6 do
			local _particle = ParticleController:call("createParticleForLua",_dpath .. "BattlefieldAnim/battlelose_0"..i..'.plist')
			if _particle then
				self.ui['m_nodeParticle'..i]:removeAllChildren()
				self.ui['m_nodeParticle'..i]:addChild(_particle)
			end
		end
	end

	local function callback()
		-- local _json = _dpath .. "BattlefieldAnim/baoxiang.json"
		-- local _atlas = _dpath .. SPINE_ARLAS
		-- if self.v_utils:isFileExist(_json) and self.v_utils:isFileExist(_atlas) then
		-- 	-- 第一个箱子
		-- 	local _spineBox1 = IFSkeletonAnimation:call("create", _json, _atlas)
		-- 	if _spineBox1 then
		-- 		self.ui.m_nodeSpineBox1:addChild(_spineBox1)
		-- 		_spineBox1:setAnimation(0, "animation", false)
		-- 		local function CallBack(event)
		-- 			self.ui.m_nodeSpineBox1:removeAllChildren()
		-- 			self.ui.m_nodeReward1:setVisible(true)
		-- 			if self.v_kill > 0 then
		-- 				-- 第二个箱子
		-- 				self.ui.m_labelRewardKill:setString(getLang('3200076', self.v_kill))	--3200076=击败{0}个玩家城堡
		-- 				local _spineBox2 = IFSkeletonAnimation:call("create", _json, _atlas)
		-- 				if _spineBox2 then
		
		-- 					self.ui.m_nodeSpineBox2:addChild(_spineBox2)
		-- 					_spineBox2:setAnimation(0, "animation", false)
		-- 					local function CallBack(event)
		-- 						self.ui.m_nodeSpineBox2:removeAllChildren()
		-- 						self.ui.m_nodeReward2:setVisible(true)
		
		-- 						self:spineFinish2()
		-- 					end
		-- 					_spineBox2:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
		-- 				end
		-- 			else
		-- 				self.ui.m_labelReward2:setPositionY(60)
		-- 				local _delay = cc.DelayTime:create(0.5)
		-- 				local _show = cc.Show:create()
		-- 				local function callback()  self:spineFinish2() end
		-- 				local _callback = cc.CallFunc:create(callback)
		-- 				self.ui.m_nodeReward2:runAction(cc.Sequence:create(_delay, _show, _callback))
		-- 			end
		-- 		end
		-- 		_spineBox1:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
		-- 	end
		-- else
		-- 	self:spineFinish2()
		-- end
		self.ui.m_nodeReward2:setVisible(true)
		self:spineFinish2()
	end

	-- 标题动画
	local _scale0 = cc.ScaleTo:create(0, 5)
	local _show = cc.Show:create()
	local _scale1 = cc.ScaleTo:create(0.3, 1)
	local _callback = cc.CallFunc:create(callback)
	local _seq = nil
	if CCCommonUtilsForLua:isFunOpenByKey("war_trial_reward_max") then
		_seq = cc.Sequence:create(_scale0, _show, _scale1)
	else
		_seq = cc.Sequence:create(_scale0, _show, _scale1, _callback)
	end
	self.ui.m_labelRank:runAction(_seq)
	-- 剩余领奖次数
	if CCCommonUtilsForLua:isFunOpenByKey("war_trial_reward_max") then
		if self.v_count >= 0 then
			local _scale0 = cc.ScaleTo:create(0, 5)
			local _delay = cc.DelayTime:create(0.3)
			local _show = cc.Show:create()
			local _scaleValue = 1
			if self.ui.m_labelRemainCnt:getContentSize().height > 40 then
				_scaleValue = 0.8
			end
			local _scale1 = cc.ScaleTo:create(0.3, _scaleValue)
			local _seq = cc.Sequence:create(_scale0, _delay, _show, _scale1, _callback)
			self.ui.m_labelRemainCnt:runAction(_seq)
		else
			self.ui.m_tableViewReward0:setVisible(false)
			self.ui.m_nodeReward1:setVisible(true)
			self.ui.m_labelReward1:setVisible(false)
			self.ui.m_labelRankMax:setVisible(false)
			self.ui.m_labelReward2:setVisible(false)
			self.ui.m_labelKillMax:setVisible(false)

			local _time = 0.3
			local _fadeOut10 = cc.FadeOut:create(0)
			local _show10 = cc.Show:create()
			local _fadeIn10 = cc.FadeIn:create(_time)
			local _seq10 = cc.Sequence:create(_fadeOut10, _show10, _fadeIn10)
			self.ui.m_labelReward1:runAction(_seq10)

			self.ui.m_labelRankMax:setString(getLang('3200121')..getLang('3200121'))	--3200121=已达到今日最大领奖次数
			local _fadeOut11 = cc.FadeOut:create(0)
			local _dealy11 = cc.DelayTime:create(_time)
			local _show11 = cc.Show:create()
			local _fadeIn11 = cc.FadeIn:create(_time)
			local _seq11 = cc.Sequence:create(_fadeOut11, _dealy11, _show11, _fadeIn11)
			self.ui.m_labelRankMax:runAction(_seq11)

			self.ui.m_tableViewReward1:setVisible(false)
			self.ui.m_nodeReward2:setVisible(true)
			
			self.ui.m_labelReward2:setString(getLang('3200029'))	--3200029=消灭奖励
			local _fadeOut20 = cc.FadeOut:create(0)
			local _dealy20 = cc.DelayTime:create(_time * 2)
			local _show20 = cc.Show:create()
			local _fadeIn20 = cc.FadeIn:create(_time)
			local _seq20 = cc.Sequence:create(_fadeOut20, _dealy20, _show20, _fadeIn20)
			self.ui.m_labelReward2:runAction(_seq20)

			self.ui.m_labelKillMax:setString(getLang('3200121')..getLang('3200121'))	--3200121=已达到今日最大领奖次数
			local _fadeOut21 = cc.FadeOut:create(0)
			local _dealy21 = cc.DelayTime:create(_time * 3)
			local _show21 = cc.Show:create()
			local _fadeIn21 = cc.FadeIn:create(_time)
			local _seq21 = cc.Sequence:create(_fadeOut21, _dealy21, _show21, _fadeIn21)
			self.ui.m_labelKillMax:runAction(_seq21)
			self:spineFinish2()
		end
	end
end

-- 第二波spine结束
function AncestralTrialResultView:spineFinish2()
	local _fadeIn = cc.FadeIn:create(0.5)
	self.ui.m_btn:runAction(cc.Sequence:create(_fadeIn, nil))

	self.v_time = 60
	self:updateTime()
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
end

function AncestralTrialResultView:updateTime()
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, string.format("%s(%ds)",getLang('138061'),self.v_time))	--138061=退出
	self.v_time = self.v_time - 1
	if self.v_time < 1 then
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
		self:onClickBtn(  )
	end
end

function AncestralTrialResultView:onEnter(  )
end

function AncestralTrialResultView:onExit(  )
	Dprint('AncestralTrialResultView:onExit')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

function AncestralTrialResultView:onClickBtn(  )
	BattlefieldController.getInstance():reqLeaveAncestral()
	PopupViewController:call("removePopupView", self)
end

return AncestralTrialResultView