-- local AdCellSize = cc.size(640, 570)
local VipStoreItemCell = class("VipStoreItemCell", function()
    return CCTableViewCell:new()
end)

local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
local MSG_REFREASH_DRAGONTOOL_DATA = "msg_refreash_dragontool_data"

local VipStoreController = require("game.Vip.VipStoreController")
---------------------------- itemSellCell start ----------------------------
local ItemSellcellSize = cc.size(640, 110)
local ItemSellcell = class("ItemSellcell",
    function()
        return cc.Layer:create() 
    end
)
ItemSellcell.__index = ItemSellcell

function ItemSellcell:ctor(param, curLevel, itemType)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_VipStoreBuffCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("VipStoreItemCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)
    self.itemData = param
    self.itemType = itemType or 1
    self.curLevel = curLevel
    registerNodeEventHandler(self)
    self:initData()
end

function ItemSellcell:initData()
    if self.itemType == 1 then
        local tbl = {itemId = self.itemData.m_item_id, type = 0, num = 1}
        LibaoCommonFunc.createItemInfoShow(tbl, self.m_iconNode, 80, self.m_itemName)
    else
        local iconBg = CCLoadSprite:call("createSprite", CCCommonUtilsForLua:call("getToolBgByColor", 5))
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 80, true)
        self.m_iconNode:addChild(iconBg)

        local pic = CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id))
        local icon = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType.CCLoadSpriteType_RESOURCE)
        CCCommonUtilsForLua:setSpriteMaxSize(icon, 76, true)
        self.m_iconNode:addChild(icon)

        local nameStr = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "name"))
        self.m_itemName:setString(nameStr)
    end
    self.m_expTxt:setString(getLang("9400874")..":"..self.itemData.m_exp)

    self.m_itemPrice:setString(CC_ITOA_K(self.itemData.m_value1))
    
    self:refreshData()
end

function ItemSellcell:refreshData()
    dump("itemSellCell refreshData ~~~~~~")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipShop_level = playerInfo:getProperty("svipShop_level")

    -- 根据数据刷新界面显示的部分
    if svipShop_level < self.curLevel then
        self.m_buyTxt:setVisible(false)
        self.m_buyNode:setVisible(true)
        self.m_btnGet:setEnabled(false)
        self.m_buyCountBg:setVisible(false)
        self.m_buyCountTxt:setVisible(false)
    else
        self.m_btnGet:setEnabled(true)
        local count = self.itemData:getBuyCount()
        if self.itemType == 1 then
            self.m_buyTxt:setVisible(false)
            self.m_buyNode:setVisible(true)
            local maxNum = self.itemData.m_buy_times_daily 
            local hasBuyNum = self.itemData.m_todayBuy
            if self.itemData.m_buy_times > 0 then
                -- 总共购买次数存在，则更新可购买数据
                maxNum = self.itemData.m_buy_times
                hasBuyNum = self.itemData.m_totalBuy
            end
            if maxNum >0 then
                self.m_buyCountTxt:setString(hasBuyNum.."/"..maxNum)
                if hasBuyNum == maxNum then
                    self.m_btnGet:setEnabled(false)
                end
                self.m_buyCountBg:setVisible(true)
                self.m_buyCountTxt:setVisible(true)
            else
                self.m_buyCountBg:setVisible(false)
                self.m_buyCountTxt:setVisible(false)
            end
            -- if count ~= 9999999 then
            --     -- 显示可买数量，确定有购买限制
            --     self.m_buyCountBg:setVisible(true)
            --     self.m_buyCountTxt:setVisible(true)
            --     -- 先设置为当日购买数量
            --     local maxNum = self.itemData.m_buy_times_daily 
            --     local hasBuyNum = self.itemData.m_todayBuy
            --     if self.itemData.m_buy_times > 0 then
            --         -- 总共购买次数存在，则更新可购买数据
            --         -- local tmp = self.itemData.m_buy_times - self.itemData.m_totalBuy
            --         -- if maxNum == 0 or tmp < maxNum then
            --         --     maxNum = tmp
            --         -- end
            --         maxNum = self.itemData.m_buy_times
            --         hasBuyNum = self.itemData.m_totalBuy
            --     end
                
            --     self.m_buyCountTxt:setString(hasBuyNum.."/"..maxNum)
            --     -- local txtSize = self.m_buyCountTxt:getContentSize()
            -- elseif count == 0 then
            --     self.m_btnGet:setEnabled(false)
            -- else
            --     self.m_buyCountBg:setVisible(false)
            --     self.m_buyCountTxt:setVisible(false)
            -- end
        else
            -- buff
            if count > 0 then
                self.m_buyTxt:setVisible(false)
                self.m_buyNode:setVisible(true)
            else
                self.m_buyTxt:setVisible(true)
                self.m_buyTxt:setString(getLang("9400880"))
                self.m_buyNode:setVisible(false)
            end
            self.m_buyCountBg:setVisible(false)
            self.m_buyCountTxt:setVisible(false)
        end
    end
end

function ItemSellcell:onEnter()
end
function ItemSellcell:onExit()
    GameController:call("getInstance"):call("removeWaitInterface")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, MSG_REFREASH_DRAGONTOOL_DATA)
    unregisterScriptObserver(self, MSG_TOOL_HOT_GET_RETURN)
    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end
end

function ItemSellcell:onGetClick()
    -- if not self.m_btnGet:isVisible(true) then
    --     return
    -- end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

    local function onYes(pObj) self:onYes1(pObj) end
    local handler = self:registerHandler(onYes) 

    local des = getLang(CCCommonUtilsForLua:call("getPropById", self.itemData.m_item_id, "description"))
    des = des.."\n"..getLang("9400874")..":"..self.itemData.m_exp

    local dialog = StoreBuyConfirmDialog:call("showForLua2", 
        CCCommonUtilsForLua:call("getIcon", tostring(self.itemData.m_item_id)), 
        self.m_itemName:getString(), 
        des,
        self.itemData.m_value1,
        -1,
        handler,
        self.m_iconNode:convertToWorldSpace(cc.p(0,0)),
        WorldResourceType.svipPoint)

    if (dialog) then
        local canBuyNum = self.itemData:getBuyCount()
        local SVIPPoint = playerInfo:getProperty("SVIPPoint") - VipUtil:call("getMaxSpoint")
        local maxNum = math.floor(SVIPPoint / self.itemData.m_value1)

        maxNum = math.min(canBuyNum, maxNum)
        dialog:call("showSliderBar", maxNum)
        self.showDialog = dialog
    end
end

function ItemSellcell:onYes1(pObj)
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
    if self.itemType == 1 then 
        --标记今天买过svip商店道具
        require("game.tipsEvent.TipsEventManager"):signHaveDoneToday("TipsEvent_Svip_Store") 
    end 
    registerScriptObserver(self, self.getNotify, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.getErrorCode, MSG_REFREASH_DRAGONTOOL_DATA)
    registerScriptObserver(self, self.getErrorCode, MSG_TOOL_HOT_GET_RETURN)

end

-- 错误数据处理
function ItemSellcell:getErrorCode()
    dump(" itemSellCell getErrorCode ~~~~~~ ")
    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end
    -- GameController:call("getInstance"):call("removeWaitInterface")
    unregisterScriptObserver(self, MSG_REFREASH_DRAGONTOOL_DATA)
    unregisterScriptObserver(self, MSG_TOOL_HOT_GET_RETURN)
end

-- 购买成功数据处理
function ItemSellcell:getNotify()
    dump(" itemSellCell getNotify ~~~~~~")
    -- 更新svip点数记商店数据
    local allPrice = self.itemData.m_value1 * self.buyCount
    local addExp = self.itemData.m_exp * self.buyCount

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local SVIPPoint = playerInfo:getProperty("SVIPPoint")
    playerInfo:setProperty("SVIPPoint", SVIPPoint - allPrice)

    local ret = VipStoreController.setSvipStoreExp(addExp)

    if self.showDialog then
        self.showDialog:call("closeSelf")
        self.showDialog = nil
    end

    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    self:refreshData()

    -- 通知主界面商店信息刷新
    CCSafeNotificationCenter:call("postNotification", MSG_VIP_STORE_CHANGE, CCBool:create(ret))
end
---------------------------- itemSellCell ended ----------------------------
function VipStoreItemCell:create(param)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_VipStoreLineCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("VipStoreItemCell loadccb Lua_GoldAdCommonCell error")
        return false
    end

    self:addChild(nodeccb)
    self.itemType = param.itemType or 1

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.m_touchlayer:setSwallowsTouches(false)
    self.listPosY = self.m_itemList:getPositionY()

    self.touchOpen = param.touchOpen
    self.nodeccb = nodeccb
    self.touchCellFunc = param.touchCellFunc
    self.parentNode = param.parent
    self:refresh(param)
    --初始化界面
    return self
end

function VipStoreItemCell:refresh(param)
    self.cellIndex = param.index
    self.itemData = param.itemData
    -- self.openState = param.openState
    self.line_title:setString(getLang("9400879",self.itemData.curLevel))
    self.m_itemList:removeAllChildren()
    local height = 0
    if self.itemData.openState then
        -- 展开状态
        local sellItems = self.itemData.sellItems
        local x = 0
        for i = 1, #sellItems do
            height = height - ItemSellcellSize.height
            local item = sellItems[i]
            if item then
                local cell = ItemSellcell.new(item, self.itemData.curLevel, self.itemType)
                self.m_itemList:addChild(cell)
                cell:setPosition(cc.p(0, height))
            end
        end

        self.m_touchList:setContentSize(cc.size(ItemSellcellSize.width, 0 - height))
        self.m_turnSign:setRotation(0)
    else
        self.m_touchList:setContentSize(cc.size(ItemSellcellSize.width, 10))
        self.m_turnSign:setRotation(-90)
    end

    self.nodeccb:setPosition(cc.p(0, 0 - self.listPosY - height))
end

-- 更新礼包显示时间
function VipStoreItemCell:updateLibaoTime()

end

function VipStoreItemCell:update()
end

function VipStoreItemCell:touchItemCell(x, y)
    if touchInside(self.m_touchList, x, y) then
        dump("VipStoreItemCell:touchItemCell touch true ~~~~~~~~~~ ")
    end
    if self.itemData.openState and touchInside(self.m_touchList, x, y) then
        local pos = self.m_itemList:getParent():convertToNodeSpace(cc.p(x,y))
        local height = 0 - pos.y + self.listPosY
        local num = math.floor(height / ItemSellcellSize.height)
        if num >= 0 and num <= #self.itemData.sellItems then
            return num
        end
    end

    return nil
end

function VipStoreItemCell:onTouchBegan(x, y)
    self.touchType = nil
    self.touchX = x
    self.touchY = y
    if not self:isVisible(true) then
        return false
    end

    if self.parentNode and not touchInside(self.parentNode, x, y) then
        return false
    elseif touchInside(self.m_touchlayer, x, y) then
        self.touchType = 100
        return true
    else
        local index = self:touchItemCell(x, y)
        if index then
            self.touchType = index
            local itemData = self.itemData.sellItems[self.touchType + 1]
            local des = getLang(CCCommonUtilsForLua:call("getPropById", itemData.m_item_id, "description"))
            des = des.."\n"..getLang("9400874")..":"..itemData.m_exp
            local name = getLang(CCCommonUtilsForLua:call("getPropById", itemData.m_item_id, "name"))
            
            self.touchCellFunc(true, name, des, cc.p(c, y))
            return true
        end
    end
end

function VipStoreItemCell:onTouchMoved(x, y)
    if self.touchType then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 150 then
            self.touchType = nil
            self.touchCellFunc(false)
        end
    end
end

function VipStoreItemCell:onTouchEnded(x, y)
    if self.touchType == 100 and touchInside(self.m_touchlayer, x, y) then
        self.itemData.openState = not self.itemData.openState
        self.touchOpen(self.cellIndex)
    elseif self.touchType and self.touchType == self:touchItemCell(x, y) then
        
    end
    self.touchCellFunc(false)
end
return VipStoreItemCell

