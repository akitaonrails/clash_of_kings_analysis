local LimitedPointExchangeCell =class("LimitedPointExchangeCell",cc.TableViewCell)

function LimitedPointExchangeCell:create()
    local ret = LimitedPointExchangeCell.new()
    Drequire("game.activity.LimitedPointExchange.LimitedPointExchangeCell_ui"):create(ret)
    return ret
end

function LimitedPointExchangeCell:onEnter()
    self.ctrl =require("game.activity.LimitedPointExchange.LimitedPointExchangeMgr").getInstance()
    self.shopData={}
end

function LimitedPointExchangeCell:onExit()
    unregisterScriptObserver(self, 'LimitedPointExchange_buy')
end

function LimitedPointExchangeCell:buyItem(ref)
    local data = dictToLuaTable(ref)
    if data.shopId == self.shopData.id then
        self.ctrl:reqBuy(self.shopData.id,tonumber(data.count))
        --重点检查刷新逻辑是否关闭
    end
end

function LimitedPointExchangeCell:refreshCell(info ,idx)
    self.info =info
    for i =1,3 do 
        local data = info[i]
        self.ui["m_node"..i]:setVisible(data ~= nil)
        if data then
            local iconNode =self.ui["m_nodeItem"..i]
            iconNode:removeAllChildren()
            local itemData ={type = 0 ,itemId = data.itemId}
            LibaoCommonFunc.createItemInfoShow(itemData,iconNode, 76, nil, nil, nil, true)
    
            if data.itemNum then
                self.ui["m_lbCount"..i]:setString("x"..tostring(data.itemNum))--商品数量
            else
                self.ui["m_lbCount"..i]:setString("x1")
            end

            self.ui["m_lbBtn"..i]:setString(getLang("9461825").."x"..tostring(data.price))

            local str =string.join("",tostring(data.alreadyBuyTimes),"/",tostring(data.buyTimes))
            self.ui["m_lbLimited"..i]:setString(str)
            self.ui["m_lbLimited"..i]:setColor(cc.c3b(214,166,93))
            if data.poolType =="1" then
                self.ui["m_kuangSpr"..i]:setVisible(true)
            elseif data.poolType =="0" then
                self.ui["m_kuangSpr"..i]:setVisible(false)
            end
            self.ui["m_kuangSpr"..i]:removeAllChildren()
            for j=0,2 do
                local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
                particle:setScale(1.2)
                --particle:setLife(4)
                self.ui["m_kuangSpr"..i]:addChild(particle, -1)
            end

            self.ui["m_btnEx"..i]:setEnabled(true)
            if data.buyTimes ==data.alreadyBuyTimes then
                self.ui["m_btnEx"..i]:setEnabled(false)
            end
        end    
    end
end

function LimitedPointExchangeCell:onClickBtnExchange1()
    local shopData =self.info[1]
    self:onClickBtnExchange(shopData)
end
function LimitedPointExchangeCell:onClickBtnExchange2()
    local shopData =self.info[2]
    self:onClickBtnExchange(shopData)
end
function LimitedPointExchangeCell:onClickBtnExchange3()
    local shopData =self.info[3]
    self:onClickBtnExchange(shopData)
end

function LimitedPointExchangeCell:onClickBtnExchange(shopData)
    self.shopData =shopData
    registerScriptObserver(self, self.buyItem, 'LimitedPointExchange_buy')
    local price =tonumber(shopData.price)

    local count =tonumber(self.ctrl.integral)
    local maxBuyMoney =math.max(1,math.floor(count / price))
    local realCanBuy =math.max(0,math.floor(count / price))
    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId =shopData.itemId
    local maxNum =atoi(shopData.buyTimes-shopData.alreadyBuyTimes)
    if maxNum == -1 then
        params.maxNum =maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end

    local max =tonumber(shopData.buyTimes or "1")
    params.maxNum = math.min(max, params.maxNum)
    params.messagePosted = 'LimitedPointExchange_buy'
    --params.priceType =shopData.itemType--关注一波，查后删除
    params.singlePoint = price
    params.id = shopData.id
    params.hasNum = count
    params.iconNum = atoi(shopData.itemNum)

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)
    if maxNum ==0 then
        view.ui.m_useBtn:setEnabled(false)
    end
end

return LimitedPointExchangeCell