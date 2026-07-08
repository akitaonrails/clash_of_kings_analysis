local FestivalActivitiesBattlePassPayView = class("FestivalActivitiesBattlePassPayView", function()
    return PopupBaseView:create()
end)



function FestivalActivitiesBattlePassPayView:ctor(controller)
   self.controller = controller
end
   

function FestivalActivitiesBattlePassPayView:create(controller)
    local view = FestivalActivitiesBattlePassPayView.new(controller)
    Drequire("game.activity.BattlePassNew.FestivalActivitiesBattlePassPayView_ui"):create(view, 0)
    if view:initView() then return view end
end
function FestivalActivitiesBattlePassPayView:onEnter()
   registerScriptObserver(self, self.onCancelButtonClick, PAYMENT_COMMAND_RETURN)
end
function FestivalActivitiesBattlePassPayView:onExit()
   unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
  
end

function FestivalActivitiesBattlePassPayView:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelButton, getLang("168035"))

    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local goldItem = GoldExchangeList[self.controller.exchangeId]
    if goldItem ~= nil then
        local goldStr = goldItem.dollar
        local newPrice = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
        self.ui.m_lbPay:setString(newPrice)      
    end 

    --local curPrice =  LuaController:call("getDollarString","",  self.controller.exchangeId)
   -- self.ui.m_lbPay:setString(curPrice)
    self.ui.m_lbBuy:setString(getLang("102148"))    
          
    -- local params = {}
    -- params.tblParticles = {"zhaiyue_guang1.plist"}
    -- params.tblPositions = {cc.p(0,0)}
    -- params.isCreateNewParNode = true
    -- self.ui.m_nodeEffect:addChild(createParticlesNode(params))
    

    registerTouchHandler(self)
    return true
end



function FestivalActivitiesBattlePassPayView:onCancelButtonClick()
    
    PopupViewController:call("removePopupView", self)
end

function FestivalActivitiesBattlePassPayView:onClickPay()
 
    --PopupViewController:call("removePopupView", self)
    LiBaoController.getInstance():callPayment(self.controller.exchangeId)
  
end





return FestivalActivitiesBattlePassPayView
