--[[
	先祖战场匹配申请完毕
	2018.6.28	Awen
]]

local AncestralTrialApplyView = class("AncestralTrialApplyView", function()
    return PopupBaseView:create()
end)
AncestralTrialApplyView.__index = AncestralTrialApplyView

--------------------------------------------------------------------------
function AncestralTrialApplyView.create()
	local view = AncestralTrialApplyView.new()
	Drequire("game.Battlefield.AncestralTrialApplyView_ui"):create(view, 0)

	view:initView()
  	return view
end

function AncestralTrialApplyView:initView()
	Dprint("AncestralTrialApplyView:initView")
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

    -- 按钮
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang('151774'))	--151774=确定
	-- 标题
	self.ui.m_titleLabel:setString(getLang('3200034'))	--3200034=匹配申请完毕
	self.ui.m_desLabel:setString(getLang('3200035'))	--3200035=参与战斗期间，城堡处在中立状态，不会受到攻击，但是驻扎或者采集中的出征部队可能会受到攻击，建议召回。
end

function AncestralTrialApplyView:onOkButtonClick(  )
	self:onCloseButtonClick()
end

function AncestralTrialApplyView:onCloseButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function AncestralTrialApplyView:onEnter( )
	registerScriptObserver(self, self.onCloseButtonClick, 'AncestralTrialApplyView:onCloseButtonClick')
end

function AncestralTrialApplyView:onExit( )
	unregisterScriptObserver(self, 'AncestralTrialApplyView:onCloseButtonClick')
end

function AncestralTrialApplyView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialApplyView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end

return AncestralTrialApplyView