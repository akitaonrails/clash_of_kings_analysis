--[[
	先祖战场：确认退出对话框
	2018.6.28	Awen
]]

local AncestralTrialAskDialog = class("AncestralTrialAskDialog", function()
    return PopupBaseView:create()
end)
AncestralTrialAskDialog.__index = AncestralTrialAskDialog

T_QUIT = 1		-- 主动退出或退出观战模式
T_HP_0 = 2		-- HP=0
--------------------------------------------------------------------------
function AncestralTrialAskDialog.create( type )
	local view = AncestralTrialAskDialog.new()
	Drequire("game.Battlefield.AncestralTrialAskDialog_ui"):create(view, 0)

	view:initView( type )
  	return view
end

function AncestralTrialAskDialog:initView( type )
	Dprint("AncestralTrialAskDialog:initView", type )
	self.v_type = type

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)
	
	-- 标题
	self.ui.m_titleLabel:setString(getLang('107527'))	--107527=提示

	if self.v_type == T_QUIT then
		if BattlefieldController.getInstance().v_ancestralState == 8 then	--8:BattleState.OB
			self.ui.m_desLabel:setString(getLang('3200069'))	--3200069=确定要退出观战模式？
		else		
			self.ui.m_desLabel:setString(getLang('3200056'))	--3200056=确定要退出先祖战场？
		end
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang('9400633'))		--9400633=取消
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnYes, getLang('9400630'))	--9400630=确定
	elseif self.v_type == T_HP_0 then
		self.ui.m_desLabel:setString(getLang('3200070'))	--3200070=您已经被击败，是否退出战场？
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, getLang('138061'))		--138061=退出
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnYes, getLang('140368'))		--140368=观战模式
	end
end

function AncestralTrialAskDialog:update()
	self.v_time = self.v_time - 1
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, string.format("%s(%ds)",getLang('138061'),self.v_time))	--138061=退出
	if self.v_time <= 0 then
		if self.v_scheduleId then
			self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		end
		self:onClickBtnNo(  )
	end
end

function AncestralTrialAskDialog:onEnter(  )
	if self.v_type == T_HP_0 then
		self.v_time = 60
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnNo, string.format("%s(%ds)",getLang('138061'),self.v_time))	--138061=退出
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:update() end, 1, false)
	end
end

function AncestralTrialAskDialog:onExit(  )
	Dprint('AncestralTrialAskDialog:onExit')
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
	end
end

-- 点击NO
function AncestralTrialAskDialog:onClickBtnNo(  )
	if self.v_type == T_HP_0 then
		BattlefieldController.getInstance():reqAncestralWillLeave()
	end
	PopupViewController:call("removePopupView", self)
end

-- 点击YES
function AncestralTrialAskDialog:onClickBtnYes(  )
	if self.v_type == T_QUIT then
		BattlefieldController.getInstance():reqAncestralWillLeave()
	elseif self.v_type == T_HP_0 then
		BattlefieldController.getInstance():reqAncestralOB()
	end
	PopupViewController:call("removePopupView", self)
end

function AncestralTrialAskDialog:onTouchBegan(x, y)
	if self.v_type == T_QUIT then
		self.touchBeganX = x
		self.touchBeganY = y
		return true
	end
	return false
end

function AncestralTrialAskDialog:onTouchEnded(x, y)
	if self.v_type == T_QUIT then
		if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
			PopupViewController:call("removePopupView", self)
		end
	end
end
return AncestralTrialAskDialog