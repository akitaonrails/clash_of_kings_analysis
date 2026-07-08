
--圣诞特惠商店cell
local ChristmasSale2021ShopCell = class("ChristmasSale2021ShopCell", function()
    return CCTableViewCell:new() 
end)
function ChristmasSale2021ShopCell:initCell()
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
   
end
function ChristmasSale2021ShopCell:create()
    local view = ChristmasSale2021ShopCell.new()
    Drequire("game.activity.ChristmasSale2021.ChristmasSale2021ShopCell_ui"):create(view, 0)
    view:initCell()
    return view
end


function ChristmasSale2021ShopCell:refreshCell( infos )
    self.shopId = ""
    self.infos = infos
    for i=1,4 do
        local info = infos[i]
        self.ui["m_node"..i]:setVisible(info ~= nil)
        if info then
           self.ui["m_nodeItem"..i]:removeAllChildren()
           local itemData = {type = 0,itemId = info.itemId}
           LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodeItem"..i], 80, nil, nil, nil, true)

           CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnEx"..i], info.needPoints)
           local  limitTimes = tonumber(info.limitTimes)
           local  curTimes = tonumber(info.curTimes)
           self.ui["m_btnEx"..i]:setEnabled(self.ctrl.curPoints >= tonumber(info.needPoints) and ( limitTimes == -1 or curTimes < limitTimes))

           local lbLimit = self.ui["m_lbLimit"..i]
           local lbCur = self.ui["m_lbCur"..i]
           lbLimit:setVisible(limitTimes > 0)
           lbCur:setVisible(limitTimes > 0)
           if limitTimes > 0 then
            --限购
                lbLimit:setString("/"..info.limitTimes)
                lbCur:setString(info.curTimes)
                lbCur:setPositionX(lbLimit:getPositionX() - lbLimit:getContentSize().width)
                local color = tonumber(info.limitTimes) >  tonumber(info.curTimes) and ccc3(255,255,255) or ccc3(255,0,0)
                lbCur:setColor(color)
           end 


        end
    end
end

function ChristmasSale2021ShopCell:onClickBtnExchange(pSender, event)
     local tag = pSender:getTag()
     if tag < 1 or tag > 4 then return end
     local info = self.infos[tag]
     if not info then return end
     --弹出通用兑换界面
    
    local price = tonumber(info.needPoints)
    local count = self.ctrl.curPoints
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))

    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = info.itemId
    local maxNum = tonumber(info.limitTimes)
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        maxNum = maxNum - tonumber(info.curTimes)
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    
   
    params.messagePosted = "ChristmasSale2021Shop_BuyConfirm"
    -- params.priceType = comumeItemID
    params.singlePoint = price
  
    params.id = info.index
    params.hasNum = count
    params.moneyTxt= getLang("133114")
    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)
     self.shopId = info.index
     self.order = info.order
end
function ChristmasSale2021ShopCell:exchangeItem(ref)
    local data = dictToLuaTable(ref)
    if data.shopId == self.shopId then
        
        self.ctrl:reqExchange(tonumber(data.shopId),data.count, self.order)
    end
  
end

function ChristmasSale2021ShopCell:onEnter()
    registerScriptObserver(self, self.exchangeItem, "ChristmasSale2021Shop_BuyConfirm")
end

function ChristmasSale2021ShopCell:onExit()
    unregisterScriptObserver(self, "ChristmasSale2021Shop_BuyConfirm")
end



return ChristmasSale2021ShopCell
