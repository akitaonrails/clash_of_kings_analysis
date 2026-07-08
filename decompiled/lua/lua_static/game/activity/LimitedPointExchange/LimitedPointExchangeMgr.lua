local superClass = require("game.controller.KpiActMgr")
local LimitedPointExchangeMgr = class("LimitedPointExchangeMgr",superClass)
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

local _instance = nil
function LimitedPointExchangeMgr.getInstance()
    if _instance == nil then
        _instance = LimitedPointExchangeMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LimitedPointExchangeMgr:ctor()
    --superClass.ctor(self,"57664","Richman_face","monopoly_open")--活动id，动态资源地址，开关名
	superClass.ctor(self,"57673","LimitedPointExchange_face","time_limit_integral")
    self.m_SellItemInfoMap = {}
end

--页面基础协议
function LimitedPointExchangeMgr:reqBaseData()
    utils.requestServer("timeLimitIntegral.data",nil,nil, function ( tbl ) 
        self:parseBaseData(tbl)
    end ,nil)
end

function LimitedPointExchangeMgr:parseBaseData(tbl)
    self.integral =tbl.integral
	self.m_SellItemInfoMap={}
    self.consumeGoldNum =tbl.consumeGoldNum
    self.storeData={}
    for i, v in ipairs(tbl.pool) do
        table.insert(self.storeData,v) 
    end
	--高低级池子排序
	local GaojiData ={}
	local DijiData ={}
	for i,v in ipairs(self.storeData) do
		if v.poolType =="1" then
			table.insert(GaojiData,v)
		else
			table.insert(DijiData,v)
		end
	end
	self.storeData ={}
	for i, v in ipairs(GaojiData) do
		table.insert(self.storeData,v)
	end
	for i, v in ipairs(DijiData) do
		table.insert(self.storeData,v)
	end

	--没购买次数商品和有购买次数商品排序
	local notBuyData ={}
	local canBuyData={}
	for i,v in ipairs(self.storeData) do
		if v.buyTimes ==v.alreadyBuyTimes then
			table.insert(notBuyData,v)
	    else
			table.insert(canBuyData,v)
		end
	end
	self.storeData ={}
	for i, v in ipairs(canBuyData) do
		table.insert(self.storeData,v)
	end
	for i, v in ipairs(notBuyData) do
		table.insert(self.storeData,v)
	end

	for key, data in ipairs(tbl.pool) do
		local sellItem = SellItemInfo.new(data)
		self.m_SellItemInfoMap[sellItem.m_info.id] = sellItem
	end
    CCSafeNotificationCenter:postNotification("LimitedPointExchangeView_data")
end


--获取活动剩余时间
function LimitedPointExchangeMgr:getActivityEndAt()
    local actObj = ActivityController:call("getActObj", self:getActId())
    if actObj then
        local endAt = tonumber(actObj:getProperty("endTime")) + getTimeStamp() - getWorldTime()
        return endAt
    end
    return 0
end

function LimitedPointExchangeMgr:reqBuy(id,num)
    utils.requestServer( 'timeLimitIntegral.convert', 
    {{"id",CCString:create(id)}, {"num",CCInteger:create(num)}},nil, function ( tbl ) 
        self:parseBuyData(tbl)
    end ,nil)
end

function LimitedPointExchangeMgr:parseBuyData(data)
	self:reqBaseData()
    if data.infoDic and data.infoDic.id then
		local shopItem = self.m_SellItemInfoMap[data.infoDic.id]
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
    CCSafeNotificationCenter:call("postNotification", "LimitedPointExchange_buy")
        
end

function LimitedPointExchangeMgr:showPopView()
	if not self:isOpen() then
		return
	end
	if isCrossServerNow() then
        LuaController:flyHint("", "", getLang("610002"))   --610002=跨服时，不可使用本功能
        return
    end
	if self:isResReady(  ) then
        local view = Drequire("game.activity.LimitedPointExchange.LimitedPointExchangeView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end

end

return LimitedPointExchangeMgr