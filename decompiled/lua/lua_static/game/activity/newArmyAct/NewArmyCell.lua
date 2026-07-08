--新兵起航 cell

local NewArmyCell = class("NewArmyCell", function()
    return CCTableViewCell:new() 
end)
function NewArmyCell:initCell()

    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
     self.oneItemWidth = 90
    self.ui.m_listTableView:setDelegate()
end
function NewArmyCell:create()
    local view = NewArmyCell.new()
  
    Drequire("game.activity.newArmyAct.NewArmyCell_ui"):create(view, 0)
    view:initCell()
    return view
end

function NewArmyCell:scrollViewDidScroll(tab)
   
    local offset = self.ui.m_listTableView:getContentOffset()
    local contentSize = self.ui.m_listTableView:getContentSize()
    local viewSize = self.ui.m_listTableView:getViewSize()
   
    self.ui.m_arrowRightSpr:setVisible( offset.x < 0 )
    self.ui.m_arrowLeftSpr:setVisible(viewSize.width - contentSize.width < offset.x)
end
function NewArmyCell:onBtnLeft()
    local offset = self.ui.m_listTableView:getContentOffset()
    local contentSize = self.ui.m_listTableView:getContentSize()
    local viewSize = self.ui.m_listTableView:getViewSize()
    local x = offset.x - self.oneItemWidth
    if x < (viewSize.width - contentSize.width) then
        self.ui.m_listTableView:setContentOffset(cc.p(viewSize.width - contentSize.width,offset.y))
    else
        self.ui.m_listTableView:setContentOffset(cc.p(x,offset.y))
    end
   
end
function NewArmyCell:onBtnRight()
    local offset = self.ui.m_listTableView:getContentOffset()
    local contentSize = self.ui.m_listTableView:getContentSize()
    local viewSize = self.ui.m_listTableView:getViewSize()
    local x = offset.x + self.oneItemWidth
    if x >= 0 then
        self.ui.m_listTableView:setContentOffset(cc.p(0,offset.y))
    else
        self.ui.m_listTableView:setContentOffset(cc.p(x,offset.y))
    end

end

function NewArmyCell:refreshCell( info, idx )
    if  idx == 2 then
        self.ui.m_node:setPositionY(135)
    end
    self.ui.m_lbTitle:setString(getLang(info.title))
    self.ui.m_lbCondition:setString(getLang(info.conditionDialogId))
  
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local giftItem = GoldExchangeList[info.giftId]
    self.ui.m_lbOldPrice:setVisible(giftItem ~= nil)
    self.ui.m_lbLine:setVisible(giftItem ~= nil)
  --  CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("50030115"))
    self.ui.m_pLabelPrice:setString(getLang("50030115"))
    if self.payButton then 
    
        self.payButton:setString(getLang("50030115"),false)
    end 
    self.ui.m_btnBuy:setEnabled(giftItem ~= nil)
    if giftItem then
        -- 价格
        self.ui.m_lbLine:setString("__________")
        local oldPrice = LuaController:call("getDollarString", giftItem.oldprice, "")
        self.ui.m_lbLine:setVisible(oldPrice ~= "")
        local newPrice = LuaController:call("getDollarString", giftItem.dollar, giftItem.product_id)
        self.ui.m_lbOldPrice:setString(oldPrice)
       -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, newPrice)
        self.ui.m_pLabelPrice:setString(newPrice)
        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber( giftItem.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 
    end
   
   
    ---背景
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(info.picBG)
    if sf then
        self.ui.m_sprBg:setSpriteFrame(sf)
    end
    self.rewardId = info.rewardId
    self.giftId = info.giftId
    self.level =  info.level
    dump(self.rewardId,"self.rewardId-----")
    self:getRewardBack()
end
function NewArmyCell:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
		
        local rewardData = arrayToLuaTable(reward)
        for i, v in ipairs(rewardData) do
            v.scale = 1.25
            v.posy = 30
        end
       
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end


function NewArmyCell:onClickBtnBuy()
    local exchangeData = LiBaoController.getInstance():getGoldExchangeItemById( self.giftId)
    local viewClass = Drequire("game.activity.newArmyAct.NewArmyLibaoShowItemView")
    local mylevel =  FunBuildController:call("getInstance"):call("getMainCityLv")
   
    local isCanBuy = mylevel >= tonumber( self.level)
    local view = viewClass:create(exchangeData,isCanBuy)
    PopupViewController:addPopupView(view)
     
end

function NewArmyCell:onEnter()
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function NewArmyCell:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end



return NewArmyCell
