local LimitedPointExchangeView =class("LimitedPointExchangeView",function() 
    return PopupBaseView:create()
end)

function LimitedPointExchangeView:create(viewSize)
    local view =LimitedPointExchangeView.new()

    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.LimitedPointExchange.LimitedPointExchangeView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

   --Drequire("game.activity.LimitedPointExchange.LimitedPointExchangeView_ui"):create(view,1,viewSize)
    if view:initView() then 
        return view
    end
end

function LimitedPointExchangeView:ctor()
    self.ctrl =require("game.activity.LimitedPointExchange.LimitedPointExchangeMgr").getInstance()
end

function LimitedPointExchangeView:onEnter()
    registerScriptObserver(self, self.refreshView, "LimitedPointExchangeView_data")
end

function LimitedPointExchangeView:onExit()
    unregisterScriptObserver(self, "LimitedPointExchangeView_data")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

function LimitedPointExchangeView:initView()
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)
    self.ctrl:reqBaseData()
    self.ui.m_lbTitle:setString(getLang("9461817"))
    self.ui.m_lbDesc:setString(getLang("9461819"))
    self.ui.m_lbDesc:setColor(cc.c3b(255,250,119))
    self.ui.m_lbCoins:setColor(cc.c3b(220,144,94))
    self.ui.m_lbPoint:setColor(cc.c3b(255,230,113))
    return true
end
function LimitedPointExchangeView:onCleanup()
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)
end 
function LimitedPointExchangeView:refreshView()
    if not self.v_scheduleId and self.ctrl:getActivityEndAt() > getTimeStamp() then
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
        self:updateTime()
    end

    self.ui.m_lbCoins:setString(getLang("9461822")..self.ctrl.consumeGoldNum)
    self.ui.m_lbPoint:setString(getLang("9461823")..self.ctrl.integral)
    local index =0
    self.storeData ={}
    for i,v in ipairs(self.ctrl.storeData) do
        index =math.floor((i-1)/3)+1
        if not self.storeData[index] then
            self.storeData[index] ={}
        end
        table.insert(self.storeData[index],v)
    end

    self.ui:setTableViewDataSource("m_listTableView",self.storeData)
end

function LimitedPointExchangeView:updateTime()
	local _stamp = getTimeStamp()
    local _time =  self.ctrl:getActivityEndAt() - _stamp
    if _time >= 0 then
        self.ui.m_lbTime:setString(getLang("9461820")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
            self.v_scheduleId = nil
        end
    end
end

function LimitedPointExchangeView:onClickBtnFaq()
    local params = {}
    params.title = getLang("102271")
    params.info = getLang("9461821")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return LimitedPointExchangeView