local AncestralBossBuffView = class("AncestralBossBuffView", PopupBaseView)

function AncestralBossBuffView:create()
    local view = AncestralBossBuffView.new()
    Drequire("game.Battlefield.AncestralBossBuffView_ui"):create(view, 0)
    if view:initView()then
        return view
    end
end

function AncestralBossBuffView:initView()   
    self.ui.m_titleTxt:setString(getLang("3200162"))    --3200162=限时城堡增益
    self.ui.m_labelEmpty:setString(getLang("3200163"))  --3200163=当前没有任何限时城堡增益
    registerTouchHandler(self)
    return true
end

function AncestralBossBuffView:refreshView()
    local showData = BattlefieldController.getInstance():getUIShowData4Boss()
    self.ui:setTableViewDataSource("m_listView", showData)
    self.ui.m_labelEmpty:setVisible(#showData == 0)
end

function AncestralBossBuffView:onEnter()
    self:refreshView()
    
    local function callback1 (ref) self:refreshView(ref) end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, 'AncestralBossBuffView:refreshView') 
end

function AncestralBossBuffView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, 'AncestralBossBuffView:refreshView')
end

function AncestralBossBuffView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
	return true
end

function AncestralBossBuffView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInside(self.ui.m_bg, self.touchPoint.x, self.touchPoint.y) then return end
    self:call("closeSelf")
end

function AncestralBossBuffView:onCloseButtonClick(  )
	self:call("closeSelf")
end

return AncestralBossBuffView