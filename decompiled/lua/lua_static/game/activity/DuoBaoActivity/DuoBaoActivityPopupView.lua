
local DuoBaoActivityPopupView = class("DuoBaoActivityPopupView", 
	function()
    return PopupBaseView:create()
	end
	)
DuoBaoActivityPopupView.__index =  DuoBaoActivityPopupView

duo_bao_popup_view_type_past_lottery = 1
duo_bao_popup_view_type_buy_records = 2
function DuoBaoActivityPopupView:create(params)
 local view = DuoBaoActivityPopupView.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityPopupView_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return false
end

function DuoBaoActivityPopupView:initView(params)
    self:registerTouchFuncs()
    self.viewType = params.viewType
    return true
end

function DuoBaoActivityPopupView:onDuoBaoPastLotteryDataBackMsg()
    local dataTbl = DuoBaoActivityController.pastLotteryTbl
    if not dataTbl then 
        return
    end
    for k,v in pairs(dataTbl) do
        v.viewType = self.viewType
    end
    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
end

function DuoBaoActivityPopupView:onDuoBaoBuyRecordDataBackMsg()
    local dataTbl = DuoBaoActivityController.buyRecordTbl
    if not dataTbl then 
        return
    end
    for k,v in pairs(dataTbl) do
        v.viewType = self.viewType
    end
    self.ui:setTableViewDataSource("m_listTableView", dataTbl)
end

function DuoBaoActivityPopupView:onEnter()
    -- dump(self.viewType,"DuoBaoActivityPopupView:onEnter+++") 
    if self.viewType == duo_bao_popup_view_type_past_lottery then
        self.ui.m_titleLabel:setString(getLang("176350"))
        registerScriptObserver(self, self.onDuoBaoPastLotteryDataBackMsg, DuoBaoPastLotteryDataBackMsg)
        DuoBaoActivityController:pullPastLotteryData()
    elseif self.viewType == duo_bao_popup_view_type_buy_records then 
        self.ui.m_titleLabel:setString(getLang("176351"))
        registerScriptObserver(self, self.onDuoBaoBuyRecordDataBackMsg, DuoBaoBuyRecordDataBackMsg)
        DuoBaoActivityController:pullBuyRecordData()
    end
end

function DuoBaoActivityPopupView:onExit()
    -- dump("DuoBaoActivityPopupView:onExit+++") 
    if self.viewType == duo_bao_popup_view_type_past_lottery then
        unregisterScriptObserver(self, DuoBaoPastLotteryDataBackMsg)
    elseif self.viewType == duo_bao_popup_view_type_buy_records then 
        unregisterScriptObserver(self, DuoBaoBuyRecordDataBackMsg)
    end
end

function DuoBaoActivityPopupView:onTouchBegan(x, y)
    -- dump("DuoBaoActivityPopupView:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function DuoBaoActivityPopupView:onTouchMoved(x, y)
    self.touchedInView = false
end

function DuoBaoActivityPopupView:onTouchEnded(x, y)
    -- dump("DuoBaoActivityPopupView:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

function DuoBaoActivityPopupView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end



return DuoBaoActivityPopupView



