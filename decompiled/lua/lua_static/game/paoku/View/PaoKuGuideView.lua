local PaoKuGuideView = class('PaoKuGuideView', PopupBaseView)

function PaoKuGuideView:create(ctrl, callback)
    local view = PaoKuGuideView.new()
    Drequire("game.paoku.View.PaoKuGuideView_ui"):create(view, 1)
    if view:initView(ctrl, callback) then
        return view
    end
end

function PaoKuGuideView:initView(ctrl, callback)
    self:call("setModelLayerOpacity", 0)
    self.m_ctrl = ctrl
    self.m_callback = callback
    self:initTouchLayer()
    return true
end

function PaoKuGuideView:onEnter()
    local function dCbfun()
        self.ui.m_nodeBase:setVisible(true)
        local action1 = cc.MoveTo:create(2, cc.p(526, 344))
        local action2 = cc.MoveTo:create(2, cc.p(106, 344))
        local seq = cc.Sequence:create(action1, action2)
        local repeatAction = cc.RepeatForever:create(seq)
        self.ui.m_nodeHand:runAction(repeatAction)
    end
    runTimeDelayFunc(self, dCbfun, 0.1)
end

function PaoKuGuideView:initTouchLayer()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
end

function PaoKuGuideView:onTouchBegan( x, y )
	return true
end

function PaoKuGuideView:onTouchMoved(x, y)
end

function PaoKuGuideView:onTouchEnded( x, y )
    local result = self.m_callback()
    if result then
        self:call("closeSelf")
        CCSafeNotificationCenter:postNotification("PaoKuGuideView_close")
    end
end

return PaoKuGuideView