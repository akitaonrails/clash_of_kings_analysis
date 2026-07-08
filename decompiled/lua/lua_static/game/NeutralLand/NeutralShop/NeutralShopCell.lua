local MSG_NEUTRAL_STORE_CHANGE = "msg_neutral_store_change"
-------------------------------------------- NeutralShopCell Start --------------------------------------------
local NeutralShopCell = class("NeutralShopCell", function()
    return cc.Layer:create()
end)

function NeutralShopCell:create(idx)
    local ret = NeutralShopCell.new()
    Drequire("game.NeutralLand.NeutralShop.NeutralShopCell_ui"):create(ret)
    return ret
end

function NeutralShopCell:refreshCell(info , idx)
    self.itemData = info
    local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 80, true)
    self.ui.m_iconNode:addChild(iconBg)
    local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id))
    local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 76, true)
    self.ui.m_iconNode:addChild(icon)

    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "name"))
    self.ui.m_itemName:setString(nameStr)
    -- self.ui.m_expTxt:setString(getLang("9400874")..":"..self.itemData.m_exp)
    self.ui.m_expTxt:setString("")
    self.ui.m_itemPrice:setString(CC_ITOA_K(self.itemData.m_value1))
    self:refreshData()
end

function NeutralShopCell:onEnter()
end

function NeutralShopCell:onExit()
end

function NeutralShopCell:refreshData()
    dump("itemSellCell refreshData ~~~~~~")

    self.ui.m_btnGet:setEnabled(true)
    local count = self.itemData:getBuyCount()
    self.ui.m_buyTxt:setVisible(false)
    local maxNum = self.itemData.m_buy_times_refresh_count 
    local hasBuyNum = self.itemData.m_totalBuy
    if maxNum >0 then
        self.ui.m_buyCountTxt:setString(hasBuyNum.."/"..maxNum)
        if hasBuyNum == maxNum then
            self.ui.m_btnGet:setEnabled(false)
        end
        self.ui.m_buyCountBg:setVisible(true)
        self.ui.m_buyCountTxt:setVisible(true)
    else
        self.ui.m_buyCountBg:setVisible(false)
        self.ui.m_buyCountTxt:setVisible(false)
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local newNeutralScore = playerInfo:getProperty("newNeutralScore")
    if tonumber(newNeutralScore) < tonumber(self.itemData.m_value1) then
        self.ui.m_btnGet:setEnabled(false)
    end
end


function NeutralShopCell:onGetClick()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local function onYes(pObj) self:onYes1(pObj) end
    local handler = self:registerHandler(onYes) 
    local des = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "description"))
    -- des = des.."\n"..getLang("9400874")..":"..self.itemData.m_exp

        -- 积分点数
        local newNeutralScore = playerInfo:getProperty("newNeutralScore") 
        local maxNum = math.floor(newNeutralScore / self.itemData.m_value1)

    local dialog = StoreBuyConfirmDialog:call("showForLua2", 
        CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id)), 
        self.ui.m_itemName:getString(), 
        des,
        self.itemData.m_value1,
        -1,
        handler,
        self.ui.m_iconNode:convertToWorldSpace(cc.p(0,0)),
        WorldResourceType.newNeutralScore)
    if (dialog) then
        local canBuyNum = self.itemData:getBuyCount()
        -- 积分点数
        local newNeutralScore = playerInfo:getProperty("newNeutralScore") 
        local maxNum = math.floor(newNeutralScore / self.itemData.m_value1)

        maxNum = math.min(canBuyNum, maxNum)
        dialog:call("showSliderBar", maxNum)
        self.showDialog = dialog
    end
end

function NeutralShopCell:onYes1(pObj)
    local num = 1
    if (pObj) then
        local cInt = tolua.cast(pObj, "CCInteger")
        if (cInt) then
            num = cInt:getValue()
        end
    end
    CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    self.buyCount = num
    local price = self.itemData.m_value1 * num

    ToolController:call("shopBuyTool",tostring(self.itemData.m_id),num, price, nil)
    registerScriptObserver(self, self.getNotify, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.getErrorCode, MSG_REFREASH_DRAGONTOOL_DATA)
    registerScriptObserver(self, self.getErrorCode, MSG_TOOL_HOT_GET_RETURN)

end

-- 错误数据处理
function NeutralShopCell:getErrorCode()
    dump(" itemSellCell getErrorCode ~~~~~~ ")
    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end
    unregisterScriptObserver(self, MSG_REFREASH_DRAGONTOOL_DATA)
    unregisterScriptObserver(self, MSG_TOOL_HOT_GET_RETURN)
end

-- 购买成功数据处理
function NeutralShopCell:getNotify()
    dump(" itemSellCell getNotify ~~~~~~")
    -- 更新svip点数记商店数据
    local allPrice = self.itemData.m_value1 * self.buyCount
    local addExp = self.itemData.m_exp * self.buyCount

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local newNeutralScore = playerInfo:getProperty("newNeutralScore")
    playerInfo:setProperty("newNeutralScore", newNeutralScore - allPrice)

    local ret = true

    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end

    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self:refreshData()

    CCSafeNotificationCenter:call("postNotification", MSG_NEUTRAL_STORE_CHANGE)
end
-------------------------------------------- NeutralShopCell End --------------------------------------------

return NeutralShopCell