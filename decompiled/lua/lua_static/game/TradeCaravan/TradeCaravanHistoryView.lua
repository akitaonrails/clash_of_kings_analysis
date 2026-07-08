local TradeCaravanHistoryView = class("TradeCaravanHistoryView", PopupBaseView)

function TradeCaravanHistoryView:create() 
    local view = TradeCaravanHistoryView.new()
    Drequire("game.TradeCaravan.TradeCaravanHistoryView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function TradeCaravanHistoryView:initView()
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function TradeCaravanHistoryView:onEnter()
    registerScriptObserver(self, self.getSuccessRecordCallback, "TradeCaravanView_getSuccessRecord_callback")
    registerScriptObserver(self, self.getRobHistoryCallback, "TradeCaravanView_getRobHistory_callback")
    self:onLeftClick()
end

function TradeCaravanHistoryView:onExit()
    unregisterScriptObserver(self, "TradeCaravanView_getSuccessRecord_callback")
    unregisterScriptObserver(self, "TradeCaravanView_getRobHistory_callback")
end

function TradeCaravanHistoryView:switchGroup(showIndex)
    if self.m_curShowIndex ~= nil and self.m_curShowIndex == showIndex then 
        return
    end
      
    self.m_curShowIndex = showIndex
   
    self.ui.m_btnLeft:setEnabled(self.m_curShowIndex == 2)
    self.ui.m_btnRight:setEnabled(self.m_curShowIndex == 1)

    self.ui.m_node1:setVisible(self.m_curShowIndex == 1)
    self.ui.m_node2:setVisible(self.m_curShowIndex == 2)

    if showIndex == 1 then
        self.ui.m_lbRight:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbLeft:setColor(cc.c3b(251, 235, 187))
        if not self.m_getTab1 then
            self.m_ctrl:reqGetSuccessRecord(1, 10)
        end
    else
        self.ui.m_lbLeft:setColor(cc.c3b(166, 171, 176))
        self.ui.m_lbRight:setColor(cc.c3b(251, 235, 187))
        if not self.m_getTab2 then
            self.m_ctrl:reqGetRobHistory(1, 10)
        end
    end
end

function TradeCaravanHistoryView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end
    return false
end

function TradeCaravanHistoryView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:call("closeSelf")
    end
end

function TradeCaravanHistoryView:onLeftClick()
    self:switchGroup(1)
end

function TradeCaravanHistoryView:onRightClick()
    self:switchGroup(2)
end

function TradeCaravanHistoryView:onClickClose()
	self:call("closeSelf")
end

function TradeCaravanHistoryView:getSuccessRecordCallback()
    self.m_successRecord = self.m_ctrl:getSuccessRecord()
    self.m_tab1Array = {}
    for index, value in ipairs(self.m_successRecord.successList) do
        table.insert(self.m_tab1Array, {
            tab = 1,
            data = value,
            view = self
        })
    end
    if #self.m_tab1Array > 0 then
        self.ui:setTableViewDataSource("m_tableView1", self.m_tab1Array)
    end

    self.m_getTab1 = true
end

function TradeCaravanHistoryView:getRobHistoryCallback()
    self.m_userRobHistory = self.m_ctrl:getUserRobHistory()
    self.m_tab2Array = {}
    for index, value in ipairs(self.m_userRobHistory.historyList) do
        table.insert(self.m_tab2Array, {
            tab = 2,
            data = value,
            view = self
        })
    end
    if #self.m_tab2Array > 0 then
        self.ui:setTableViewDataSource("m_tableView2", self.m_tab2Array)
    end
end

return TradeCaravanHistoryView