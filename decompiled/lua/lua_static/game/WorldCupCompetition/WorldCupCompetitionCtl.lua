-- 世界杯竞赛控制类
local WorldCupCompetitionCtl = class("WorldCupCompetitionCtl")
MSG_UPDATE_ANNI11_TIP_COUNT_A = "anniversary11_update_tip_count_a"
MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A = "anniversary11_update_tip_count_main_a"

local _instance = nil
function WorldCupCompetitionCtl.getInstance()
    if not _instance then
        _instance = WorldCupCompetitionCtl.new()
    end
    return _instance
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

-- 国家队 3 字码（协议/配置）→ Common_208 目录下国旗 png 基名（无 .png 后缀）
-- 资源路径参考：CCB/IF/Common/Common_208（与大图加载 getSF("XX.png") 一致）
-- 以下标准 2 字母码当前目录中无对应 png，需美术补资源后才可正确显示：PY PAR、HT HAI、CW CUW、CV CPV、CI CIV、SN SEN、CD COD、GH GHA
WorldCupCompetitionCtl.TEAM_FLAG_FRAME_MAP = {
    MEX = "MX",
    RSA = "ZA",
    KOR = "KR",
    CZE = "CZ",
    CAN = "CA",
    BIH = "BA",
    QAT = "QA",
    SUI = "CH",
    USA = "US",
    PAR = "PY",
    BRA = "BR",
    MAR = "MA",
    HAI = "HT",
    SCO = "GB",
    AUS = "AU",
    TUR = "TR",
    GER = "DE",
    CUW = "CW",
    NED = "NL",
    JPN = "JP",
    CIV = "CI",
    ECU = "EC",
    SWE = "SE",
    TUN = "TN",
    ESP = "ES",
    CPV = "CV",
    BEL = "BE",
    EGY = "EG",
    KSA = "SA",
    URU = "UY",
    IRN = "IR",
    NZL = "NZ",
    FRA = "FR",
    SEN = "SN",
    IRQ = "IQ",
    NOR = "NO",
    ARG = "AR",
    ALG = "DZ",
    AUT = "AT",
    JOR = "JO",
    POR = "PT",
    COD = "CD",
    ENG = "GB",
    CRO = "HR",
    GHA = "GH",
    PAN = "PA",
    UZB = "UZ",
    COL = "CO",
}

-- 参数 threeLetterCode：USA、BRA 等（大小写不敏感）
-- 返回：如 "US"（Common_208 基名，无 .png）；无映射返回 nil
local function resolveTeamFlagFrameName(threeLetterCode)
    local key = string.upper(tostring(threeLetterCode or ""))
    if key == "" then
        return "COK"
    end
	if WorldCupCompetitionCtl.TEAM_FLAG_FRAME_MAP[key] == nil then 
		return "COK"
	end

    return WorldCupCompetitionCtl.TEAM_FLAG_FRAME_MAP[key]
end

function WorldCupCompetitionCtl.getTeamFlagFrameName(threeLetterCode)
	local sf = CCLoadSprite:call("getSF",(threeLetterCode or "")..".png")
	if sf then
		return threeLetterCode
	end
	
   return "COK"
end



function WorldCupCompetitionCtl:ctor()
    self.activityId = "57766"
     self.previewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
    local cmd = require('game.WorldCupCompetition.WorldCupCompetitionCmd')
    self.m_cmd = cmd:create()

    self.m_fifaData = {}
    local xmlData = luaXmlController:getGroupByKey("FIFA_name")
    for i, v in pairs(xmlData) do
      self.m_fifaData[v.abbreviation] = v
    end
end

function WorldCupCompetitionCtl:getNameByCode(code)
	if self.m_fifaData[code] then
		return self.m_fifaData[code]
	end

    return ""
end

function WorldCupCompetitionCtl:getCmd()
    return self.m_cmd
end

function WorldCupCompetitionCtl:getActId()
    return self.activityId
end

function WorldCupCompetitionCtl:getActName()
    local name = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "name"))
    return name
end

-- 入口处红点提示
function WorldCupCompetitionCtl:getIconRedVisible()
    --local count = self:getTotalTipCount()
    return 0
end

function WorldCupCompetitionCtl:checkIcon()
    if self:checkOpen() then
       self:tryCreateIcon()
    end
end

function WorldCupCompetitionCtl:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("fifa2026_guess") then 
        return 
    end
	CCLoadSprite:call("loadDynamicResourceByName", "WorldCupCompetition_face")
	CCLoadSprite:call("loadDynamicResourceByName", "WorldCupCompetitionFlag_face")
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end


function WorldCupCompetitionCtl:getActivityEndTime()
	local obj = ActivityController:call("getActObj", self.activityId)
	if obj then
        local endTime = tonumber(obj:getProperty("endTime"))
		return endTime
	end
	return 0
end

function WorldCupCompetitionCtl:getIconConfig()
   return { iconName = "game.WorldCupCompetition.WorldCupCompetitionIcon", iconType = 6, order = 3 }
end

function WorldCupCompetitionCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function WorldCupCompetitionCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

function WorldCupCompetitionCtl:showPopView()
    if not self:checkOpen() then
       LuaController:flyHint("", "", getLang("52512583")) 
       return
    end
    if DynamicResourceController2:call("checkDynamicResource", "WorldCupCompetition_face") == false then 
        LuaController:flyHint("", "", getLang("E100091")) 
        return
    end
    
   
	local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionView"):create()
	PopupViewController:addPopupInView(view)
	
    LogController:sendUserBehaviorEvent("worldcuppred", 0, "", "", "", "worldcuppred_entry")
   
end

function WorldCupCompetitionCtl:getSellItem(mallId)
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

function WorldCupCompetitionCtl:requestMallDataInfo( mallId,callBack )
	utils.requestServer( 'mall.data', {{"mallId", CCString:create(mallId)}}, nil, callBack )
end

-- 目前还未统一，先单独获取svip商店数据
function WorldCupCompetitionCtl:retGetSellItems(list)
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
	--CCSafeNotificationCenter:call("postNotification", self.m_getShopItemnotifyKey)
    gNotifierCenter:trigger("getShopItemNotify", list)
end

function WorldCupCompetitionCtl:getShopItemInfo()
	return self.m_AllSellItemInfo
end

function WorldCupCompetitionCtl:getShopItemDataBackEvent(  )
	local ev = WorldCupCompetitionCtl.m_getShopItemDataBackEvent
	if not ev then
		ev = utils.getEventClass():new()
		WorldCupCompetitionCtl.m_getShopItemDataBackEvent = ev
	end
	return ev
end

function WorldCupCompetitionCtl:buyShopItem(itemId, num, param, forceBuy)
	--加 forceBuy 这个参数是因为 不稳定商店，有物品购买后，超过int上限值
	--此处如果forceBuy有值，则是第一次购买后，提示玩家超出上限，玩家继续点击是，强制购买
	--超过上限了，则超出部分被舍弃

	local function callBack(data)
		self:retGetShopItemInfo(data)
	end

	local cmd = mallDataCmdBuy.create(self.m_mallId, tostring(itemId), tonumber(num), callBack, forceBuy)
	cmd:send()
end

function WorldCupCompetitionCtl:retGetShopItemInfo(data)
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

	end

	CCSafeNotificationCenter:call("postNotification", "buyShopItemNotify")
end

function WorldCupCompetitionCtl:purge()
   
    self.hasInitCtr = false
    _instance = nil
end

-- 必须实现的函数：名字
function WorldCupCompetitionCtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function WorldCupCompetitionCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServer2026Bp_face")
    local icon = "icon_GreenServer2026NewPlayerLoginBp.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function WorldCupCompetitionCtl:getTipsCount()
	return 0
end

return WorldCupCompetitionCtl
