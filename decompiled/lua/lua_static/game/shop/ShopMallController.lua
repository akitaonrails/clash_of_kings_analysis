local ShopMallController = class("ShopMallController")
--------------------------- 获取物品数据 End ---------------------------
--server 请求数据命令
local mallDataCmdInfo = class("mallDataCmdInfo", LuaCommandBase)
function mallDataCmdInfo.create(mallId, callBack)
    local ret = mallDataCmdInfo.new()
    ret:initWithName("mall.data")
	ret:putParam("mallId", CCString:create(mallId))
    ret._callBack = callBack
    dump(" mallDataCmdInfo.create() ~~~~~~~~~~")
    return ret
end

function mallDataCmdInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "mallDataCmdInfo.handleReceive() ~~~~~~~~~~")
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end

--server 请求数据命令
local mallDataCmdBuy = class("mallDataCmdBuy", LuaCommandBase)
function mallDataCmdBuy.create(mallId, targetId, num, callBack, forceBuy)
    local ret = mallDataCmdBuy.new()
    ret:initWithName("mall.buy")
	ret:putParam("mallId", CCString:create(mallId))
	ret:putParam("targetId", CCString:create(targetId))
	ret:putParam("num", CCInteger:create(num))

	--加 forceBuy 这个参数是因为 不稳定商店，有物品购买后，超过int上限值，此处有值则强制购买
	if forceBuy ~= nil then 
		ret:putParam("forceBuy", CCInteger:create(1))
	end
    ret._callBack = callBack
    dump(" mallDataCmdBuy.create() ~~~~~~~~~~")
    return ret
end

function mallDataCmdBuy:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "mallDataCmdBuy.handleReceive() ~~~~~~~~~~")
    if self._callBack then
        self._callBack(tbl)
    end
    return true
end


--------------------------- 销售物品信息 Start ---------------------------
local SellItemInfo = class("SellItemInfo")
function SellItemInfo:ctor(data)
	-- targetId(string) 商品id
 --    itemId(string) 道具id
 --    currType(int) 货币类型，1是金币、2是钻石、3是道具，回归专属节日狂欢商店返回的货币类型都为3 4是活动积分 5竞技天梯
 --    currId(string) 当货币类型为3时表示货币的id，货币类型为其他值时此字段无意义
 --    price(long) 价格
 --    alreadyBuyTimes(int) 此玩家已可购买此商品次数
 --    buyTimes 可购买次数，0 为一直可够买
 --    levelLimit 购买条件等级(好感度等级)
 --    itemType   道具类型，0为非法、1是道具、2是装备
 	self.m_info = data
 	if not string.isNilOrEmpty(data.numPrice) then
 		local p_arr = string.splitNSep(data.numPrice,"|;")
		local price = p_arr[1][2]

 		data.buyTimes = tonumber(data.allBuyTimes) or 0
	 	data.alreadyBuyTimes = (tonumber(data.allBuyTimes) or 0) - tonumber(data.canBuyTimes) or 0
	 	data.currType = tonumber(data.currType) or 1
		data.price = tonumber(price) or 1
		data.levelLimit = tonumber(data.levelLimit) or 0
		data.itemType = tonumber(data.itemType) or 1
 	else
	 	
	 	-- self.m_id = data.targetId
	 	data.buyTimes = tonumber(data.buyTimes) or 0
	 	data.alreadyBuyTimes = tonumber(data.alreadyBuyTimes) or 0
	 	data.currType = tonumber(data.currType) or 1
		data.price = tonumber(data.price) or 1
		data.levelLimit = tonumber(data.levelLimit) or 0
		data.itemType = tonumber(data.itemType) or 1
	end
end

function SellItemInfo:updateWithXml(shopMallConfig)
	local shopData = shopMallConfig[self.m_info.targetId] or {}
	-- 排序、类型、热卖
	if shopData.order then
		self.m_info.order = tonumber(shopData.order) or 1
	elseif self.m_info.order then
		self.m_info.order = tonumber(self.m_info.order) or 1
	else
		self.m_info.order = 1
	end
	self.m_info.type = tonumber(shopData.type) or 1
	self.m_info.hot = tonumber(shopData.hot) or 0
end

function SellItemInfo:getBuyCount()
	if self.m_info.buyTimes == 0 then
		return -1
	else
		local num = self.m_info.buyTimes - self.m_info.alreadyBuyTimes
		return math.max(num, 0)
	end
end

-- 获取商品id
function SellItemInfo:getShopTargetId()
	return self.m_info.targetId
end

-- 购买道具的Id
function SellItemInfo:getBuyItemId()
	return self.m_info.itemId
end

-- 已购买数量
function SellItemInfo:setHasBuyNumChange(num)
	self.m_info.alreadyBuyTimes = self.m_info.alreadyBuyTimes + num
end
function SellItemInfo:setHasBuyNum(num)
	self.m_info.alreadyBuyTimes = num
end

-- 可购买数量
function SellItemInfo:getHasBuyNum()
	return self.m_info.alreadyBuyTimes
end

-- 可购买最大数量
function SellItemInfo:getAllCanBuyNum()
	return self.m_info.buyTimes
end

-- 可购买货币类型
function SellItemInfo:getCurrencyId()
	if self.m_info.currType == 3 then
		return self.m_info.currId 
	else
		return self.m_info.currType
	end
end

-- 获取货币价格
function SellItemInfo:getItemSellPrice()
	return self.m_info.price
end

function SellItemInfo:checkBeHot()
	return self.m_info.hot == 1
end

-- 购买条件等级
function SellItemInfo:getItemSellLevel()
	return self.m_info.levelLimit
end

-- 获取装备类型
function SellItemInfo:getItemType()
	if self.m_info.itemType == 2 then
		return 1		-- 装备
	elseif self.m_info.itemType == 3 then
		return 2		-- 龙技能
	elseif self.m_info.itemType == 4 then
		return 3		-- 装备宝石
	else							
		return 0		-- 道具
	end
end

-- function SellItemInfo:resetDayChange()
-- 	self.m_todayBuy = 0
-- end
--------------------------- 销售物品信息 End ---------------------------
ShopMallController.m_getShopItemnotifyKey = "getShopItemNotify"
ShopMallController.m_buyShopItemNotifyKey = "buyShopItemNotify"
function ShopMallController:ctor(mallId)
	self.m_mallId = tostring(mallId)
	self.m_SellItemInfoMap = {}
	self.m_AllSellItemInfo = {}
	self.refreshTime = 0
end

function ShopMallController:getSellItem(mallId)
	self.m_mallId = tostring(mallId or self.m_mallId)
	self.m_SellItemInfoMap = {}
	self.m_AllSellItemInfo = {}
	local function callBack(data)
		self:retGetSellItems(data)
	end

	self:requestMallDataInfo(self.m_mallId,callBack)
	-- local cmd = mallDataCmdInfo.create(self.m_mallId, callBack)
	-- cmd:send()
end

function ShopMallController:requestMallDataInfo( mallId,callBack )
	utils.requestServer( 'mall.data', {{"mallId", CCString:create(mallId)}}, nil, callBack )
end

-- 目前还未统一，先单独获取svip商店数据
function ShopMallController:retGetSellItems(list)
	if not list then 
		dump("error+++,retGetSellItems nil")
		return 
	end

	if not list.infoDic or list.infoDic.mallId ~= tostring(self.m_mallId) then
		return
	end

	self.m_infoData = list
	-- cclog("test key is: %s", "shopMall_"..self.m_mallId)
	local shopMallConfig = CCCommonUtilsForLua:getGroupByKey("shopMall_"..self.m_mallId)
	-- dump(shopMallConfig, "shopMallConfig is: ")
	for key, data in pairs(list.goodsArray or {}) do
		local sellItem = SellItemInfo.new(data)
		sellItem:updateWithXml(shopMallConfig)
		self.m_SellItemInfoMap[sellItem.m_info.targetId] = sellItem
		self.m_AllSellItemInfo[#self.m_AllSellItemInfo +1] = sellItem
	end
	table.sort(self.m_AllSellItemInfo, function(a, b)
			if a.m_info.order == b.m_info.order then
				return tonumber(a.m_info.targetId) < tonumber(b.m_info.targetId)
			else
				return a.m_info.order < b.m_info.order
			end
		end)
	-- dump(self.m_AllSellItemInfo, "ShopMallController:retGetSellItems list is: ")
	if list.useItemId then
		self.m_shoppingMallCurrency = list.useItemId
	end

	if list.refreshTime then
		self.refreshTime = atoi(list.refreshTime)
	end
	self:getShopItemDataBackEvent():emit(self.m_AllSellItemInfo)
	CCSafeNotificationCenter:call("postNotification", self.m_getShopItemnotifyKey)
end

function ShopMallController:getShopItemInfo()
	return self.m_AllSellItemInfo
end

function ShopMallController:getShopRefreshTime()
	return self.refreshTime
end

function ShopMallController:retGetShopItemInfo(data)
	dump(data,"ShopMallController:retGetShopItemInfo+++")

	--针对不稳定商店，超出上限值问题进行特殊处理给玩家一个确认机制
	if self.m_mallId == "132" and data.errorMsg then 
		--弹出超上线对话
		local function confirmBuy(  )
            self:buyShopItem(data.targetId, data.buyNum, nil , 1 )
        end
		--52526319={0}数量已超过系统上限值，继续兑换会造成{1}个{0}无法获得，请您谨慎操作。data.errorMsg
		local tinfo = ToolController:call("getToolInfoForLua", tonumber(data.itemId))
		local _tips = getLang(data.errorMsg, tinfo:call('getName'), data.overNum)
        YesNoDialog:call("showYesNoFun", _tips, cc.CallFunc:create(confirmBuy),getLang("confirm"), nil, getLang("cancel_btn_label"))
		return
	end

	self.m_curBuyData = data
	-- "ShopMallController:retGetShopItemInfo+++" = {
	    -- "_cok_"      = "34038000142"
	    -- "addingTime" = "1558948350"
	    -- "currObj" = {
	        -- "costNum" = "2"
	        -- "count"   = "999999998"
	        -- "itemId"  = "215528"
	        -- "uuid"    = "0037bcfdb8c14cb396d8bae207063aab"
	    -- }
	    -- "infoDic" = {
	        -- "mallId"   = "101"
	        -- "num"      = 2
	        -- "targetId" = "20920000"
	    -- }
	    -- "itemObj" = {
	        -- "addNum"     = "2"
	        -- "count"      = "2"
	        -- "itemId"     = "215437"
	        -- "para1"      = "12001009"
	        -- "useDate"    = "0"
	        -- "uuid"       = "e786ecbf08b64a778154fd1d719b9160"
	        -- "vanishTime" = "0"
	    -- }
	    -- "success"    = "1"
	-- }
	-- if data.success ~= "1" then return end
	--通过推送同步
	-- -- 使用道具购买时同步一下道具数量，用于界面显示 
	-- if data.currObj and data.currObj.itemId then
	-- 	local info = ToolController:call("getToolInfoByIdForLua", itemId)
    --     if tinfo then
	-- 		tinfo:call("setCNT", tonumber(data.currObj.count) or 0)
	-- 	end
	-- end

	-- 同步一下商品购买信息+提示
	if data.infoDic and data.infoDic.targetId then
		local shopItem = self.m_SellItemInfoMap[data.infoDic.targetId]
		if shopItem then
			if data.alreadyBuyTimes then
				shopItem:setHasBuyNum(tonumber(data.alreadyBuyTimes))
			else
				shopItem:setHasBuyNumChange(tonumber(data.infoDic.num))
			end

			local itemType = shopItem:getItemType()
			--装备
			if itemType == 1 then
				local equipName = CCCommonUtilsForLua:call("getPropByIdGroup", "equipment", tostring(shopItem.m_info.itemId), "name")
				local showTip = getLang(equipName)
				showTip = showTip .. " x " .. data.infoDic.num
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(shopItem.m_info.itemId)), "", _lang_1("104918", showTip))
			elseif itemType == 2 then
				local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", tostring(shopItem.m_info.itemId), "name"))
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", 
					tostring(shopItem.m_info.itemId)), "", _lang_1("104918", string.join( ' x ', name, data.infoDic.num)))
			elseif itemType == 3 then
				if data.goodsObj and data.goodsObj.gemArr then
					local gemArr = luaToArray(data.goodsObj.gemArr)
					require("game.equipment.gem.EquipmentGemController").getInstance():addGemArray(gemArr)
				end
				local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "gem", tostring(shopItem.m_info.itemId), "name"))
				CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", 
					tostring(shopItem.m_info.itemId)), "", _lang_1("104918", string.join( ' x ', name, data.infoDic.num)))
			else
				local info = ToolController:call("getToolInfoByIdForLua", atoi(shopItem.m_info.itemId))
				if info then
					local showTip = info:call("getName")
					showTip = showTip .. " x " .. (data.goodsObj and (not string.isNilOrEmpty(data.goodsObj.addNum)) and data.goodsObj.addNum or data.infoDic.num)
					CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(shopItem.m_info.itemId)), "", _lang_1("104918", showTip))
				end
			end
		end

		-- 印记商店兑换获得
		if self.m_mallId == "140" and data.goodsObj then 
			local rewardTbl = data.goodsObj
			rewardTbl.rewardAdd =  rewardTbl.addNum
			local data = {{type = "7",value = rewardTbl}}
			createTableFlyReward(data)
		end
	end

	-- -- 购买物品提示，数据同步由后端处理
	-- if data.itemObj and data.itemObj.itemId then
		-- local info = ToolController:call("getToolInfoByIdForLua", atoi(data.itemObj.itemId))
		-- if info then
		-- 	local showTip = info:call("getName")
		-- 	showTip = showTip .. " x " .. data.itemObj.addNum
		-- 	CCCommonUtilsForLua:call("flyHint", CCCommonUtilsForLua:call("getIcon", tostring(data.itemObj.itemId)), "", _lang_1("104918", showTip))
		-- end
	-- end
	CCSafeNotificationCenter:call("postNotification", self.m_buyShopItemNotifyKey)
end

function ShopMallController:buyShopItem(itemId, num, param, forceBuy)
	--加 forceBuy 这个参数是因为 不稳定商店，有物品购买后，超过int上限值
	--此处如果forceBuy有值，则是第一次购买后，提示玩家超出上限，玩家继续点击是，强制购买
	--超过上限了，则超出部分被舍弃

	local function callBack(data)
		self:retGetShopItemInfo(data)
	end

	local cmd = mallDataCmdBuy.create(self.m_mallId, tostring(itemId), tonumber(num), callBack, forceBuy)
	cmd:send()
end


function ShopMallController:getLastInfoRespData(  )
	return self.m_infoData
end

function ShopMallController:getLastBuRespData(  )
	return self.m_curBuyData
end

function ShopMallController.prepareParam( tbl,info,mygold,moneyIcon )
	info = info or tbl.goodsArray[1]

	local p_arr = string.splitNSep(info.numPrice,"|;")
	local price = p_arr[1][2]

	local min_price = tonumber(p_arr[#p_arr][2])
	-- local isDiamond = info.currType == "2"
	-- mygold = mygold or (isDiamond and PlayerInfoController:getCrystalGold() or GlobalDataCtr.getPlayerGold())
	-- moneyIcon = moneyIcon or (isDiamond and "diamond.png" or "UI_Glod_Coin.png")
	local currency = utils.getExtendClass('currencyComponent'):create(nil,info.currType,info.currId)
	mygold = mygold or currency:getNum()
	moneyIcon = moneyIcon or currency:getIcon()

	-- local tv2 = info.allBuyTimes and tonumber(info.allBuyTimes) or tonumber(info.canBuyTimes)
	local tv2 = tonumber(info.canBuyTimes)
	local maxBuyNum = math.min(math.floor(mygold/min_price),tv2)
	local res = {
		itemId = info.itemId,
		maxNum = maxBuyNum,
		messagePost = "StoreTicket_BuyConfirm",
		singlePoint = tonumber(price),
		moneyIcon = moneyIcon,
		id = info.targetId,
		hasNum = maxBuyNum == 0 and tonumber(price) or mygold,
	}
	return res
end

function ShopMallController.showBuyTicketView( lotteryType,call_func )
	local cmd = mallDataCmdInfo.create(ShopMallController.getTicketMallId(), call_func or
		function ( tbl )
		-- utils.dump(tbl,"showBuyTicketView,,,,")
		local param = ShopMallController.prepareParam(tbl)
		local tView = Drequire("game.shop.StoreBuyTicket"):create(param,tbl)
		PopupViewController:call("addPopupView", tView)
	end)
	cmd:putParam("lotteryType", CCInteger:create(lotteryType or 0))
	cmd:send()
end

function ShopMallController.getTicketMallId(  )
	return "105"
end

function ShopMallController.getAfterBuyTicketEvent(  )
	local ev = ShopMallController.m_aftetBuyTicketEvent
	if not ev then
		ev = utils.getEventClass():new()
		ShopMallController.m_aftetBuyTicketEvent = ev
	end
	return ev
end

function ShopMallController:getShopItemDataBackEvent(  )
	local ev = ShopMallController.m_getShopItemDataBackEvent
	if not ev then
		ev = utils.getEventClass():new()
		ShopMallController.m_getShopItemDataBackEvent = ev
	end
	return ev
end

function ShopMallController.isTicketOpen(  )
	local self = ShopMallController
	if self.m_openFlag then
        return self.m_openFlag
    end

    self.m_openFlag = CCCommonUtilsForLua:isFunOpenByKey("lucky_ticket_mall")
    return self.m_openFlag
end

function ShopMallController.purge(  )
	local self = ShopMallController
	self.m_openFlag = nil
end

function ShopMallController.getTicketType(  )
	local tType = ShopMallController.m_ticketType
	if not tType then
		tType = utils.toNumberEnum({
			{"GoldBasin",0},
			{"DuoBao_Gold"},
			{"DuoBao_Diamond"},
			{"GoldBox"},
			{"FestivalSigned"},
			{"MasterShooter"},
			{"QueenWorldCupTicket"}, --女王世界杯票
			{"MagicDrawCard"}, 
			{"Single2019Shop"},
			{"BlackFriday2019Basin"},
			{"WishGiftBox"}, --节日祝福礼盒
			{"LostSignInCard"}, -- 每月签到补签卡
			{"GoldenGiftItem"}, -- lotteryType:12 金币献宝抽奖道具
			{"LuckyPlatinumTicket"}, -- Type:13 白金币转盘抽奖卷
			{"LuckyPlatinumTicketNostalgia"}, -- Type:14 怀旧服白金币转盘改版抽奖卷
			{"NewServerRotateTicket"}, -- 15 奇迹之轮
			{"RelicLuckyTicket"}, -- 16 圣器抽奖券
		})
		ShopMallController.m_ticketType = tType
	end
	return tType
end

return ShopMallController

