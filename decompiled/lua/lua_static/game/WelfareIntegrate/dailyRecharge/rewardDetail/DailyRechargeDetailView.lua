
local DailyRechargeDetailView = class("DailyRechargeDetailView", function()
    return PopupBaseView:create()
end)
DailyRechargeDetailView.__index = DailyRechargeDetailView

function DailyRechargeDetailView:create(param)
    local view = DailyRechargeDetailView.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
    return false
end

function DailyRechargeDetailView:initView(param)
    -- dump(param, "DailyRechargeDetailView:initView+++")
    self.ui.m_titleLabel:setString(getLang("9200219"))
    -- self.ui.m_desLabel:setString(getLang("9400842"))
    self.showData = string.split(param, '|') --"200333;15|200303;15|200323;10|200313;10|200208;75|211082;5"
    self.ui:setTableViewDataSource("m_listTableView", self.showData)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then 
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_viewLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_viewLayer:setTouchEnabled(true)
    self.ui.m_viewLayer:setSwallowsTouches(true)
    return true
end

function DailyRechargeDetailView:onTouchBegan(x, y)
    -- dump("DailyRechargeDetailView:onTouchBegan+++")
    self.touchType = nil
    if not touchInside(self.ui.m_viewNode, x, y) then
        self.touchType = -1
        return true
    elseif not touchInside(self.ui.m_infoList, x, y) then
        return true
    else
        return false
    end
end

function DailyRechargeDetailView:onTouchMoved(x, y)
    -- dump("DailyRechargeDetailView:onTouchMoved+++")
end

function DailyRechargeDetailView:onTouchEnded(x, y)
    -- dump(self.touchType,"DailyRechargeDetailView:onTouchEnded+++")
    if self.touchType == -1 and not touchInside(self.ui.m_viewNode, x, y) then
        self:onClickCloseBtn()
    end
end

function DailyRechargeDetailView:onClickCloseBtn()
    -- dump("DailyRechargeDetailView:onClickCloseBtn()+++")
    PopupViewController:call("removeLastPopupView")
end

function DailyRechargeDetailView:onEnter()
    
end

function DailyRechargeDetailView:onExit()
    
end

return DailyRechargeDetailView