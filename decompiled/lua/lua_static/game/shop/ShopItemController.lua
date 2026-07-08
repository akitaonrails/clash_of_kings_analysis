local ShopItemController = class("ShopItemController")

--------------------------- 获取物品数据 Start ---------------------------
local ShopSellItemGetInfo = class("ShopSellItemGetInfo", LuaCommandBase)
function ShopSellItemGetInfo.create(type, callBack)
    local ret = ShopSellItemGetInfo.new()
    ret._callBack = callBack
    ret:initWithName("mall.info.type")
    ret:putParam("type", CCString:create(type))
    return ret
end

function ShopSellItemGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
    	-- 杀戮商店特殊处理
    	if tbl.shoppingMallCurrency then
    		ShopItemController.m_shoppingMallCurrency = tbl.shoppingMallCurrency
    	end
    	CCSafeNotificationCenter:call("postNotification", "refresh_shalu_view")
        self._callBack(tbl.shoppingMall)
    end
    return true
end
--------------------------- 获取物品数据 End ---------------------------

--------------------------- 获取物品数据 Start ---------------------------
local ShopBuyItemCmd = class("ShopBuyItemCmd", LuaCommandBase)
function ShopBuyItemCmd.create(itemId, num, param, callBack)
    local ret = ShopBuyItemCmd.new()
    ret._callBack = callBack
    ret.itemId = itemId
    ret:initWithName("shoppingMall.buy")
    ret:putParam("id", CCString:create(tostring(itemId)))
    ret:putParam("num", CCInteger:create(num))
    if param and type(param) == "table" then
    	for key, value in pairs(param) do
    		local vType = type(value)
    		if vType == "string" then
    			ret:putParam(key, CCString:create(tostring(value)))		
			elseif vType == "number" then
				ret:putParam(key, CCInteger:create(tonumber(value)))
    		end
    	end
    end

    return ret
end

function ShopBuyItemCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end
--------------------------- 获取物品数据 End ---------------------------

--------------------------- 销售物品信息 Start ---------------------------
local SellItemInfo = class("SellItemInfo")
function SellItemInfo:ctor(data)
	-- self.m_id = data.id
	self:update(data)
end

function SellItemInfo:update(data)
	self.m_id = data.id or ""
	self.m_item_id = data.item_id or ""
	self.m_page = data.page or ""
	self.m_onsale = tonumber(data.onsale) or 0   -- 是否上架
	self.m_sale_type = data.sale_type or ""
	self.m_beginTime = tonumber(data.beginTime) or 0    -- 0为无限制
	self.m_endTime = tonumber(data.endTime) or 0 		-- 0为无限制
	self.m_total_times = tonumber(data.total_times) or 0
	self.m_serverTotalBuy = tonumber(data.serverTotalBuy) or 0
	self.m_buy_times = tonumber(data.buy_times) or 0    -- 可购买总次数
	self.m_totalBuy = tonumber(data.totalBuy) or 0   	-- 总共购买次数
	self.m_buy_times_daily = tonumber(data.buy_times_daily) or 0     -- 每日可购买次数 
	self.m_todayBuy = tonumber(data.todayBuy) or 0 		-- 今日购买次数
	self.m_sale = data.sale or ""  					-- 是否促销
	self.m_value1_type = tonumber(data.value1_type) or 0   -- 货币类型 1:金币，2:联盟贡献, 3:国家贡献，4:荣誉 5:svip点数
	self.m_value2_type = tonumber(data.value2_type) or 0
	self.m_value1 = tonumber(data.value1) or 0 		--货币价格
	self.m_value2 = tonumber(data.value2) or 0
	self.m_value1_a = tonumber(data.value1_a) or 0 		-- 原价
	self.m_value2_a = tonumber(data.value2_a) or 0
	self.m_level = tonumber(data.level) or 0
	self.m_castle_level = tonumber(data.castle_level) or 0
	self.m_register = tonumber(data.register) or 0
	self.m_display = tonumber(data.display) or 0 					-- 排序
	self.m_value_item = tonumber(data.value_item) or 0				-- 道具兑换需要的道具ID
	self.m_value_item_num = tonumber(data.value_item_num) or 0		-- 道具兑换需要的道具数量
	self.m_times_refresh = tonumber(data.times_refresh) or 0
	self.m_buy_times_refresh_count = tonumber(data.buy_times_refresh_count) or 0
	self.m_fam_limit = tonumber(data.fam) -- 秘境商店物品的层数限制
	-- svip商店专用
	self.m_type2 = tonumber(data.type2) or 0    -- 0 普通物品，1、buff
	self.m_svip_shop_level = (data.svip_shop_level) or ""  -- 物品显示等级
	self.m_exp = tonumber(data.exp) or 0     -- 购买后可获得的经验
	-- 杀戮商店专用
	self.m_showLimit = data.showLimit or "" --每月限购{0}次
	self.m_nextFlushTime = atoi(data.nextFlushTime) / 1000 --商品下次刷新时间
	
	-- 金币团购专用
	if data.sale_type == "19" then
		self.m_discount = data.discount  -- 折扣率
		self.m_now_upperlimit = tonumber(data.now_upperlimit) or 0   -- 当前玩家值
	elseif data.sale_type == "20" then
		--声望积分商店
		self.m_prestige_level = data.prestige_level -- 购买最低等级显示
	end
	
end

function SellItemInfo:getBuyCount()
	local count = 9999999
	
	-- 总购买次数
	if self.m_buy_times > 0 then
		local left = self.m_buy_times - self.m_totalBuy
		count = count <= left and count or left
	end
	
	if self.m_buy_times_daily > 0 then
		local left = self.m_buy_times_daily - self.m_todayBuy
		count = count <= left and count or left
	end

	return count
end

function SellItemInfo:resetDayChange()
	self.m_todayBuy = 0
end
--------------------------- 销售物品信息 End ---------------------------
function ShopItemController:ctor(type)
	self.m_sellType = type
	self.m_SellItemInfoMap = {}
	self.m_AllSellItemInfo = {}
	self.m_getShopItemnotifyKey = "getShopItemNotify"
	self.m_buyShopItemNotifyKey = "buyShopItemNotify"
end

function ShopItemController:getSellItem(type)
	self.m_sellType = tostring(type)
	self.m_SellItemInfoMap = {}
	self.m_AllSellItemInfo = {}
	local function callBack(data)
		self:retGetSellItems(data)
	end

	local cmd = ShopSellItemGetInfo.create(type, callBack)
	cmd:send()
	-- self.m_AllSellItemInfo = ToolController:getSellItemsByScaleType("10")
	-- CCSafeNotificationCenter:call("postNotification", self.m_getShopItemnotifyKey)
end

-- 目前还未统一，先单独获取svip商店数据
function ShopItemController:retGetSellItems(list)
	if not list then 
		dump("error+++,retGetSellItems nil")
		return 
	end
	-- dump(list, "ShopItemController:retGetSellItems list is: ")
	self.m_AllSellItemInfo = {}
	self.m_SellItemInfoMap = {}
	for key, data in pairs(list) do
		local tbl = {}
		if data.sale_type == self.m_sellType then
			local sellItem = SellItemInfo.new(data)
			self.m_SellItemInfoMap[sellItem.m_id] = sellItem
			self.m_AllSellItemInfo[#self.m_AllSellItemInfo +1] = sellItem
		end
	end

	CCSafeNotificationCenter:call("postNotification", self.m_getShopItemnotifyKey)
end

function ShopItemController:getShopItemInfo()
	return self.m_AllSellItemInfo
end

function ShopItemController:retGetShopItemInfo(data)
	-- dump(data,"ShopItemController:retGetShopItemInfo+++")
    local shopId = data.infoDic.id
    local buyNum = tonumber(data.infoDic.num) or 1
	if data.goods then
	    if data.goods.itemId and data.goods.count then
	    	--fly reward
	    	local array = CCArray:create()
			local arrdic = CCDictionary:create()
			local value = CCDictionary:create()
			value:setObject(CCString:create(data.goods.itemId), "itemId")
			value:setObject(CCString:create(data.goods.count), "count")
			arrdic:setObject(CCString:create("7"), "type")
			value = tolua.cast(value, "cc.Ref")
	        arrdic:setObject(value, "value")
	        arrdic = tolua.cast(arrdic, "cc.Ref")
	        array:addObject(arrdic)
	        callItSelfCallFunc(PortActController, "flyReward", array, false)
	    end
        local itemId = tonumber(data.goods.itemId)
        local info = ToolController:call("getToolInfoByIdForLua", itemId)
        if nil ~= info then
        	local item = luaToDict(data.goods)
            info:call("SetInfoFromServer", item)
	        CCSafeNotificationCenter:call("postNotification", "msg.tool.change")

	        local showTip = info:call("getName")
	        showTip = showTip .. " x " .. buyNum
	        CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(itemId)), "", _lang_1("104918", showTip))
        end
    end

    -- 删除物品
    if data.itemList then
    	for i, itemInfo in pairs(data.itemList) do
    		local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemInfo.itemId))
    		if tinfo then
    			tinfo:call("setCNT", tonumber(itemInfo.count))
    		end
    	end
    end

    if data.delEquips then
    	for i, equipId in pairs(data.delEquips) do
    		EquipmentController:call("deleteMyEquipment", equipId)
    	end
    end

    --购买的装备
    if data.equips and #data.equips > 0 then
    	local equipArr = CCArray:create()
    	for i, equipInfo in pairs(data.equips) do
    		if equipInfo then 
    			local dic = luaToDict(equipInfo)
    			equipArr:addObject(dic)
    		end
    	end
    	EquipmentController:call("addEquip", equipArr)
    end
    
    if data.shoppingMall then
    	self:retGetSellItems(data.shoppingMall)
    else
	    for _, info in pairs(self.m_AllSellItemInfo) do
	    	if info.m_id == shopId then
		    	info.m_todayBuy = tonumber(data.todayBuy)
		    	info.m_serverTotalBuy = tonumber(data.serverTotalBuy)
				info.m_totalBuy = tonumber(data.totalBuy)
				if data.nextFlushTime then
					info.m_nextFlushTime = atoi(data.nextFlushTime) / 1000
				end
		    	if info.m_now_upperlimit then
		    		info.m_now_upperlimit = info.m_now_upperlimit + buyNum
		    	end
		    	break
		    end
		end
	end
	if data.gold then
    	GlobalDataCtr.setPlayerGold(tonumber(data.gold))
    end
    if data.civilization_score then
    	CivilizationController:setCivilizationScore(tonumber(data.civilization_score))
    end
	CCSafeNotificationCenter:call("postNotification", self.m_buyShopItemNotifyKey)
end

function ShopItemController:buyShopItem(itemId, num, param)
	local function callBack(data)
		self:retGetShopItemInfo(data)
	end

	self.m_buyCount = tonumber(num)
	-- self.m_buy
	local cmd = ShopBuyItemCmd.create(tostring(itemId), tonumber(num), param, callBack)
	cmd:send()
end

return ShopItemController

