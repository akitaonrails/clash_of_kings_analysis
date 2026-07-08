local MSG_DRAGON_STORE_CHANGE = "msg_dragon_store_change"
-------------------------------------------- DragonShopCell Start --------------------------------------------
local DragonShopCell = class("DragonShopCell", function()
    return cc.Layer:create()
end)

function DragonShopCell:create(idx)
    local ret = DragonShopCell.new()
    Drequire("game.dragon.DragonShopCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    ret.ui.m_touchlayer:setSwallowsTouches(false)
    return ret
end

function DragonShopCell:refreshCell(info , idx)
    self.itemData = info
    self.touchFunc = info.touchFunc
    self.parent = info.parent

    local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
    CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 80, true)
    self.ui.m_iconNode:addChild(iconBg)
    local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id))
    local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 76, true)
    self.ui.m_iconNode:addChild(icon)

    local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(self.itemData.m_item_id), "name"))
    self.ui.m_itemName:setString(nameStr)
    self.ui.m_expTxt:setString("")
    self.ui.m_itemPrice:setString(CC_ITOA_K(self.itemData.m_value_item_num))
    self.m_toolNum = 0
    if self.itemData.m_value_item then
        if tonumber(self.itemData.m_value_item) == 211095 then -- blue
            self.ui.m_priceLogRed:setVisible(false)
            self.ui.m_priceLogBlue:setVisible(true)
        elseif tonumber(self.itemData.m_value_item) == 211095 then -- red
            self.ui.m_priceLogRed:setVisible(true)
            self.ui.m_priceLogBlue:setVisible(false)
        end
        local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemData.m_value_item))
        if toolInfo == nil then
            MyPrint("DragonShopView initUI fail with itemId "..tostring(redItemId))
        else
            self.m_toolNum = toolInfo:call("getCNT")
        end
    end
    self:refreshData()
end

function DragonShopCell:onEnter()
end

function DragonShopCell:onExit()
end

function DragonShopCell:refreshData()
    self.ui.m_btnGet:setEnabled(true)
    local count = self.itemData:getBuyCount()
    self.ui.m_buyTxt:setVisible(false)
    local maxNum = self.itemData.m_buy_times_daily 
    local hasBuyNum = self.itemData.m_todayBuy
    if self.itemData.m_buy_times > 0 then
        -- 总共购买次数存在，则更新可购买数据
        maxNum = self.itemData.m_buy_times
        hasBuyNum = self.itemData.m_totalBuy
    end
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
    if tonumber(self.m_toolNum) < tonumber(self.itemData.m_value_item_num) then
        self.ui.m_btnGet:setEnabled(false)
    end
end

function DragonShopCell:onGetClick()
    local function onYes(pObj) self:onYes1(pObj) end
    local handler = self:registerHandler(onYes) 
    local des = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "description"))

    local dialog = StoreBuyConfirmDialog:call("showForLua2", 
        CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id)), 
        self.ui.m_itemName:getString(), 
        des,
        tonumber(self.itemData.m_value_item_num),
        -1,
        handler,
        self.ui.m_iconNode:convertToWorldSpace(cc.p(0,0)),
        tonumber(self.itemData.m_value_item))
    if (dialog) then
        local canBuyNum = self.itemData:getBuyCount()
        local maxNum = math.floor(self.m_toolNum / self.itemData.m_value_item_num )
        maxNum = math.min(canBuyNum, maxNum)
        dialog:call("showSliderBar", maxNum)
        self.showDialog = dialog
    end
end

function DragonShopCell:onYes1(pObj)
    local num = 1
    if (pObj) then
        local cInt = tolua.cast(pObj, "CCInteger")
        if (cInt) then
            num = cInt:getValue()
        end
    end
    CCSafeNotificationCenter:call("postNotification", MSG_BUY_CONFIRM_OK_WITHOUT_TWEEN)
    local price = self.itemData.m_value_item_num * num
    ToolController:call("shopBuyTool",tostring(self.itemData.m_id),num, price, nil)
    registerScriptObserver(self, self.getNotify, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.getErrorCode, MSG_REFREASH_DRAGONTOOL_DATA)
    registerScriptObserver(self, self.getErrorCode, MSG_TOOL_HOT_GET_RETURN)

end

-- 错误数据处理
function DragonShopCell:getErrorCode()
    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end
    unregisterScriptObserver(self, MSG_REFREASH_DRAGONTOOL_DATA)
    unregisterScriptObserver(self, MSG_TOOL_HOT_GET_RETURN)
end

-- 购买成功数据处理
function DragonShopCell:getNotify()
    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self:refreshData()
    CCSafeNotificationCenter:call("postNotification", MSG_DRAGON_STORE_CHANGE)
end

function DragonShopCell:onTouchBegan(x, y)
    self.touchItem = nil
    if touchInside(self.parent, x, y) and touchInside(self.ui.m_touchlayer, x, y) then
        self.touch_x = x
        self.touch_y = y
        self.touchItem = self.itemData.m_item_id
        self.touchFunc(true, self.touchItem, x, y)
    end
    return true
end

function DragonShopCell:onTouchMoved(x, y)
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function DragonShopCell:onTouchEnded(x, y)
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end
-------------------------------------------- DragonShopCell End --------------------------------------------

return DragonShopCell