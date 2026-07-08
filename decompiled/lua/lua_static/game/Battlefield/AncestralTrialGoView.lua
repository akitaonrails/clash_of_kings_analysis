--[[
	先祖战场
	2018.6.28	Awen
]]

local AncestralTrialGoView = class("AncestralTrialGoView", function()
    return PopupBaseView:create()
end)
AncestralTrialGoView.__index = AncestralTrialGoView

--------------------------------------------------------------------------
function AncestralTrialGoView.create(time)
	local view = AncestralTrialGoView.new()
	Drequire("game.Battlefield.AncestralTrialGoView_ui"):create(view, 0)

	view:initView(time)
  	return view
end

function AncestralTrialGoView:initView(time)
	Dprint("AncestralTrialGoView:initView",time)

	self.v_time = time
	self.v_rejectTime = 0	-- 拒绝次数
    -- 按钮
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, string.format("%s(%ds)",getLang('3200041'),(self.v_time - GlobalData:call("getTimeStamp"))))		--3200041=进入
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_rejectButton, getLang('3200040'))	--3200040=放弃
	-- 标题
	self.ui.m_titleLabel:setString(getLang('107527'))	--107527=提示
	self.ui.m_desLabel:setString(getLang('3200039'))	--3200039=稍后进入先祖战场

	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
end

function AncestralTrialGoView:update(  )
	local _time = self.v_time - GlobalData:call("getTimeStamp")
	if _time > 0 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, string.format("%s(%ds)",getLang('3200041'), _time))		--3200041=进入
	else
		self:onGoButtonClick()
	end
end

function AncestralTrialGoView:onEnter(  )
	CCSafeNotificationCenter:postNotification("AncestralTrialApplyView:onCloseButtonClick")
	registerScriptObserver(self, self.openAncestralLoading, 'AncestralTrialGoView:openAncestralLoading')
	registerScriptObserver(self, self.onClose, 'AncestralTrialGoView:onClose')
end

function AncestralTrialGoView:onExit(  )
	Dprint('AncestralTrialGoView:onExit')
	unregisterScriptObserver(self, 'AncestralTrialGoView:openAncestralLoading')
	unregisterScriptObserver(self, 'AncestralTrialGoView:onClose')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

-- 打开先祖loading界面
function AncestralTrialGoView:openAncestralLoading(  )
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
	self.ui.m_goButton:setEnabled(false)
	self.ui.m_rejectButton:setEnabled(false)
	local view = Drequire('game.Battlefield.AncestralTrialLoading').create(self)
	self:addChild(view, 100000)
end

-- 确认参战
function AncestralTrialGoView:onGoButtonClick(  )
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
	BattlefieldController.getInstance():reqAncestralConfirm(0)
end

-- 拒绝参战
function AncestralTrialGoView:onRejectButtonClick(  )
	if self.v_rejectTime == 0 then
		self.v_rejectTime = 1
		self.ui.m_desLabel:setString(getLang('3200042'))	--3200042=确认放弃进入先祖战场？
		local _scale = cc.ScaleTo:create(0.2, 1.2)
		local _seq = cc.Sequence:create(_scale)
		self.ui.m_desLabel:runAction(_seq)
	else
		BattlefieldController.getInstance():reqAncestralConfirm(1)
		PopupViewController:call("removePopupView", self)
	end
end

-- 关闭
function AncestralTrialGoView:onClose()
	Dprint("AncestralTrialGoView:onClose")
	PopupViewController:call("removePopupView", self)
end

return AncestralTrialGoView