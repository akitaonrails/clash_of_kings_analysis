

local SkyCityShopController = class("SkyCityShopController")

local WINNER_COUNT = 20

SkyCityShopControllerIns = SkyCityShopControllerIns or nil
function SkyCityShopController.getInstance()
	if  SkyCityShopControllerIns == nil then
        SkyCityShopControllerIns = SkyCityShopController.new()
	end
	return SkyCityShopControllerIns
end

function SkyCityShopController:openShopView()
    local view = Drequire("game.SkyCity.Shop.SkyCityShopView"):create("2")
    PopupViewController:addPopupInView(view)
end

function SkyCityShopController:reqIntegralMallData(callback)
    utils.requestServer('skyCityScoreMall.getData', nil, nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        
        if callback then 
            callback(tbl)
        end
    end)
end

function SkyCityShopController:reqIntegralBuy(productId, num, callback)
    utils.requestServer('skyCityScoreMall.buy', 
    {{"productId", CCString:create(productId)},{"num", CCInteger:create(tonumber(num))}},
    nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        
        if tbl.success ~= "1" then return end

        if callback then 
            callback(tbl)
        end

        if tbl.index ~= nil then 
            --购买的地块
            gNotifierCenter:trigger("SkyCityOpenNewLand", tbl.index)
        end

        gNotifierCenter:trigger("SkyCityIntegralBuySucc", tbl.product, tbl.buyNum)
    end)
end


------------------------- 申购商店 -------------------------

function SkyCityShopController:reqClubData()

    -- local testdatas = {}
    -- local d1 = {}
    -- d1.id = "1"
    -- d1.name = "153051"
    -- d1.order = "0"
    -- d1.col = "1"
    -- d1.peopleNum = "55"
    -- d1.saleNum = "66"
    -- d1.bg = "fadsf"
    -- d1.nextTime = "1706227200000"
    -- d1.status = "1"
    -- d1.apply = "0"
    -- d1.canBuy = "0"
    -- d1.maxBuyNum = "5"
    -- d1.itemId = "54356004"
    -- d1.applyItemId = "54356001"
    -- d1.applyItemNum = "2"
    -- table.insert(testdatas, d1)

    -- local d2 = {}
    -- d2.id = "1"
    -- d2.name = "153051"
    -- d2.order = "1"
    -- d2.col = "2"
    -- d2.peopleNum = "55"
    -- d2.saleNum = "66"
    -- d2.bg = "fadsf"
    -- d2.nextTime = "1706227200000"
    -- d2.status = "2"
    -- d2.apply = "0"
    -- d2.canBuy = "0"
    -- d2.maxBuyNum = "5"
    -- d2.itemId = "54356004"
    -- d2.applyItemId = "54356001"
    -- d2.applyItemNum = "2"
    -- table.insert(testdatas, d2)

    -- local d3 = {}
    -- d3.id = "1"
    -- d3.name = "153051"
    -- d3.order = "2"
    -- d3.col = "2"
    -- d3.peopleNum = "55"
    -- d3.saleNum = "66"
    -- d3.bg = "fadsf"
    -- d3.nextTime = "1706227200000"
    -- d3.status = "3"
    -- d3.apply = "0"
    -- d3.canBuy = "0"
    -- d3.maxBuyNum = "5"
    -- d3.itemId = "54356004"
    -- d3.applyItemId = "54356001"
    -- d3.applyItemNum = "2"
    -- table.insert(testdatas, d3)

    -- local d4 = {}
    -- d4.id = "1"
    -- d4.name = "153051"
    -- d4.order = "3"
    -- d4.col = "2"
    -- d4.peopleNum = "55"
    -- d4.saleNum = "66"
    -- d4.bg = "fadsf"
    -- d4.nextTime = "1706227200000"
    -- d4.status = "4"
    -- d4.apply = "1"
    -- d4.canBuy = "1"
    -- d4.maxBuyNum = "5"
    -- d4.itemId = "54356004"
    -- d4.applyItemId = "54356001"
    -- d4.applyItemNum = "2"
    -- table.insert(testdatas, d4)

    -- d1 = {}
    -- d1.id = "1"
    -- d1.name = "153051"
    -- d1.order = "0"
    -- d1.col = "1"
    -- d1.peopleNum = "55"
    -- d1.saleNum = "66"
    -- d1.bg = "fadsf"
    -- d1.nextTime = "1706227200000"
    -- d1.status = "5"
    -- d1.apply = "1"
    -- d1.canBuy = "0"
    -- d1.maxBuyNum = "5"
    -- d1.itemId = "54356004"
    -- d1.applyItemId = "54356001"
    -- d1.applyItemNum = "2"
    -- table.insert(testdatas, d1)

    -- d1 = {}
    -- d1.id = "1"
    -- d1.name = "153051"
    -- d1.order = "0"
    -- d1.col = "1"
    -- d1.peopleNum = "55"
    -- d1.saleNum = "66"
    -- d1.bg = "fadsf"
    -- d1.nextTime = "1706227200000"
    -- d1.status = "1"
    -- d1.apply = "0"
    -- d1.canBuy = "0"
    -- d1.maxBuyNum = "5"
    -- d1.itemId = "54356004"
    -- d1.applyItemId = "54356001"
    -- d1.applyItemNum = "2"
    -- table.insert(testdatas, d1)

    -- table.sort(testdatas, function(a, b)
    --     return atoi(a.order) < atoi(b.order)
    -- end)

    -- local rel = {}
    -- -- local d = {}
    -- -- table.insert(rel, d)
    -- for i, v in ipairs(testdatas) do
    --     if v.col == "1" then 
    --         local d = {}
    --         table.insert(d, v)
    --         table.insert(rel, d)
    --     end

    --     if v.col == "2" then 
    --         if #rel > 1 and #rel[#rel] <2 and rel[#rel][1].col == "2" then 
    --             table.insert(rel[#rel], v)
    --         else
    --             local d = {}
    --             table.insert(d, v)
    --             table.insert(rel, d)
    --         end
    --     end
    -- end

    -- if callback then 
    --     callback(rel)
    -- end
    
    if self.m_isReqClubData then 
        return 
    end
    self.m_isReqClubData = true
    utils.requestServer('skyCityClubShop.getData', nil, nil, function ( tbl, params )
        self.m_isReqClubData = false
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        
        self.curShopArr = tbl.shopArr
        local rel = self:createShopDataByNetData(self.curShopArr)
        self.m_rel = rel
        CCSafeNotificationCenter:postNotification("SkyCityShopView:refreshClubList")
        self:checkApplyTips(tbl.shopArr)
        self:pushUpdateTipCountMsg()
    end)
end

function SkyCityShopController:createShopDataByNetData(shopArr)
    table.sort(shopArr, function(a, b)
        return atoi(a.order) < atoi(b.order)
    end)

    local rel = {}
    for i, v in ipairs(shopArr) do
        if v.col == "1" then 
            local d = {}
            table.insert(d, v)
            table.insert(rel, d)
        end

        if v.col == "2" then 
            if #rel > 0 and #rel[#rel] <2 and rel[#rel][1].col == "2" then 
                table.insert(rel[#rel], v)
            else
                local d = {}
                table.insert(d, v)
                table.insert(rel, d)
            end
        end
    end
    return rel
end

function SkyCityShopController:checkApplyTips(products)
    local succ = {}
    local fail = {}

    local day = 0
    for i, v in ipairs(products) do
        day = v.punishDay
        if (v.status == "3" or v.status == "4") and v.apply == "1" then
            if not self:checkLocalSaveProductId(v.id) then 
                self:setLocalSaveProductId(v.id)
                if v.canBuy == "1" then 
                    table.insert(succ, v)
                else
                    table.insert(fail, v)
                end
            end
        end
    end

    if #succ ~= 0 or #fail ~= 0 then 
        local view = Drequire("game.SkyCity.Shop.SkyCityShopClubApplyTipsView"):create(succ, fail, day)
        PopupViewController:addPopupView(view)
    end
end

function SkyCityShopController:setLocalSaveProductId(id)
    local key = "SKY_CITY_CLUB_SHOP_APPLY_IDS_" .. GlobalData:call("getPlayerInfo"):getProperty("uid")
    local idstr = CCUserDefault:sharedUserDefault():getStringForKey(key,"") .. ";" .. id
    CCUserDefault:sharedUserDefault():setStringForKey(key, idstr)
end

function SkyCityShopController:checkLocalSaveProductId(id)
    local key = "SKY_CITY_CLUB_SHOP_APPLY_IDS_" .. GlobalData:call("getPlayerInfo"):getProperty("uid")
    -- local key = "asadadasdadas_" .. GlobalData:call("getPlayerInfo"):getProperty("uid")
    local idstr = CCUserDefault:sharedUserDefault():getStringForKey(key,"")
    local ids = string.split(idstr, ";")
    for i, v in ipairs(ids) do
        if v == id then return true end
    end
    return false
end

function SkyCityShopController:reqClubDataOnlyOne(id, applyNum, applyMax, callback)
    utils.requestServer('skyCityClubShop.getSingleData', 
    {{"shopId", CCInteger:create(tonumber(id))}, {"applyNum", CCInteger:create(tonumber(applyNum))}, {"applyMax", CCInteger:create(tonumber(applyMax))}},
    nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end

        --当数据不存在时，表示此商品已经被删除（过期了）
        if tbl.id == nil then 
            local newShopArr = {}
            for _, v in pairs(self.curShopArr) do
                if v.id ~= id then 
                    table.insert(newShopArr, v)
                end
            end
            self.curShopArr = newShopArr
            local rel = self:createShopDataByNetData(self.curShopArr)
            gNotifierCenter:trigger("SkyCityIntegralBuySucc", rel)
            return
        end

        local array = {}
        table.insert(array, tbl)
        self:checkApplyTips(array)

        if callback then 
            callback(tbl)
        end
    end)
end

function SkyCityShopController:reqClubProductInfo(id, isAdd)

    -- local testdata = {}
    -- local d1 = {}
    -- d1.uname = "用户啊定时发送到放假时间地方啊"
    -- d1.usid = "324"
    -- table.insert(testdata, d1)
    -- d1 = {}
    -- d1.uname = "用户啊定时发送到放假时间地方啊"
    -- d1.usid = "324"
    -- table.insert(testdata, d1)
    -- d1 = {}
    -- d1.uname = "用户啊定时发送到放假时间地方啊"
    -- d1.usid = "324"
    -- table.insert(testdata, d1)
    -- d1 = {}
    -- d1.uname = "用户啊定时发送到放假时间地方啊"
    -- d1.usid = "324"
    -- table.insert(testdata, d1)
    -- d1 = {}
    -- d1.uname = "用户啊定时发送到放假时间地方啊"
    -- d1.usid = "324"
    -- table.insert(testdata, d1)
    -- local rel = {}
    -- for _, v in pairs(testdata) do
    --     local str = "#"..v.usid.." "..v.uname
    --     table.insert(rel, str)
    -- end
    -- if callback then 
    --     callback(rel)
    -- end
    if self.m_request then
        return
    end
    self.m_request = true

    if not self.m_winnerArr then
        self.m_winnerArr = {}
    end

    local index = 0
    if not self.m_winnerArr[id] then
        self.m_winnerArr[id] = {
            index = 0,
            array = {},
            isOver = false
        }
        -- table.insert(self.m_winnerArr[id].array, {type=1})
    elseif isAdd then
        index = self.m_winnerArr[id].index + 1
    end

    utils.requestServer('skyCityClubShop.getBuyInfo', 
    {{"shopId", CCInteger:create(tonumber(id))},
    {"index", CCInteger:create(index)}},
    nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end

        self.m_request = false
        local current = self.m_winnerArr[id]
        if not current.selfObj and tbl.selfObj then
            current.selfObj = tbl.selfObj
            table.insert(current.array, tbl.selfObj)
        end
        if tbl.winnerArr and #tbl.winnerArr > 0 and isAdd then 
            self.m_winnerArr[id].index = index
            if #current.array > 0 and current.array[#current.array].type == 3 then
                current.array[#current.array] = nil
            end
            for i, v in ipairs(tbl.winnerArr) do
                local add = true
                if current.selfObj and v.uid == current.selfObj.uid then
                    add = false
                end
                if add then
                    table.insert(current.array, v)
                end
            end
            current.isOver = #tbl.winnerArr < WINNER_COUNT
        end
        
        CCSafeNotificationCenter:postNotification("SkyCityShopClubInfoView:refreshUserList")
    end)
end

function SkyCityShopController:getWinnerArrById(id)
    if not self.m_winnerArr then
        return {}
    end
    if not self.m_winnerArr[id] then
        return {}
    end
    return self.m_winnerArr[id]
end

function SkyCityShopController:reqClubApply(data, num, callback)
    utils.requestServer('skyCityClubShop.apply', 
    {{"shopId", CCInteger:create(tonumber(data.id))}, {"num", CCInteger:create(tonumber(num))}},
    nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end

        if callback then 
            callback(tbl)
        end
        self:pushUpdateTipCountMsg()
    end)
end

function SkyCityShopController:reqClubBuy(data, buyNum, isOpen, callback)
    utils.requestServer('skyCityClubShop.buy', 
    {{"shopId", CCInteger:create(tonumber(data.id))}, {"num", CCInteger:create(tonumber(buyNum))}},
    nil, function ( tbl, params )
        dump(tbl)
        
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end

        if callback then 
            callback(tbl)
        end
        self:pushUpdateTipCountMsg()
    end)
end

function SkyCityShopController:pushUpdateTipCountMsg()
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function SkyCityShopController:openClubInfoView(data)
    local view = Drequire("game.SkyCity.Shop.SkyCityShopClubInfoView"):create(data)
    PopupViewController:addPopupView(view)
end

function SkyCityShopController:openClubBuyView(data, callback)
    if data.punishTime ~= "0" then 
        local end_time = tonumber(data.punishTime)/1000
        if end_time > getTimeStamp() then
            local view = Drequire("game.SkyCity.Shop.SkyCityShopClubPunishmentTipsView"):create(data)
            PopupViewController:addPopupView(view)
        end
        return
    end
    if data.status == "4" then --购买阶段
        if data.apply == "0" then 
            LuaController:flyHint("", "", getLang("672548"))
            return
        end
        if data.canBuy == "0" then 
            LuaController:flyHint("", "", getLang("672548"))
            return
        end
        if data.maxBuyNum == "0" then 
            LuaController:flyHint("", "", getLang("672549"))
            return
        end
        local view = Drequire("game.SkyCity.Shop.SkyCityShopClubBuyView"):create(data, callback)
        PopupViewController:addPopupView(view)
    end

    if data.status == "2" then --申购阶段
        if data.apply == "1" then 
            if data.applyMax ~= "-1" and tonumber(data.applyNum) >= tonumber(data.applyMax) then
                LuaController:flyHint("", "", getLang("672547"))
                return
            end
        end
        -- self:reqClubApply(data, callback)
        local view = Drequire("game.SkyCity.Shop.SkyCityShopClubApplyView"):create(data, callback)
        PopupViewController:addPopupView(view)
    end
end

function SkyCityShopController:checkRedPoint()
    local count = 0
    if not self.m_rel then
        self:reqClubData()
        return count
    end
    for k, v in pairs(self.m_rel) do
        for _, data in pairs(v) do
            if data.status == "2" then --申购阶段
                if data.apply == "1" then 
                    if data.applyMax ~= "-1" and tonumber(data.applyNum) >= tonumber(data.applyMax) then
                        return count
                    end
                end
                if data.applyItemId then
                    local toolInfo = ToolController:call("getToolInfoForLua",tonumber(data.applyItemId))
                    local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
                    count = count + cnt
                end
                return count
            elseif data.status == "4" then --购买阶段
                if data.apply == "0" then 
                    return count
                end
                if data.canBuy == "0" then 
                    return count
                end
                if data.maxBuyNum == "0" then 
                    return count
                end
                if data.costType == "2" then
                    local num = tonumber(data.maxBuyNum) - tonumber(data.buyNum)
                    if num > 0 then
                        count = count + num
                    end
                    return count
                else
                    if data.costItemId then
                        local toolInfo = ToolController:call("getToolInfoForLua",tonumber(data.costItemId))
                        local cnt = toolInfo == nil and 0 or toolInfo:call("getCNT")
                        count = count + cnt
                    end
                end
            end
        end
    end
    return count
end

return SkyCityShopController