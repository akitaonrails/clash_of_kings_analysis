OnePurchaseRecord = class("OnePurchaseRecord", function() return PopupBaseView:call("create") end)
OnePurchaseRecord.__index = OnePurchaseRecord

function OnePurchaseRecord:create()
    local ret = OnePurchaseRecord.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseRecord_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function OnePurchaseRecord:initView()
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

    self.m_data = {1,1,1,1,1}
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
    self.ui.m_titleLabel:setString(getLang("176009"))
    return true;
end

function OnePurchaseRecord:onEnter()
    UIComponent:call("showPopupView", 1)
end

function OnePurchaseRecord:onExit()
end

function OnePurchaseRecord:onTouchBegan( x, y )
    if not touchInside(self.ui.node_touch, x, y) then
        self:call("closeSelf")
    end
end

function OnePurchaseRecord:onCloseButtonClick(  )
    self:call("closeSelf")
end
return OnePurchaseRecord