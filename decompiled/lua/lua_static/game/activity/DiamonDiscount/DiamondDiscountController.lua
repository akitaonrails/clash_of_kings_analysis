-------------------------------------------------------------------
local DiamondMainMsg = "diamondmall.openUI"
local DiamondMainCmd = class("DiamondMainCmd", LuaCommandBase)
function DiamondMainCmd.create(callBack)
    local ret = DiamondMainCmd.new()
    ret.callbackFun = callBack
    ret:initWithName(DiamondMainMsg)
    return ret
end

function DiamondMainCmd:handleReceive(dict)
    -- dump("DiamondMainCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "DiamondMainCmd:handleReceive+++ ", 10)
    if self.callbackFun then 
    	self.callbackFun(tbl)
    end
    return true
end

------------------------------------------------------------------
local DiamondRefreshMsg = "diamondmall.refresh"
local DiamondRefreshCmd = class("DiamondRefreshCmd", LuaCommandBase)
function DiamondRefreshCmd.create(callBack)
    local ret = DiamondRefreshCmd.new()
    ret.callbackFun = callBack
    ret:initWithName(DiamondRefreshMsg)
    return ret
end

function DiamondRefreshCmd:handleReceive(dict)
    -- dump("DiamondRefreshCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "DiamondRefreshCmd:handleReceive+++ ", 10)
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end

--------------------------------------------------------------------
local DiamondBuyMsg = "diamondmall.buy"
local DiamondBuyCmd = class("DiamondBuyCmd", LuaCommandBase)
function DiamondBuyCmd.create(ids,callBack)
    local ret = DiamondBuyCmd.new()
    ret.callbackFun = callBack
    ret:initWithName(DiamondBuyMsg)
    ret:putParam("items", CCString:create(ids))
    return ret
end

function DiamondBuyCmd:handleReceive(dict)
    -- dump("DiamondBuyCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "DiamondBuyCmd:handleReceive+++ ", 10)
    if self.callbackFun then 
        self.callbackFun(tbl)
    end
    return true
end
------------------------------------------------------------------------------


local DiamondDiscountController = class("DiamondDiscountController")
local _diamondDiscountController = _diamondDiscountController or nil
local item_state_not_selected = 0
local item_state_selected = 1
function DiamondDiscountController:ctor()
    -- dump("DiamondDiscountController:ctor+++")
    self.maxBuyTimes = 9
    self.maxBuyCountOneTime = 3
    self.refreshedTimes = 0
    self.buyTimesLeft = 0
    self.tblBuyDiscount = {}
    self.tblRefreshCost = {}
    self.tblSelectedItemsData = {}
    self.tblSelectedItems = {}
end

function DiamondDiscountController.getInstance()
    if not _diamondDiscountController then 
        _diamondDiscountController=DiamondDiscountController.new()
    end
    return _diamondDiscountController
end 

--  <ItemSpec id="diamond_discount_mall" k1="1;10|2;20|3;30|4;40|5;50" k2="1;0|2;0|3;30|4;40|5;50" k3="10" k4="12"/>
-- K1 折扣比例,5;50表示选择5个时折扣为50%
-- K2 刷新消耗,5;50表示第5次刷新是需要50钻石
-- K3 最大购买次数
-- K4 每次出现多少个道具
function DiamondDiscountController:initConfigData(dict)
    -- dump(dict,"DiamondDiscountController:initConfigData+++")
    if not dict then 
        return 
    end
    local params = dict:objectForKey("diamond_discount_mall")
    if params then
        local tbl = dictToLuaTable(params)
        -- dump(tbl, "diamond_discount_mall initConfigData+++")
        local k1 = tbl.k1
        local tblDiscountPercent = string.split(k1, '|')
        for k,v in pairs(tblDiscountPercent) do 
            local pair = string.split(v, ";") 
            self.tblBuyDiscount[tonumber(pair[1])] = pair[2]
        end
        self.maxBuyCountOneTime = #self.tblBuyDiscount

        local k2 = tbl.k2
        local tblRefresh = string.split(k2, '|')
        for k,v in pairs(tblRefresh) do 
            local pair = string.split(v, ";") 
            self.tblRefreshCost[tonumber(pair[1])] = pair[2]
        end

        local k3 = tbl.k3
        self.maxBuyTimes = tonumber(k3)
    end
end

-- "DiamondDiscountController xmlDat
--     "30702001" = {
--         "display"  = "1"
--         "goods_id" = "203041"
--         "id"       = "30702001"
--         "num"      = "1"
--         "price"    = "10"
--         "rate"     = "100"
--     }
--     "30702002" = {
--         "display"  = "2"
--         "goods_id" = "203042"
--         "id"       = "30702002"
--         "num"      = "1"
--         "price"    = "10"
--         "rate"     = "100"
--     }
--     "30702003" = {
--         "display"  = "3"
--         "goods_id" = "203043"
--         "id"       = "30702003"
--         "num"      = "1"
--         "price"    = "10"
--         "rate"     = "100"
--     }
function DiamondDiscountController:getPoolRewards( )
    -- dump(self.tblPoolRewards, "DiamondDiscountController getPoolRewards+++")
    if self.tblPoolRewards then 
        return self.tblPoolRewards 
    end
    local xmlData = CCCommonUtilsForLua:getGroupByKey("diamond_discount_mall") 
    -- dump(xmlData, "DiamondDiscountController xmlData+++")
    local tblTmpAll = {}
    for k,v in pairs(xmlData) do
        tblTmpAll[#tblTmpAll + 1] = v
    end
    table.sort( tblTmpAll, function( a,b )
        return tonumber(a.display) < tonumber(b.display)
    end )
    self.tblPoolRewards = {}
    local tmpRow = {}
    for k,v in pairs(tblTmpAll) do 
        tmpRow[#tmpRow+1]=v
        if #tmpRow == 4 then 
            self.tblPoolRewards[#self.tblPoolRewards+1] = tmpRow
            tmpRow = {}
        end
    end
    if #tmpRow > 0 then 
        self.tblPoolRewards[#self.tblPoolRewards+1] = tmpRow
    end
    -- dump(self.tblPoolRewards, "DiamondDiscountController getPoolRewards2+++")
    return self.tblPoolRewards
end

function DiamondDiscountController:hasNewRwdItems( )
    if self.hasNewItem == nil then 
        self.hasNewItem = false
        local xmlData = CCCommonUtilsForLua:getGroupByKey("diamond_discount_mall") 
        -- dump(xmlData, "DiamondDiscountController xmlData+++")
        for k,v in pairs(xmlData) do
            if v.new == "1" then 
                self.hasNewItem = true
                break
            end
        end
    end
    return self.hasNewItem
end

function DiamondDiscountController:isCanShowNewItemTip()
    local show = false
    if self.hasNewItem then 
        if getTimeoutForKey(gtblTimeoutKey.diaDisctNewItem) then 
            show = true
        end
    end
    return show
end

function DiamondDiscountController:isCanBuy()
    return self.buyTimesLeft > 0
end

function DiamondDiscountController:getRefreshCost()
    local curRefresh = self.refreshedTimes+1
    -- dump(curRefresh, "getRefreshCost1+++")
    -- dump(self.tblRefreshCost, "getRefreshCost2+++")
    for k,v in pairs(self.tblRefreshCost) do
        if k == curRefresh then 
            return v
        end
    end
    return self.tblRefreshCost[#self.tblRefreshCost]
end

function DiamondDiscountController:getTotalDiamondCost()
    local count = self:getSelectedCount()
    if count == 0 then 
        return 0
    end
    local discount = 1
    for k,v in pairs(self.tblBuyDiscount) do 
        if k == count then 
            discount = v
            break
        end
    end
    return discount
end

function DiamondDiscountController:getOrgNowDiamondCost()
    local orgCost,nowCost = 0,0
    local discount = self:getTotalDiamondCost()
    if discount ~= 0 then 
        for k,data in pairs(self.tblSelectedItemsData) do 
            if data then 
                orgCost = orgCost + tonumber(data.price)
            end
        end
        nowCost = math.floor(orgCost*(discount/100))
    end
    return orgCost, nowCost
end

function DiamondDiscountController:isActivityOpen()
    -- dump("DiamondDiscountController:isActivityOpen+++")
    if CCCommonUtilsForLua:isFunOpenByKey("diamond_discount_mall") then 
        local obj = ActivityController:call("getInstance"):call("getActObj", "57296")
        if obj then
            local startTime = tonumber(obj:getProperty("startTime"))
            local endTime = tonumber(obj:getProperty("endTime"))
            local now = getTimeStamp()
            if now >= startTime and now < endTime then
                return true
            end
        end
    end
    return false
end

function DiamondDiscountController:clearSelectedItems()
    self.tblSelectedItems = {}
    self.tblSelectedItemsData = {}
end

function DiamondDiscountController:getSelectedCount()
    local count = 0
    if not self.tblSelectedItems or sizen(self.tblSelectedItems) == 0 then 
        return 0
    end
    for k,v in pairs(self.tblSelectedItems) do 
        if v == item_state_selected then 
            count = count + 1
        end
    end
    return count
end

function DiamondDiscountController:isSelectedReachedMax( )
    local count = self:getSelectedCount()
    return count >= self.maxBuyCountOneTime
end

function DiamondDiscountController:isItemSelected( itemIndex )
    if self.tblSelectedItems then 
        for k,v in pairs(self.tblSelectedItems) do 
            if k == itemIndex then 
                return true 
            end
        end
    end
    return false
end

function DiamondDiscountController:getItemSelected( itemIndex )
    local curStatus = item_state_not_selected 
    if self.tblSelectedItems then 
        if self.tblSelectedItems[itemIndex] ~= nil then
            curStatus = self.tblSelectedItems[itemIndex]
        end
    end
    -- dump(curStatus,"DiamondDiscountController:getItemSelected+++")
    -- dump(self.tblSelectedItems,"DiamondDiscountController:getItemSelected+++")
    return curStatus
end

function DiamondDiscountController:setItemSelected( itemIndex, itemData )
    local curStatus = item_state_selected --选中
    if self.tblSelectedItems[itemIndex] ~= nil then
        if self.tblSelectedItems[itemIndex] == item_state_selected then 
            curStatus = item_state_not_selected
            self.tblSelectedItems[itemIndex] = item_state_not_selected
        else
            self.tblSelectedItems[itemIndex] = item_state_selected
        end
    else
        self.tblSelectedItems[itemIndex] = item_state_selected
    end
    if curStatus == item_state_selected then 
        self.tblSelectedItemsData[itemIndex] = itemData
    else
        self.tblSelectedItemsData[itemIndex] = nil
    end
    -- dump(itemIndex,"DiamondDiscountController:setItemSelected+++")
    -- dump(itemData,"DiamondDiscountController:setItemSelected+++")
    -- dump(self.tblSelectedItemsData,"DiamondDiscountController:setItemSelected+++",10)
    return curStatus
end

function DiamondDiscountController:reqMainData( )
    -- dump("DiamondDiscountController:reqMainData+++")
    self:clearSelectedItems()
    local function callbackFun( tbl )
        self:processMainData(tbl)
    end 
    local cmd = DiamondMainCmd.create(callbackFun)
    cmd:send()
end

function DiamondDiscountController:getItemInfo( itemIndex )
    if not self.tblxmlData then 
        self.tblxmlData =  CCCommonUtilsForLua:getGroupByKey("diamond_discount_mall") 
    end
    for k,v in pairs(self.tblxmlData) do 
        if k == itemIndex then 
            return v 
        end
    end
    -- dump(itemIndex, "error, getItemInfo item not found+++")
    return nil
end

-- "DiamondDiscountController:processMainData+++" = {
--     "_cok_"        = "626393000074"
--     "addingTime"   = "1535626596"
--     "buyTimes"     = "10"
--     "infoDic" = {
--     }
--     "items" = {
--         1 = {
--             "id" = "30702025"
--         }
--         2 = {
--             "id" = "30702016"
--         }
--         3 = {
--             "id" = "30702022"
--         }
--     }
--     "refreshTimes" = "0"
-- }
function DiamondDiscountController:processMainData( tbl )
    -- dump(tbl, "DiamondDiscountController:processMainData+++",10)
    self.refreshedTimes = tonumber(tbl.refreshTimes)
    self.buyTimesLeft = tonumber(tbl.buyTimes)
    self:getAllMainData(tbl)
    CCSafeNotificationCenter:postNotification(DiamondMainMsg)
end

function DiamondDiscountController:reqRefresh( )
    -- dump("DiamondDiscountController:reqRefresh+++")
    self.isNeedShowAnimation = true
    local function callbackFun( tbl )
        self:processRefreshData(tbl)
    end 
    local cmd = DiamondRefreshCmd.create(callbackFun)
    cmd:send()
end

function DiamondDiscountController:getAllMainData( tbl )
    self.tblAllMainData = {}
    local tblAllMainData = {}
    for k,v in pairs(tbl.items) do 
        local itemInfo = self:getItemInfo(v.id)
        if itemInfo then 
            tblAllMainData[#tblAllMainData+1]=itemInfo
        end
    end
    table.sort( tblAllMainData, function( a,b )
        return tonumber(a.display) < tonumber(b.display)
    end )
    local tmpRow = {}
    for k,v in pairs(tblAllMainData) do 
        tmpRow[#tmpRow+1]=v
        if #tmpRow == 4 then 
            self.tblAllMainData[#self.tblAllMainData+1] = tmpRow
            tmpRow = {}
        end
    end
    if #tmpRow > 0 then 
        self.tblAllMainData[#self.tblAllMainData+1] = tmpRow
    end
    -- dump(self.tblAllMainData, "self.tblAllMainData+++++")
end 

function DiamondDiscountController:processRefreshData( tbl )
    -- dump(tbl, "DiamondDiscountController:processRefreshData+++")
    self:clearSelectedItems()
    self.refreshedTimes = self.refreshedTimes + 1
    self:getAllMainData(tbl)
    PlayerInfoController:setCrystalGold(tonumber(tbl.crystalGold))
    CCSafeNotificationCenter:postNotification(DiamondRefreshMsg)
end

function DiamondDiscountController:reqBuy( )
    -- dump(self.tblSelectedItems, "DiamondDiscountController:reqBuy+++")
    local function callbackFun( tbl )
        self:processBuyData(tbl)
    end 
    local ids = ""
    for k,v in pairs(self.tblSelectedItems) do 
        if v == item_state_selected then
            if ids ~= "" then 
                ids = ids..";"
            end
            ids = ids..k
        end
    end
    MyPrint("buy items+++:", ids)
    local cmd = DiamondBuyCmd.create(ids,callbackFun)
    cmd:send()
end

-- "reward"      = "203054;1|203046;1"
function DiamondDiscountController:processBuyData( tbl )
    -- dump(tbl, "DiamondDiscountController:processBuyData+++")
    local reward = tbl.reward
    self:clearSelectedItems()
    self.buyTimesLeft = self.buyTimesLeft - 1
    self:getAllMainData(tbl)
    PlayerInfoController:setCrystalGold(tonumber(tbl.crystalGold))
    -- tbl.reward = "203054;1|203046;1"
    
    local addObjArray = {}
    local listReward = string.split(tbl.reward, "|")
    for k,item in pairs(listReward) do 
        local tblItemInfo = string.split(item, ";")
        addObjArray[#addObjArray+1] = tblItemInfo
    end
    -- dump(addObjArray, "addObjArray+++")
    
    local array = CCArray:create()
    for k,v in pairs(addObjArray) do 
        local arrdic = CCDictionary:create()
        local value = CCDictionary:create()
        value:setObject(CCString:create(v[1]), "id")
        value:setObject(CCString:create(v[2]), "num")
        arrdic:setObject(CCString:create("7"), "type")
        value = tolua.cast(value, "cc.Ref")
        arrdic:setObject(value, "value")
        arrdic = tolua.cast(arrdic, "cc.Ref")
        array:addObject(arrdic)
    end
    local dic1 = CCDictionary:create()
    dic1:setObject(array, "1")
    dic1:setObject(CCBool:create(true), "2")
    PortActController:comFunc("flyReward",dic1)

    local arrayRet = CCArray:create()
    for k,v in pairs(addObjArray) do 
        local nowGoodsId = v[1]
        local nowGoodsNum = v[2]
        local valueRet = CCDictionary:create()
        valueRet:setObject(CCString:create(nowGoodsId), "itemId")
        -- local nowUUID = v[3]
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(nowGoodsId))
        if tinfo then
            local uuid = tinfo:getProperty("uuid")
            if uuid and uuid ~= "" then 
                valueRet:setObject(CCString:create(tostring(uuid)), "uuid")
            else
                -- dump(nowGoodsId, "error+++, org uuid is null470")
                -- uuid = nowUUID
                -- tinfo:setProperty("uuid",uuid)
                -- valueRet:setObject(CCString:create(tostring(uuid)), "uuid")
            end
            local cnt = tinfo:call("getCNT") + tonumber(nowGoodsNum) 
            valueRet:setObject(CCString:create(tostring(cnt)), "count")
        end
        arrayRet:addObject(valueRet)
    end
    local dic1 = CCDictionary:create()
    dic1:setObject(arrayRet,"goods")
    GCMRewardController:call("retReward", dic1)

    CCSafeNotificationCenter:postNotification(DiamondBuyMsg)
end


return DiamondDiscountController


