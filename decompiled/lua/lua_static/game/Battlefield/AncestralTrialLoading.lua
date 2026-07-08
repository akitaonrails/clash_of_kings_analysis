--[[
	先祖战场loading界面
	2018.7.6	Awen
]]

local AncestralTrialLoading = class("AncestralTrialLoading", function()
    return cc.Layer:create()
end)
AncestralTrialLoading.__index = AncestralTrialLoading

--------------------------------------------------------------------------
function AncestralTrialLoading.create(parent)
	local view = AncestralTrialLoading.new()
	Drequire("game.Battlefield.AncestralTrialLoading_ui"):create(view, 0)

	if view:initView(parent) then
	  	return view
	end
	
	return nil
end

function AncestralTrialLoading:initView(parent)
	Dprint("AncestralTrialLoading:initView", time)
	self.v_view = parent
	self.v_time = parent.v_time + 30	-- 倒计时加30秒缓存
	self.ui.m_labelTitle:setString(getLang('3200101'))	--3200101=杀戮战场提示
	self.ui.m_labelTip1:setString(getLang('3200102'))	--3200102=击杀怪物
	self.ui.m_labelTip2:setString(getLang('3200048'))	--3200048=存活
	self.ui.m_labelTip3:setString(getLang('3200049'))	--3200049=PVP攻城胜利
	self.ui.m_labelDes1:setString(getLang('3200050'))	--3200050=时间结束后独自存活即为胜利
	self.ui.m_labelDes2:setString(getLang('3200044', 	--3200044=正在等待参战人员…(最多需要等待{0}分钟)
		BattlefieldController.getInstance().v_ancestralLoadingTime))	
		
	CCSafeNotificationCenter:postNotification("AncestralTrialMainUI:onCloseButtonClick")
   	-- 适配pad
   	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.m_nodeTip:setScale(0.7)
   	end
	self:refresh( )

	registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(true)
	
	self.ui.m_labelTime:setString(getLang('3200043',self.v_time - GlobalData:call("getTimeStamp")))	--3200043={0}秒
	self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
	return true
end

function AncestralTrialLoading:update(  )
	local _time = self.v_time - GlobalData:call("getTimeStamp")
	if _time > 0 then
		self.ui.m_labelTime:setString(getLang('3200043', _time))	--3200043={0}秒
	else
		self.v_view:onClose()
	end
end

function AncestralTrialLoading:refresh(  )
	self.ui.m_labelProcess:setString(getLang('3200045',	--3200045=参战人员：{0}/{1}
			BattlefieldController.getInstance().v_ancestralCurPerson,
			BattlefieldController.getInstance().v_ancestralTotalPerson))
	
	local _process = BattlefieldController.getInstance().v_ancestralCurPerson / BattlefieldController.getInstance().v_ancestralTotalPerson
	_process = math.min(1.0, _process)

	self.ui.m_proSprite:stopAllActions()
	local scaleto = cc.ScaleTo:create(0.4, _process, 1)
    local seq = cc.Sequence:create(scaleto)
    self.ui.m_proSprite:runAction(seq)
end

function AncestralTrialLoading:onEnter(  )
	Dprint('AncestralTrialLoading:onEnter')
	registerScriptObserver(self, self.refresh, 'AncestralTrialLoading:refresh')
end

function AncestralTrialLoading:onExit(  )
	Dprint("AncestralTrialLoading:onExit")
	unregisterScriptObserver(self, 'AncestralTrialLoading:refresh')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

function AncestralTrialLoading:onTouchBegan(x, y)
	Dprint("AncestralTrialLoading:onTouchBegan")
	return true
end

function AncestralTrialLoading:onTouchMoved(x, y)
end

function AncestralTrialLoading:onTouchEnded(x, y)
end

return AncestralTrialLoading