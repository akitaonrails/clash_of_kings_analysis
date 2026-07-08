--[[
	先祖战场顶栏说明
	2018.8.10	Awen
]]

local AncestralTrialTopHelpView = class("AncestralTrialTopHelpView", function()
    return PopupBaseView:create()
end)
AncestralTrialTopHelpView.__index = AncestralTrialTopHelpView

--------------------------------------------------------------------------
function AncestralTrialTopHelpView.create()
	local view = AncestralTrialTopHelpView.new()
	Drequire("game.Battlefield.AncestralTrialTopHelpView_ui"):create(view, 0)

	view:initView()
  	return view
end

function AncestralTrialTopHelpView:initView()
	Dprint("AncestralTrialTopHelpView:initView")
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
	self.ui.m_labelTitle:setString(getLang('3200083'))	--3200083=界面说明

	-- 积分
	self.ui.m_labelScore:setString(BattlefieldController.getInstance().v_ancestralSelfScore)
	self.ui.m_desScore:setString(getLang('3200073'))	--3200073=战场积分

	-- 城堡个数
    self.ui.m_labelRate:setString(string.format('%d/%d',BattlefieldController.getInstance().v_ancestralCurPerson, BattlefieldController.getInstance().v_ancestralTotalPerson))
	self.ui.m_desRate:setString(getLang('3200074'))		--3200074=剩余城堡数量/全部城堡数量

	-- 击杀数
    self.ui.m_labelKill:setString(BattlefieldController.getInstance().v_ancestralSelfKill)
	self.ui.m_desKill:setString(getLang('3200076', BattlefieldController.getInstance().v_ancestralSelfKill))	-- 3200076=击败{0}个玩家城堡
end

function AncestralTrialTopHelpView:onCloseButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function AncestralTrialTopHelpView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialTopHelpView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end

return AncestralTrialTopHelpView