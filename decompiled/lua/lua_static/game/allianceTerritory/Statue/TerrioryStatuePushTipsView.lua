-- 死兵进入灵魂池推送
local TerrioryStatuePushTipsView = class("TerrioryStatuePushTipsView",
	function()
        return PopupBaseView:create()
    end
)
TerrioryStatuePushTipsView.__index = TerrioryStatuePushTipsView

function TerrioryStatuePushTipsView:create(params)
    local view = TerrioryStatuePushTipsView.new()
    Drequire("game.allianceTerritory.Statue.TerrioryStatuePushTipsView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function TerrioryStatuePushTipsView:initView(params)
    self:call("setModelLayerOpacity", 0)
    self.winSize = getWinSize()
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

    self.hasShow = false
	self:setView(params)
	
    return true
end

function TerrioryStatuePushTipsView:onTouchBegan(x, y)
	return true
end

function TerrioryStatuePushTipsView:onTouchMoved(x, y)

end

function TerrioryStatuePushTipsView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_layerStatueReceiveDead, x, y) and self.ui.m_layerStatueReceiveDead:isVisible() == true then
        local view = Drequire("game.allianceTerritory.Statue.TerrioryStatueInfoView"):create()
        PopupViewController:addPopupInView(view)
	end
    PopupViewController:call("removePopupView", self)
end

function TerrioryStatuePushTipsView:setView(params)
    -- dump("TerrioryStatuePushTipsView", params, 10)
    if params == nil then
        return
    end

    if params.type == "StatueReceiveDead" then
        self:setStatueReceiveDead(params.data)
    end
end

function TerrioryStatuePushTipsView:setStatueReceiveDead(data)
    self.ui.m_lblStatueReceiveDead2:setString(getLang("624874", data.deadTotal or 0))
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:runStatueReceiveDeadAction(dt) end, 0.5, false)
end

function TerrioryStatuePushTipsView:runStatueReceiveDeadAction(dt)
    if self.hasShow == true then 
        return
    end
    self.hasShow = true
    self.ui.m_layerStatueReceiveDead:setVisible(true)
    local mv1 = cc.MoveTo:create(0.3,ccp(320,self.winSize.height - 100))
    local mv2 = cc.MoveTo:create(0.3,ccp(320,self.winSize.height + 100))
    local delay1 = cc.DelayTime:create(4.0)

    local callfunAni = cc.CallFunc:create(function()
        self.ui.m_layerStatueReceiveDead:setVisible(false)
        PopupViewController:call("removePopupView", self)
    end)

    local seq = cc.Sequence:create(mv1,delay1,mv2,callfunAni)
    self.ui.m_layerStatueReceiveDead:runAction(seq)
end

function TerrioryStatuePushTipsView:onEnter()
	
end

function TerrioryStatuePushTipsView:onExit()
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
end

return TerrioryStatuePushTipsView