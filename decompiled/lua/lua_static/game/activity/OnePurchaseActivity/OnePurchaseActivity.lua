OnePurchaseActivity = class("OnePurchaseActivity", function() return PopupBaseView:call("create") end)
OnePurchaseActivity.__index = OnePurchaseActivity
---------------------------信息 Start ---------------------------
OnePurchaseInfoCmd = class("OnePurchaseInfoCmd", LuaCommandBase)
function OnePurchaseInfoCmd.create()
    local ret = OnePurchaseInfoCmd.new()
    ret:initWithName("civilization.prestige.info")
    return ret
end

function OnePurchaseInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("OnePurchase_Info_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function OnePurchaseActivity:create()
    local ret = OnePurchaseActivity.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseActivity_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function OnePurchaseActivity:initView()
    self.ui.m_titleTxt:setString(getLang("176006"))
    self.ui.m_titleLabel1:setString(getLang("176001"))
    self.ui.m_progressLabel:setString(getLang("176002"))
    self.ui.m_numLabel:setString(getLang("176003"))
    self.ui.m_desLabel:setString(getLang("176004"))
    self.ui.m_titleLabel2:setString(getLang("151299"))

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
    self.ui.touchLayer:setSwallowsTouches(true)

    self.m_data = {1}
    self.ui:setTableViewDataSource("m_listTableView2", self.m_data)

    local cmd = OnePurchaseInfoCmd.create()
    cmd:send()

    local cellNum = 6
    if cellNum < 6 then
        return false
    end
    for i=1,cellNum do
        local boxCell = Drequire("game.activity.OnePurchaseActivity.OnePurchaseBoxCell"):create()
        self.ui.m_listNode1:addChild(boxCell)
        boxCell:setTag(i)
    end
    --480 , 240 
    self.ui.m_listNode1:getChildByTag(1):setPosition(0 , 0)
    self.ui.m_listNode1:getChildByTag(2):setPosition(120 , 0)
    self.ui.m_listNode1:getChildByTag(4):setPosition(240 , 0)
    self.ui.m_listNode1:getChildByTag(3):setPosition(360 , 0)
    if cellNum == 6 then
        self.ui.m_listNode1:getChildByTag(5):setPosition(120 , 120)
        self.ui.m_listNode1:getChildByTag(6):setPosition(240 , 120)
    elseif cellNum == 7 then
        self.ui.m_listNode1:getChildByTag(5):setPosition(60 , 120)
        self.ui.m_listNode1:getChildByTag(6):setPosition(180 , 120)
        self.ui.m_listNode1:getChildByTag(7):setPosition(300 , 120)
    elseif cellNum == 8 then
        self.ui.m_listNode1:getChildByTag(5):setPosition(0 , 120)
        self.ui.m_listNode1:getChildByTag(6):setPosition(120 , 120)
        self.ui.m_listNode1:getChildByTag(7):setPosition(240 , 120)
        self.ui.m_listNode1:getChildByTag(8):setPosition(360 , 120)
    end
    return true;
end

function OnePurchaseActivity:onEnter()
    registerScriptObserver(self, self.getDataBack, "OnePurchase_Info_Refresh")
    UIComponent:call("showPopupView", 1)
end

function OnePurchaseActivity:onExit()
    unregisterScriptObserver(self, "OnePurchase_Info_Refresh")
end

function OnePurchaseActivity:getDataBack( ref )
    local tbl = dictToLuaTable(ref)
    if not tbl then
        return
    end
    dump(tbl , "OnePurchaseActivity getDataBack")
end

function OnePurchaseActivity:onHelpButtonClick(  )
    local tempView = Drequire("game.activity.OnePurchaseActivity.OnePurchaseTipsView"):create()
    PopupViewController:addPopupView(tempView)
end

function OnePurchaseActivity:onTouchBegan(x, y)
    return true
end

function OnePurchaseActivity:onTouchEnded( x , y )
    
end
return OnePurchaseActivity