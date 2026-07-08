local RamadanShopController =class("RamadanShopController")
--------------销售物品信息 start------------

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
	self.m_info.order = tonumber(shopData.order) or 1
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
--------------销售物品信息 end--------
local RamadanShopInstance = nil

local RamadanShopInstance = RamadanShopInstance or nil
function RamadanShopController.getInstance()
	if RamadanShopInstance == nil then
		RamadanShopInstance = RamadanShopController.new()
	end
	return RamadanShopInstance
end

function RamadanShopController:ctor()
    self.storeData ={}
    self.m_SellItemInfoMap = {}
    self.supplyData={}
    self.limitData ={}
end

-- 必须实现的函数，按钮显示
function RamadanShopController:checkOpen()
	if isCrossServerNow() then
		return false
	end

    if CCCommonUtilsForLua:isFunOpenByKey("ramadan_mall") and ActivityController.getInstance():isActivityOpenWithTime("57667") then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function RamadanShopController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function RamadanShopController:createView(viewSize)
	local view
	if self:isChristmas() then
		view = Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopViewNew"):create(self.activityId, viewSize)
	else
		view = Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopView"):create(self.activityId, viewSize)
	end
    return view
end

-- 必须实现的函数：名字
function RamadanShopController:getObjName()
    -- return getLang("52247156")
	return getLang(self:getStrArray()[1])
end

-- 必须实现的函数:图片
function RamadanShopController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "RamadanShop_face")
    local icon = "RamadanShop_enterIcon.png"
	if self:isChristmas() then
		icon = "RamadanShop_Christmas_enterIcon.png"
	end
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setPosition(-5,0)
		tpic:setScale(1)
    end
    return tpic
end

function RamadanShopController:isChristmas()
	local item = CCCommonUtilsForLua:call("getPropByIdGroup", 'active_picture_entry', tostring(52402529), "item")
    return item == "36012751"
end

function RamadanShopController:getRedDotNum( actId )
    local redNum = 0
    return redNum
end

function RamadanShopController:isOpen()

end

function RamadanShopController:getStrArray()
	if self.xmlData then
		return self.xmlData
	end
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57667", "para1")
    self.xmlData = string.split(para1,"|")
	return self.xmlData
end

function RamadanShopController:cellAddSp(spr)
	if self:isChristmas() then
		spr:setScale(0.4)
	end
end


function RamadanShopController:reqBuy(mallId,targetId,num)
    utils.requestServer( 'mall.buy', 
    {{"mallId",CCString:create(mallId)},{"targetId",CCString:create(targetId)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
        self:parseBuyData(tbl)
		self:reqShopData("131")
    end ,nil)
end

function RamadanShopController:parseBuyData(data)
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
    end
    CCSafeNotificationCenter:call("postNotification", "MSG_RamadanShop_buy")
        
end


--斋月商店
function RamadanShopController:reqShopData(mallId)
    utils.requestServer( 'mall.data', 
    {{"mallId",CCString:create(mallId)}}, nil, function ( tbl )
        self:parseShopData(tbl)
    end ,nil)
end

function RamadanShopController:parseShopData(tbl)
    local index = 0
	self.m_SellItemInfoMap={}
    self.storeData = {}--最后传输的数据
	self.supplyData ={}
	self.limitData ={}
	self.costItem = tbl.costItem
    self.iconSprName =CCCommonUtilsForLua:call("getIcon", tostring(tbl.costItem))
    if tbl.mallArray then
		for i,v in ipairs(tbl.mallArray) do
			if v.mallType =="2" then
				self.m_nextRefreshTime =v.nextRefreshTime
				for index, value in ipairs(v.goodsArray) do
						table.insert(self.supplyData,value)
				end

				for key, data in pairs(v.goodsArray) do
					local sellItem = SellItemInfo.new(data)
					self.m_SellItemInfoMap[sellItem.m_info.targetId] = sellItem
				end

			elseif v.mallType =="1" then
				for index, value in ipairs(v.goodsArray) do
					table.insert(self.limitData,value)
				end

				for key, data in pairs(v.goodsArray) do
					local sellItem = SellItemInfo.new(data)
					self.m_SellItemInfoMap[sellItem.m_info.targetId] = sellItem
				end

			end
		end

       CCSafeNotificationCenter:postNotification("Ramadan_shop")
    end

    self.v_endTime =tbl.activityEndTime
    
    CCSafeNotificationCenter:postNotification("RamadanShopView:update")
end

return RamadanShopController