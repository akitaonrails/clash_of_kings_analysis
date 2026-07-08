local FourthAnniversaryView = class("FourthAnniversaryView", function()
	return PopupBaseView:create()
end)

function FourthAnniversaryView:create(index)
	local view = FourthAnniversaryView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FourthAnniversary_face")
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryView_ui"):create(view, 0)
	if view:initView(index) then
		return view
	end
end

function FourthAnniversaryView:initView(index)
	self.ui.m_titleLbl:setString(getLang("4249500"))

	self.ui.m_activityTitle1:setString(getLang("4249508"))
	self.ui.m_activityTitle2:setString(getLang("4249510"))
	self.ui.m_activityTitle3:setString(getLang("4249512"))

	self.m_activityNode = {}

	self.m_index = index or 0
	self:updateUI()

	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "qi_qiu.json"
	local atlas = rootPath .. "sk_qi_qiu.atlas"
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setAnimation(0, "animation", true)
			self.ui.m_actionNode:addChild(animationObj)
		end
	end

	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.ui.m_root:setScale(2 / 2.4)
	end

	return true
end

function FourthAnniversaryView:onEnter()
	math.randomseed(tostring(os.time()):reverse():sub(1, 6))
	self:addParticleDelay("hong", 0.0, cc.p(math.random(0, 100) - 50, math.random(0, 100) - 50))
	self:addParticleDelay("si",   0.2, cc.p(math.random(0, 100) - 50, math.random(0, 100) - 50))
	self:addParticleDelay("lan",  0.4, cc.p(math.random(0, 100) - 50, math.random(0, 100) - 50))
	self:addParticleDelay("lv",   0.6, cc.p(math.random(0, 100) - 50, math.random(0, 100) - 50))
	self:addParticleDelay("1",    1.0)
	self:addParticleDelay("2",    1.0)
	self:addParticleDelay("3",    1.2)

	self:initActivityLeftTime()
end

function FourthAnniversaryView:onExit()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

function FourthAnniversaryView:updateUI()
	self.m_index = self.m_index or 0

	self.ui.m_activityBtn1:setEnabled(self.m_index ~= 1)
	self.ui.m_activityBtn2:setEnabled(self.m_index ~= 2)
	self.ui.m_activityBtn3:setEnabled(self.m_index ~= 3)

	for k,v in pairs(self.m_activityNode) do
		if self.m_activityNode[k] then 
			self.m_activityNode[k]:removeFromParent()
		end
		self.m_activityNode[k] = nil
	end

	if self.m_index == 1 then
		if not self.m_activityNode[1] then
			self.m_activityNode[1] = Drequire("game.activity.FourthAnniversary.FourthAnniversaryRegisterView"):create(self)
			self.ui.m_panelNode:addChild(self.m_activityNode[1])
		else
			self.m_activityNode[1]:setVisible(true)
			CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")
		end
	elseif self.m_index == 2 then
		if not self.m_activityNode[2] then
			self.m_activityNode[2] = Drequire("game.activity.FourthAnniversary.Cake.CakeView"):create(self)
			self.ui.m_panelNode:addChild(self.m_activityNode[2])
		end
	elseif self.m_index == 3 then
		if not self.m_activityNode[3] then
			self.m_activityNode[3] = Drequire("game.activity.FourthAnniversary.FourthAnniversaryBlessView"):create(self)
			self.ui.m_panelNode:addChild(self.m_activityNode[3])
			CCSafeNotificationCenter:postNotification("msg.FourthAnniversaryBlessView.refresh")
		end
	end
end

function FourthAnniversaryView:onClickClose()
	PopupViewController:call("removePopupView", self)
end

function FourthAnniversaryView:onClickActivityBtn1()
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	if FourthAnniversaryData:isRegisterActive() then
		self.m_index = 1
		self:updateUI()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end
end

function FourthAnniversaryView:onClickActivityBtn2()
	local isActOpen = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():isActivityOpen()
	if isActOpen then
		self.m_index = 2
		self:updateUI() 
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end
end

function FourthAnniversaryView:onClickActivityBtn3()
	-- TODO
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	if FourthAnniversaryBlessData:isActiveOpen() then
		self.m_index = 3
		self:updateUI()
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("146313"))
	end

end

function FourthAnniversaryView:showGoldParticle( )
	SoundController:call("playEffects", "daily_active_effect")
	self.ui.m_particleNode:removeAllChildren()
	self:stopAllActions()
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "jinbi_luo_V1.json"
	local atlas = rootPath .. "sk_jin_bi.atlas"
	self.ui.m_goldActionNode:removeAllChildren()
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		local animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setAnimation(0, "animation", true)
			self.ui.m_goldActionNode:addChild(animationObj)
		end
	end
end

function FourthAnniversaryView:stopGoldParticle()
	self.ui.m_goldActionNode:removeAllChildren()
end

function FourthAnniversaryView:addParticleDelay(name, delay, offset)
	local name = tostring(name) or ""
	local delay = delay or 0
	local offset = offset or cc.p(0, 0)
	self.m_tblParticle = self.m_tblParticle or {
		["1"]    = {"effect_caidai_1.plist",    0,    600},
		["2"]    = {"effect_caidai_2.plist",    -271, -412},
		["3"]    = {"effect_caidai_3.plist",    222,  -412},
		["hong"] = {"effect_caidai_hong.plist", 118,  422},
		["lan"]  = {"effect_caidai_lan.plist",  -190, 210},
		["lv"]   = {"effect_caidai_lv.plist",   174,  160},
		["si"]   = {"effect_caidai_si.plist",   -108, 446}
	}
	for k, v in pairs(self.m_tblParticle) do
		if k == name then
			local delayTime = cc.DelayTime:create(delay)
			local function callback()
				local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
				local plistPath = rootPath .. "skinparticle/"
				local particle = ParticleController:call("createParticleForLua", plistPath .. v[1])
				if particle then
					particle:setPosition(v[2] + offset.x, v[3] + offset.y)
					self.ui.m_particleNode:addChild(particle)
				end
			end
			local callFunc = cc.CallFunc:create(callback)
			self:runAction(cc.Sequence:create(delayTime, callFunc))
			break
		end
	end
end

function FourthAnniversaryView:initActivityLeftTime()
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end

	self.m_leftTime_1 = 0
	self.m_leftTime_2 = 0
	self.m_leftTime_3 = 0

	local now = getTimeStamp()

	-- 签到
	local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
	local startTime_1, endTime_1 = FourthAnniversaryData:getActiveStartAndEndTime()
	if startTime_1 <= now and now < endTime_1 then -- 进行中
		self.m_leftTime_1 = endTime_1 - now
	elseif startTime_1 < endTime_1 and endTime_1 <= now then -- 已结束
		self.ui.m_activityTips1:setString(getLang("4249604"))
	else -- 未开启或者没有数据
		self.ui.m_activityTips1:setString(getLang("4249509"))
	end

	-- 做蛋糕
	local startTime_2, endTime_2 = require("game.activity.FourthAnniversary.Cake.CakeController").getInstance():getActiveStartAndEndTime()
	if startTime_2 <= now and now < endTime_2 then -- 进行中
		self.m_leftTime_2 = endTime_2 - now
	elseif startTime_2 < endTime_2 and endTime_2 <= now then -- 已结束
		self.ui.m_activityTips2:setString(getLang("4249604"))
	else -- 未开启或者没有数据
		self.ui.m_activityTips2:setString(getLang("4249511"))
	end

	-- 许愿池
	local FourthAnniversaryBlessData = require("game.activity.FourthAnniversary.FourthAnniversaryBlessData").getInstance()
	local startTime_3, endTime_3 = FourthAnniversaryBlessData:getActiveStartAndEndTime()
	if startTime_3 <= now and now < endTime_3 then -- 进行中
		self.m_leftTime_3 = endTime_3 - now
	elseif startTime_3 < endTime_3 and endTime_3 <= now then -- 已结束
		self.ui.m_activityTips3:setString(getLang("4249604"))
	else -- 未开启或者没有数据
		self.ui.m_activityTips3:setString(getLang("4249513"))
	end

	if self.m_leftTime_1 > 0 or self.m_leftTime_2 > 0 or self.m_leftTime_3 > 0 then
		self:onEnterFrame(0)
		if self.entry then
			self:getScheduler():unscheduleScriptEntry(self.entry)
		end
		self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:onEnterFrame(dt)
		end, 1, false))
	end
end

function FourthAnniversaryView:onEnterFrame(dt)
	local flag = false -- 是否需要更新 leftTime 的标记

	self.m_leftTime_1 = self.m_leftTime_1 or 0
	if self.m_leftTime_1 > 0 then
		self.m_leftTime_1 = self.m_leftTime_1 - dt
		self.ui.m_activityTips1:setString(CC_SECTOA(self.m_leftTime_1))
		if not flag and self.m_leftTime_1 <= 0 then
			flag = true
		end
	end

	self.m_leftTime_2 = self.m_leftTime_2 or 0
	if self.m_leftTime_2 > 0 then
		self.m_leftTime_2 = self.m_leftTime_2 - dt
		self.ui.m_activityTips2:setString(CC_SECTOA(self.m_leftTime_2))
		if not flag and self.m_leftTime_2 <= 0 then
			flag = true
		end
	end

	self.m_leftTime_3 = self.m_leftTime_3 or 0
	if self.m_leftTime_3 > 0 then
		self.m_leftTime_3 = self.m_leftTime_3 - dt
		self.ui.m_activityTips3:setString(CC_SECTOA(self.m_leftTime_3))
		if not flag and self.m_leftTime_3 <= 0 then
			flag = true
		end
	end

	if flag then
		self:initActivityLeftTime()
	end
end

return FourthAnniversaryView