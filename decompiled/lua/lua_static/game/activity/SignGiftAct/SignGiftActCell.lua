--7日签到好礼界面

local SignGiftActCell = class("SignGiftActCell", function () return CCTableViewCell:new() end)
function SignGiftActCell:create()
    local cell = SignGiftActCell.new()
    Drequire("game.activity.SignGiftAct.SignGiftActCell_ui"):create(cell, 0)
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = cell.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = cell.ui})
    return cell
end
function SignGiftActCell:ctor()
    self.ctrl = require("game.activity.SignGiftAct.SignGiftActCtr"):getInstance()
    self.dialogs = {"9461831","9461832","9461833","9461834","9461835","9461836","9461837"}
end

function SignGiftActCell:refreshCell(day, idx)
    local info = self.ctrl.daysData[day]
    self.info = info
    self.index = idx + 1
    --是否过期
    local curDay = self.ctrl:getCurDay()
    self.ui.m_lbDay:setString(getLang(self.dialogs[day]) )
   
    self.ui.m_guoqiFree:setVisible(curDay > day and info.freeReceive == "0")
    self.ui.m_guoqiPay:setVisible(curDay > day and info.state == "0")
    
    local freeRewards = arrayToLuaTable( GlobalData:call("getCachedRewardData", info.freeRewardId))
    for i,v in ipairs(freeRewards) do
        v.isGet = info.freeReceive == "1"
    end
    self.ui:setTableViewDataSource("m_tbFree",freeRewards)
    local payRewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", info.payRewardId))
    for i,v in ipairs(payRewards) do
        v.isGet = info.payReceive == "1"
        v.isBuy = info.state == "1"
    end
    self.ui.m_sprSelect:setVisible( curDay == day)
    self.ui:setTableViewDataSource("m_tbPay",payRewards)
    self.ui.m_btnReward:setEnabled(info.freeReceive == "0")
    local isRewardVisible = curDay == day and info.freeReceive == "0"
    self.ui.m_btnReward:setVisible(isRewardVisible)
    self.ui.m_nodeFree:setScale(isRewardVisible and 0.7 or 0.8)
    self.ui.m_tbFree:setPositionY(isRewardVisible and 25 or 0)
    self.ui.m_btnBuy:setEnabled(info.payReceive == "0")
    local isBuyVisible =  (curDay >= day and info.state == "1" and info.payReceive == "0") or (curDay == day and info.state == "0")
    self.ui.m_btnBuy:setVisible(isBuyVisible)
    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local goldItem = GoldExchangeList[info.exchangeId]       
    local price =goldItem and  LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id) or ""
    local buyTxt = info.state == "0" and price or getLang("9480101")
 --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, buyTxt)
    self.ui.m_pLabelPrice:setString(buyTxt)
    if self.payButton then
        if  info.state == "0" then 
            self.payButton:setString(math.ceil(tonumber( goldItem.dollar or 0)))
        else 
            self.payButton:setString(buyTxt,false)
        end 
       
    end 
    self.ui.m_nodePay:setScale(isBuyVisible and 0.7 or 0.8)
    self.ui.m_tbPay:setPositionY(isBuyVisible and 25 or 0)
end

function SignGiftActCell:onEnter(  )
   
end
function SignGiftActCell:onExit(  )
  
end
-- 点击领取
function SignGiftActCell:onClickBtnReward()
    self.ui.m_btnReward:setEnabled(false)
    self.ctrl:reqReward( "1",self.info.day  )
end
-- 点击购买
function SignGiftActCell:onClickBtnBuy()	
    self.ui.m_btnBuy:setEnabled(false)
    if self.info.state == "1" then
        --已购买
        self.ctrl:reqReward( "2",self.info.day  )
    else
        LiBaoController.getInstance():callPayment(self.info.exchangeId )
    end
end

return SignGiftActCell