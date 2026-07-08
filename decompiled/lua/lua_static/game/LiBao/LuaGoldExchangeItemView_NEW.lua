local LuaGoldExchangeItemView_NEW = class("LuaGoldExchangeItemView_NEW",
    function()
        return cc.Layer:create() 
    end
)
LuaGoldExchangeItemView_NEW.__index = LuaGoldExchangeItemView_NEW

-- local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")

function LuaGoldExchangeItemView_NEW:ctor(params)
    local  proxy = cc.CCBProxy:create()
    -- self.showType = params.showType or 0
    -- dump(" ~~~ LuaGoldExchangeItemView_NEW ")

    local ccbiUrl = "LuaGoldExchangeItemView_NEW.ccbi"

    local  node  = CCBReaderLoad(ccbiUrl, proxy, self)
    if(nil == node) then
        return
    end
    
    self:addChild(node)
    self.ccbNode = node

    local nodeSize = node:getContentSize()
    node:setPositionY(3)

    self.isBullionPayment = params.isBullionPayment or false

    local itemData = params.itemData

    if  (not itemData.showSubscribe) and  (not self.isBullionPayment)  then 
        self.payButton =    Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_dollerNum ,hideNodeName = "m_dollerNum",parent = self})
    end 
  

    self:setContentSize(cc.size(nodeSize.width, nodeSize.height + 6))
    self:refresh(params)

 


    return self
end

-- function LuaGoldExchangeItemView_NEW:getCurCellSize()
--     return self.cellSize
-- end

function LuaGoldExchangeItemView_NEW:refresh_gold(params)
    local itemData = params.itemData
    self.itemData = itemData
    if itemData.showSubscribe then
        local sprite = CCLoadSprite:call("createSprite", "subscribeIcon.png")
        self.m_iconNode:addChild(sprite)
        self.m_goldNum:setString(getLang("9400581"))
        self.m_dollerNum:setString(getLang("106228"))
        self.m_blueBtn:setVisible(false)
        self.m_hotNode:setVisible(false)
        return
    end
    -- dump(itemData)
    if tonumber(itemData.id) > 0 then
        local list = LiBaoController.getInstance():getGoldExchangeList()
        for i, data in pairs(list) do
            if data.bought then
            elseif data.type == "2" or 
                (data.type == "3" and data.popup_image=="close")
                then
                if data.dollar == itemData.dollar then
                    itemData = data
                end
            end
        end
        self.itemData = itemData
        local tmp = string.gsub(itemData.product_id, "gold_", "")
        local sprid = tonumber(tmp) or 1
        if sprid > 5 then
            sprid = 5
        end

        local sprite = CCLoadSprite:call("createSprite", "Icon_Gold_0"..sprid.."_gold_new.png")
        self.m_iconNode:addChild(sprite)
        local dollar = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_dollerNum:setString(dollar)

        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

        self.m_goldNum:setString(CC_CMDITOA(tonumber(itemData.gold_doller) - tonumber(itemData.price)))
        self.m_hotLabel:setString(getLang("101224"))

        if itemData.type == "2" then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101238"))
            self.m_goldAddNum:setString("+".. CC_CMDITOA(itemData.price))
        elseif itemData.type == "3" then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101237"))
            self.m_goldAddNum:setString("+".. CC_CMDITOA(itemData.price))
        elseif itemData.price > 0 then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101236"))
            self.m_goldAddNum:setString("+".. CC_CMDITOA(itemData.price))
        else
            self.m_blueBtn:setVisible(true)
            self.m_greenBtn:setVisible(false)
            self.m_hotNode:setVisible(false)
            self.m_goldNum:setString(CC_CMDITOA(tonumber(itemData.gold_doller)))
            self.m_goldAddNum:setString("")
            -- self.m_desText:setString(getLang("101238"))
        end
    else
        self.m_hotLabel:setString(getLang("101224"))
        self.m_blueBtn:setVisible(false)
        self.m_greenBtn:setVisible(true)
        self.m_hotNode:setVisible(false)
        self.m_dollerNum:setString(getLang("101026"))
        local analyticID = GlobalDataCtr.getAnalyticID()
        if analyticID == "mycard" then
            local sprite = CCLoadSprite:call("createSprite", "mycard.png")
            sprite:setScale(0.75)
            sprite:setPositionX(5)
            self.m_iconNode:addChild(sprite)
        elseif analyticID == "gash" then
            local sprite = CCLoadSprite:call("createSprite", "cash.png")
            sprite:setScale(0.8)
            sprite:setPositionX(5)
            self.m_iconNode:addChild(sprite)
        end
    end
    self.m_goldAddNum:setPositionX(self.m_goldNum:getPositionX() + self.m_goldNum:getContentSize().width)
end 
function LuaGoldExchangeItemView_NEW:refresh_bullion(params)
    local itemData = params.itemData
    self.itemData = itemData

    -- dump(itemData)
    if tonumber(itemData.id) > 0 then
        local list = LiBaoController.getInstance():getGoldExchangeList()
        for i, data in pairs(list) do
            if data.bought then
            elseif data.type == "2" or 
                (data.type == "3" and data.popup_image=="close")
                then
                if data.bullion_doller == itemData.bullion_doller then
                    itemData = data
                end
            end
        end
        self.itemData = itemData
        local tmp = string.gsub(itemData.product_id, "gold_", "")
        local sprid = tonumber(tmp) or 1
        if sprid > 5 then
            sprid = 5
        end

        local sprite = CCLoadSprite:call("createSprite", "Icon_Bullion_0"..sprid.."_gold_new.png")
        sprite:setScale(0.75)
        self.m_iconNode:addChild(sprite)
        local dollar = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        self.m_dollerNum:setString(dollar)

        if self.payButton then 
            local  bullionPrice = math.ceil(tonumber(itemData.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

        self.m_goldNum:setString(CC_CMDITOA(tonumber(itemData.bullion_doller)))
        self.m_hotLabel:setString(getLang("101224"))
        
        self.m_goldAddNum:setVisible(false)
        if itemData.type == "2" then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101238"))
        elseif itemData.type == "3" then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101237"))
        elseif itemData.price > 0 then
            self.m_blueBtn:setVisible(false)
            self.m_greenBtn:setVisible(true)
            self.m_hotNode:setVisible(true)
            self.m_desText:setString(getLang("101236"))
        else
            self.m_blueBtn:setVisible(true)
            self.m_greenBtn:setVisible(false)
            self.m_hotNode:setVisible(false)
            self.m_goldNum:setString(CC_CMDITOA(tonumber(itemData.gold_doller)))
            -- self.m_desText:setString(getLang("101238"))
        end
    else
        self.m_hotLabel:setString(getLang("101224"))
        self.m_blueBtn:setVisible(false)
        self.m_greenBtn:setVisible(true)
        self.m_hotNode:setVisible(false)
        self.m_dollerNum:setString(getLang("101026"))
        local analyticID = GlobalDataCtr.getAnalyticID()
        if analyticID == "mycard" then
            local sprite = CCLoadSprite:call("createSprite", "mycard.png")
            sprite:setScale(0.75)
            sprite:setPositionX(5)
            self.m_iconNode:addChild(sprite)
        elseif analyticID == "gash" then
            local sprite = CCLoadSprite:call("createSprite", "cash.png")
            sprite:setScale(0.8)
            sprite:setPositionX(5)
            self.m_iconNode:addChild(sprite)
        end
    end
    self.m_goldAddNum:setPositionX(self.m_goldNum:getPositionX() + self.m_goldNum:getContentSize().width)
end 

function LuaGoldExchangeItemView_NEW:refresh(params)
    -- self.itemData = params.itemData
    if self.isBullionPayment then
        self:refresh_bullion(params)
    else
        self:refresh_gold(params)
    end
end

function LuaGoldExchangeItemView_NEW:onClickGreenBtn()
    if self.itemData.showSubscribe then
        require("game.LiBao.NewSubscribe.NewSubscribeMgr").getInstance():OpenView()
    else
        self:doPay()
    end
end

function LuaGoldExchangeItemView_NEW:onClickBlueBtn()
    self:doPay()
end

function LuaGoldExchangeItemView_NEW:doPay()
    if CCCommonUtilsForLua:isFunOpenByKey("anti_addiction") then
        if DataController.AntiAddictionController:checkPayState(self.itemData.dollar, self.itemData.product_id) == false then
            return
        end
	end
    if tonumber(self.itemData.id) > 0 then
        -- LiBaoController.getInstance():callPayment(self.itemData.id)

        local isLibao = LiBaoController.getInstance():IsLibaoByIpCountry(self.itemData.param4)
        local countryData = LiBaoController.getInstance():getIpCountryData()
        local newData = {
            id = self.itemData.id,
            type = self.itemData.type,
            gold_doller = self.itemData.gold_doller,
            dollar = self.itemData.dollar,
            name_doller = self.itemData.name_doller,
            gift = self.itemData.gift,
            item = self.itemData.item,
            percent = self.itemData.percent,
            oldprice = self.itemData.oldprice,
            product_id = self.itemData.product_id,
            bullion_doller = self.itemData.bullion_doller,
            parameters = isLibao and countryData.parameters or ""
        }
        local dict = luaTableToDict(newData)

        local goldExchangeItem = GoldExchangeItem:call("create1", dict)
        PayController:call("getInstance"):call("callPayment", goldExchangeItem)

        if self.itemData.type ~= "1" then
            PopupViewController:call("removeAllPopupView")
        end
    else
        local newData = {
            id = "-1",
            type = "",
            gold_doller = "",
            dollar = "",
            name_doller = "",
            gift = "",
            item = "",
            percent = "",
            oldprice = "",
            product_id = "",
        }
        local dict = luaTableToDict(newData)

        local goldExchangeItem = GoldExchangeItem:call("create1", dict)
        PayController:call("getInstance"):call("callPayment", goldExchangeItem)
    end
end

return LuaGoldExchangeItemView_NEW