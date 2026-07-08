--[[
	先祖战场：开始动画
	2018.6.28	Awen
]]

local AncestralTrialStartView = class("AncestralTrialStartView", function()
    return cc.Layer:create()
    -- return PopupBaseView:create()
end)
AncestralTrialStartView.__index = AncestralTrialStartView

ccb["AncestralTrialStartView"] = AncestralTrialStartView or {}
--------------------------------------------------------------------------
function AncestralTrialStartView.create()
	local view = AncestralTrialStartView.new()
	Drequire("game.Battlefield.AncestralTrialStartView_ui"):create(view, 0)

	view:initView()
  	return view
end

function AncestralTrialStartView:initView()
	Dprint("AncestralTrialStartView:initView")
	self.ui.m_labelStart:setString(getLang('2000312'))	--2000312=开始战斗
end

function AncestralTrialStartView:update(  )
	if self.v_num > 0 then
		local _frame = CCLoadSprite:call("getSF", 'ICON_zhanchang_num'..self.v_num..'.png')
		if _frame then
			self.ui.m_sprNum:setDisplayFrame(_frame)
		end
		self.v_animManager:runAnimationsForSequenceNamed("count_down")	
	
		local function callback()
			self:showCountDownParticle()
		end
		self.v_animManager:setAnimationCompletedCallback(callback)
	elseif self.v_num == 0 then
		self:showStartParticle()
		self.v_animManager:runAnimationsForSequenceNamed("start")
	elseif self.v_num < -3 then
		if self.v_schedule then
			self:getScheduler():unscheduleScriptEntry(self.v_schedule)
		end
		self:removeFromParent()
		return
	end

	self.v_num = self.v_num - 1
end

function AncestralTrialStartView:showCountDownParticle()
	if self.v_num < 0 then
		return
	end

	local _path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/BattlefieldAnim/daojishi_1.plist"
	Dprint("AncestralTrialStartView:showCountDownParticle", self.v_num, _path)
	local _particle = ParticleController:call("createParticleForLua", _path)
	if _particle then
		self.ui.m_nodeParticle:removeAllChildren()
		_particle:setPosition(cc.p(0, 0))
		self.ui.m_nodeParticle:addChild(_particle)
	end
end

function AncestralTrialStartView:showStartParticle()
	local _path = cc.FileUtils:getInstance():getWritablePath() .. "dresource/BattlefieldAnim/"
	self.ui.m_nodeParticle:removeAllChildren()
	for i = 1, 3 do
		local _particle = ParticleController:call("createParticleForLua", _path .. "battlestart_"..i..'.plist')
		if _particle then
			self.ui.m_nodeParticle2:addChild(_particle)
		end
	end
end

function AncestralTrialStartView:onEnter(  )
	self.v_animManager = ccb["AncestralTrialStartView"]["mAnimationManager"]
	self.v_num = 3
	self:update()
    self.v_schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
end

function AncestralTrialStartView:onExit(  )
	Dprint('AncestralTrialStartView:onExit')
	if self.v_schedule then
		self:getScheduler():unscheduleScriptEntry(self.v_schedule)
	end
end

return AncestralTrialStartView