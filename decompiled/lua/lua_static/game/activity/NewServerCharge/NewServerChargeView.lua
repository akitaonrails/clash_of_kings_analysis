local NewServerChargeView = class("NewServerChargeView", PopupBaseView)

function NewServerChargeView:ctor()

       
   
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(self)
	local path = "game.activity.NewServerCharge.NewServerChargeView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,self,1,winSize,66,"m_rootNode")

    --Drequire("game.activity.NewServerCharge.NewServerChargeView_ui"):create(self, 1)
    self.mgr = require("game.activity.NewServerCharge.NewServerChargeMgr").getInstance()
	self.mgr:reqData() 

    self.ui.m_listView._saveOriginOffset = true
end

function NewServerChargeView:refreshView()
    local allGifts = self.mgr:getAllBuyGift()
    self.ui:setTableViewDataSource("m_listView", allGifts)  

    self.ui.m_boxNode:removeAllChildren()

    local freeBoxes = self.mgr:getFreeBoxes()
    if freeBoxes and #freeBoxes > 0 then
        local view = Drequire("game.CommonPopup.CommonProgressView").create(freeBoxes, 600)
        if view then
            self.ui.m_boxNode:addChild(view)
        end
    end

    self.ui.m_text2:setString(getLang("351399", self.mgr.curNum))
end

function NewServerChargeView:tableCellTouched(tab, cell)
    local rwdArray = GlobalData:call("getCachedRewardData", cell.info.reward)
    local rwdData = arrayToLuaTable(rwdArray)
    dump(rwdData, "rwdData")
    local view = Drequire("game.activity.NewServerCharge.NewServerGiftView").new(cell.info.giftId, rwdData)
    PopupViewController:addPopupView(view)
end

function NewServerChargeView:onPayFinished()
    self.mgr:reqData() 
end

function NewServerChargeView:onEnter()
    registerScriptObserver(self, self.refreshView, "NewServerChargeView:refreshView")
    registerScriptObserver(self, self.onPayFinished, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.onPayFinished, MSG_PAY_FAILED)
end

function NewServerChargeView:onExit()
    unregisterScriptObserver(self, "NewServerChargeView:refreshView")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, MSG_PAY_FAILED)
end

function NewServerChargeView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45278")
end

return NewServerChargeView