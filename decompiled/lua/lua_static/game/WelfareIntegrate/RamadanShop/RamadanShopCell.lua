local RamadanShopCell =class("RamadanShopCell",cc.TableViewCell)

function RamadanShopCell:create()
    local ret = RamadanShopCell.new()
    ret.ctrl = require("game.WelfareIntegrate.RamadanShop.RamadanShopController").getInstance()
    Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopCell_ui"):create(ret)
    return ret
end

function RamadanShopCell:onEnter()
    self.ctrl = require("game.WelfareIntegrate.RamadanShop.RamadanShopController").getInstance()
    self.prices = {}
    self.shopData={}


end

function RamadanShopCell:onExit()
    unregisterScriptObserver(self, 'MSG_RamadanShop_buy')
end

function RamadanShopCell:buyItem(ref)
    local data = dictToLuaTable(ref)
    if data.shopId == self.shopData.targetId then
        self.ctrl:reqBuy("131",self.shopData.targetId,tonumber(data.count))
    end
end

function RamadanShopCell:refreshCell(info ,idx)
    self.info = info
    self.comumeItemID = 0
    self.comumeItemPic = nil
    for i =1,2 do
        local data = info[i]
        self.ui["m_node"..i]:setVisible(data ~= nil)
        if data then
            local tinfo = ToolController:call("getToolInfoForLua", atoi(data.itemId))
            if tinfo then
                local name = tinfo:call("getName")
                self.ui["m_nameLabel"..i]:setString(name)
                self.ui["m_nameLabel"..i]:setColor(cc.c3b(236,220,170))
            end

            local iconNode =self.ui["m_iconNode"..i]
            iconNode:removeAllChildren()
            local itemData ={type = 0 ,itemId = data.itemId}
            LibaoCommonFunc.createItemInfoShow(itemData,iconNode, 76, nil, nil, nil, true)
            -- if i ==1 then
            --     self.ui.m_itemNum1:setString(data.itemNum)
            -- end
            if data.itemNum then
                self.ui["m_itemNum"..i]:setString("x"..data.itemNum)--商品数量
            else
                self.ui["m_itemNum"..i]:setString("x1")
            end
            self.ui["m_lbPrice"..i]:setString(data.price or"10")--价格
            self.ui["m_limitNum"..i]:setVisible(tonumber(data.buyTimes) > 0)--可购买次数
            local usePic = CCCommonUtilsForLua:call("getIcon", tostring(data.currId))
            self.comumeItemID = atoi(data.currId)
            self.comumeItemPic = usePic
            local spr = CCLoadSprite:call("createSprite",usePic)
            if spr then
                spr:setScale(0.5)
                self.ui["m_itemNode"..i]:removeAllChildren()
                self.ui["m_itemNode"..i]:addChild(spr)
                self.ctrl:cellAddSp(spr)
            end

            if tonumber(data.buyTimes) > 0  then
                self.ui["m_limitNum"..i]:setString(table.concat({data.alreadyBuyTimes,"/",data.buyTimes}))
            end
       
        end

    end
end

function RamadanShopCell:onBuyButtonClick1()
    local shopData = self.info[1]
    self:onBuyButtonClick(shopData)
end

function RamadanShopCell:onBuyButtonClick2()
    local shopData = self.info[2]
    self:onBuyButtonClick(shopData)
end

function RamadanShopCell:onBuyButtonClick(shopData)
    self.shopData =shopData
    registerScriptObserver(self, self.buyItem, 'MSG_RamadanShop_buy')
    local price = tonumber(shopData.price)

    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.costItem))
    if tinfo then
        self.ownGold = tinfo:call("getCNT")
    else
        self.ownGold = 0
    end
    local count = self.ownGold
    local maxBuyMoney = math.max(1, math.floor(count / price))
    local realCanBuy = math.max(0, math.floor(count / price))
    local StoreBuyConfirmDialogForLua = Drequire("game.CommonPopup.StoreBuyConfirmDialogForLua")
    local params = {}
    params.itemId = shopData.itemId
    local maxNum = atoi(shopData.buyTimes-shopData.alreadyBuyTimes)
    if maxNum == -1 then
        params.maxNum = maxBuyMoney
    else
        params.maxNum = math.min(maxNum, maxBuyMoney)
    end
    local max = tonumber(shopData.buyTimes or '1')
    params.maxNum = math.min(max, params.maxNum)
    params.messagePosted = 'MSG_RamadanShop_buy'
    params.priceType = shopData.itemType
    params.singlePoint = price
    params.priceType = self.comumeItemID or 0
    params.moneyIcon = self.comumeItemPic or 'blankFrame.png'
    params.id = shopData.targetId
    params.hasNum = count
    params.iconNum = atoi(shopData.itemNum)

    local view = StoreBuyConfirmDialogForLua:create(params)
    PopupViewController:addPopupView(view)
    view.ui.m_useBtn:setEnabled(realCanBuy > 0)
    if maxNum ==0 then
        view.ui.m_useBtn:setEnabled(false)
    end
end

return RamadanShopCell