local _instance = nil

MonthCardController = class("MonthCardController")

function MonthCardController.getInstance()
	if not _instance then
		_instance = MonthCardController.new()
	end

	return _instance
end

function MonthCardController.purge()
	if _instance then
		_instance:purgeData()
	end
	_instance = nil
end

-------------------------------------- 月卡领奖 start --------------------------------------
local MONTH_CARD_REWARD_COMMAND = "mCard.reward"
local MonthCardRewardCommand = class("MonthCardRewardCommand", LuaCommandBase)
function MonthCardRewardCommand.create(id)
    local ret = MonthCardRewardCommand.new()
    ret:initWithName(MONTH_CARD_REWARD_COMMAND)
	ret:putParam("itemId", CCString:create(tostring(id)))
	ret.m_itemId = id
    return ret
end

function MonthCardRewardCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
	if tbl.reward then
		if tbl.coin and #tbl.coin > 0 then
			table.insert(tbl.reward, 1, {["type"]="7", ["value"] = tbl.coin[1]})
		end

		local rwdArr = luaToArray(tbl.reward)
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end
	-- local m_itemId = tbl.m_itemId
	local monthCardList = MonthCardController.getInstance():getMonthCardList()
	if monthCardList[self.m_itemId] then
		monthCardList[self.m_itemId]:addTime()
	end

	-- 通知C部分进行处理
	MonthCardController.getInstance():syncMonthCardData(self.m_itemId, "addTime")

	CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_SHOW_COMMAND, CCString:create(self.m_itemId))
    return true
end
-------------------------------------- 月卡领奖 ended --------------------------------------



-------------------------------------- 特权月卡领奖 start --------------------------------------
local SPECIAL_MONTH_CARD_REWARD_COMMAND = "miraclestone.reward"
local SpecialMonthCardRewardCommand = class("SpecialMonthCardRewardCommand", LuaCommandBase)
function SpecialMonthCardRewardCommand.create(id)
    local ret = SpecialMonthCardRewardCommand.new()
    ret.m_itemId = SPECIAL_MONTH_CARD_ID_QJS
    ret:initWithName(SPECIAL_MONTH_CARD_REWARD_COMMAND)
    return ret
end

-- - "tbl ~~~~~~~~~~" = {
-- -     "_cok_"      = "584274000097"
-- -     "addingTime" = "1539584417"
-- -     "infoDic" = {
-- -     }
-- -     "itemObj" = {
-- -         "count"      = "323"
-- -         "itemId"     = "213576"
-- -         "uuid"       = "f0ed09f687be46c8b7f5f820aab7c9ab"
-- -         "vanishTime" = "0"
-- -     }
-- -     "alreadyGetNum"          = "100"
-- -     "canRewardNum"           = "15386"
-- -     "collectNum"             = "15486"
-- -     "lastRewardMirStoneTime" = "1541567485103"
-- -     "newRewardNum"           = "20386"
-- -     "suchDayRewardNum"       = "20386"
-- - }
function SpecialMonthCardRewardCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    -- dump(tbl, "SpecialMonthCardRewardCommand tbl ~~~~~~~~~~",10)
	
	local tblArray = {}
	
	if tbl.itemObj then
		table.insert(tblArray, 1, {["type"]="7", ["value"] = tbl.itemObj})		
	end

	if tbl.coin and #tbl.coin > 0 then
		table.insert(tblArray, 1, {["type"]="7", ["value"] = tbl.coin[1]})		
	end

	if #tblArray > 0 then
		local rwdArr = luaToArray(tblArray)
		PortActController:call("flyReward", rwdArr, true)
		local rwdInfo = RewardController:call("retReward", rwdArr)
		CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
		CCSafeNotificationCenter:call("postNotification", MSG_REFREASH_TOOL_DATA)
	end

	local monthCardList = MonthCardController.getInstance():getMonthCardList()
	if monthCardList[self.m_itemId] then
		if monthCardList[self.m_itemId].mBuy then 
			MonthCardController.getInstance():syncMonthCardData(self.m_itemId, "addTime")
		end
		monthCardList[self.m_itemId]:addTime2()
	end

	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")
	CCSafeNotificationCenter:call("postNotification", "miraclestone.data", params)
	CCSafeNotificationCenter:call("postNotification", GOLDEXCHANGE_SHOW_COMMAND, CCString:create(self.m_itemId))

    return true
end
---------------------------------------------------------------------------

-------------------------------------- 特权月卡info start --------------------------------------
local SPECIAL_MONTH_CARD_INFO = "miraclestone.data"
local SpecialMonthCardInfoCommand = class("SpecialMonthCardInfoCommand", LuaCommandBase)
function SpecialMonthCardInfoCommand.create(id)
    local ret = SpecialMonthCardInfoCommand.new()
    ret:initWithName(SPECIAL_MONTH_CARD_INFO)
    return ret
end

-- - "SpecialMonthCardInfoCommand tbl ~~~~~~~~~~" = {
-- -     "_cok_"                  = "129682000079"
-- -     "addingTime"             = "1541129770"
-- -     "canRewardNum"           = "0"
-- -     "collectNum"             = "0"
-- -     "infoDic" = {
-- -     }
-- -     "lastRewardMirStoneTime" = "0"
-- - }
function SpecialMonthCardInfoCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
   	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	params = tolua.cast(params, "CCDictionary")

	MonthCardController.getInstance().m_curData = tbl

	CCSafeNotificationCenter:call("postNotification", SPECIAL_MONTH_CARD_INFO, params)
    return true
end
---------------------------------------------------------------------------
------------------------ 月卡基础信息 Start ------------------------
local MonthCardInfo = class("MonthCardInfo")
function MonthCardInfo:ctor(data)
	-- dump(data, "MonthCardInfo:ctor+++",10)
	self.mItemId = data.itemId
	self.mTimes = tonumber(data.times)    -- 领过的次数
	self.mAccepted = data.accepted == "1" and true or false   -- 是否已经领过
	self.mBuy = data.available == "1" and true or false   -- 是否购买
	self.mCount = tonumber(data.count) or 0    -- 总天数
	self.mturnCount = self.mCount	-- 用于记录一轮多少天
	self.mPopup = tonumber(data.popup) or 1
	self.conCount = tonumber(data.conCount) or 0 --续费卡的天数
	self.continuation = data.continuation --续费卡id
	self.exp = atoi(data.exp) --每天的经验
	self.power = atoi(data.power) --总共能量
	self.coin = data.coin or {} --总的代币
	self.group = data.group
	self.rewards = nil
	if data.reward then
		self.rewards = data.reward
	end

	if self.conCount ~= 0 
		and self.conCount >= self.mCount
		then
		self.mCount = self.conCount + self.mCount
	end
	-- 奇迹石月卡
	self.lastRewardMirStoneTime = nil
	if data.lastRewardMirStoneTime then
		self.lastRewardMirStoneTime = tonumber(data.lastRewardMirStoneTime) or 0
	end

	self.options = nil
	if data.options then
		self.options = data.options
		self.index = (tonumber(data.index) or 0) + 1
	else
		-- 测试数据
		-- self.options = {}
		-- for i = 1, 4 do
		-- 	local tbl = clone(data.reward)
		-- 	self.options[i]= tbl
		-- end
		-- self.index = 1
	end

	return self
end

function MonthCardInfo:addTime2() --奇迹石月卡特权月卡
	if self:canReward() then 
		self.mTimes = self.mTimes + 1
		self.mAccepted = true
	else
		self.mBuy = false
		self.mTimes = 0
		self.mAccepted = false
	end
end

function MonthCardInfo:addTime()
	self.mTimes = self.mTimes + 1
	if self:canReward() then
		self.mAccepted = true
	else
		self.mBuy = false
		self.mTimes = 0
		self.mAccepted = false
	end
end

function MonthCardInfo:canReward()
	if self.mBuy == true and self.mTimes < self.mCount then
		return true
	else
		return false
	end
end
function MonthCardInfo:isAlreadyReward()
	if self.canReward() and self.mAccepted == false then
		return true
	else
		return false
	end
end
function MonthCardInfo:resetCard()
    if self.canReward() then
        self.mAccepted = false
    end
end
function MonthCardInfo:buyCard()
	self.continuation = self.mItemId
    if self.mBuy==false then
        self.mTimes = 0
        self.mAccepted = false
        self.mBuy = true
        if self.options then
        	local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
        	self.index = LibaoCommonFunc.getGroupIndexById(self.mItemId)
        end
	else
		self.conCount = self.conCount + self.mturnCount
		self.mCount = self.mCount + self.mturnCount
    end
end

function MonthCardInfo:isCanXuFei()
	-- dump(debug.traceback(), "MonthCardInfo:isCanXuFei ~~~~")
	local funOpen = CCCommonUtilsForLua:isFunOpenByKey("month_card_notic")
	if not self:canReward() or not funOpen then 
	 	return false
	end 
	local curLeftDays = self.mCount - self.mTimes
	return (self.continuation == "") and (curLeftDays <= MonthCardController.getInstance():getNoticeDays())
end

------------------------ 月卡基础信息 Ended ------------------------
-- 构造函数
function MonthCardController:ctor()
	self.exp = {}
	self.power = {}
	self.effects = {}
	self.kingReturnType = {}
end

function MonthCardController:updateExtraData(data)
	if data.exp then
		self.exp = data.exp
	end

	if data.power then
		self.power = data.power
	end

	if data.effect then
		self.effects = data.effect
		--作用用号信息放到LuaEffectController.effectTbl中
		-- dump(self.effects,"hxq MonthCardController:updateExtraData self.effects is ")
		local luaEffectCtr = DataController.LuaEffectController
		luaEffectCtr:setEffectInfoByKey(luaEffectCtr.effectEnum.MonthCard,self.effects)
	end

	CCSafeNotificationCenter:postNotification("integrateMonthCardView:updateExtra")
end

-- 获取作用号
function MonthCardController:getEffectValueByNum(num)
	local effectNum = 0
	-- if CCCommonUtilsForLua:isFunOpenByKey("monthlypack_level") then
		effectNum = atoi(self.effects[tostring(num)])
	-- end
	return effectNum
end

-- 月卡命令分发
function MonthCardController:monthCardOrders(order, _dict)
	if order == "initMonthLyCards" then
		self:initMonthLyCards(_dict)

	elseif order == "MonthCardView" then
		local params = {}
        params.firstViewKey = "integrateMonthCard"
        self:setOffset(nil)
		if _dict then
			local cs = tolua.cast(_dict, "CCString")
			if cs then
				params.orientationCard = cs:getCString()
			end
		end
        local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create(params)
        PopupViewController:addPopupInView(view)
	elseif order == "updateBuyCard" then
		local cardId = _dict:getCString()
		local monthCardList = self:getMonthCardList()
		if monthCardList[cardId] then
			monthCardList[cardId]:buyCard()
		end
	end
end

function MonthCardController:getCellOffNum( itemId )
	local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
	for i,v in ipairs(monthCardList) do
		if v.data and v.data[1] and v.data[1].monthData and  v.data[1].monthData.mItemId == itemId then 
			return i
		end
	end
	return -1
end

--需要定位的月卡
function MonthCardController:setOrientationCard(itemId)
	self.orientationCard = itemId

	local cellNum = self:getCellOffNum(itemId)
	if cellNum > 0 then
		local tblOffSet = 240 * cellNum
		self:setOffset(tblOffSet)
	end
end

function MonthCardController:getOrientationCard()
	return self.orientationCard
end

function MonthCardController:setOffset( offset )
	self.m_offSet = offset
end

function MonthCardController:getOffset(  )
	return self.m_offSet or nil
end

--剩余几天时可续费
function MonthCardController:initDataConfig(_dict)
	local month_card_notic = _dict:objectForKey("month_card_notic")
    if month_card_notic then
    	local tbl = dictToLuaTable(month_card_notic)
    	self.noticeDays = tonumber(tbl.k1)
    end

    -- item.civilazation_wonders.k8=奇迹石月卡的id
	-- item.civilazation_wonders.k9=激活后的采集上限
	-- item.civilazation_wonders.k10=回收比例（激活前）
	-- item.civilazation_wonders.k11=回收比例（激活后）
	-- item.civilazation_wonders.k12=激活后的采集速度
	-- item.civilazation_wonders.k13=计算总奇迹石数量时查多少天之内的数据
    local civilazation_wonders = _dict:objectForKey("civilazation_wonders")
    if civilazation_wonders then
    	self.tblCivilazationWonders = dictToLuaTable(civilazation_wonders)
    end
end

function MonthCardController:getNoticeDays()
	return self.noticeDays or -999
end

-- 月卡信息初始化
function MonthCardController:initMonthLyCards(_dict)
	-- dump(dictToLuaTable(_dict), "MonthCardController:initMonthLyCards", 10)
	if _dict:objectForKey("tomorrow") then
		local tomorrow = _dict:objectForKey("tomorrow"):getCString()
		self.tomorrowTime = tonumber(tomorrow)
		GlobalDataCtr.setTomorrowTime(self.tomorrowTime)
	end

	local monthLyCards = _dict:objectForKey("monthLyCards")
	if monthLyCards then
		local tbl = arrayToLuaTable(monthLyCards)
		self.monthCardList = {}

		if self.kingReturnType == nil then
			self.kingReturnType = {}
		end

		for key, monthInfo in pairs(tbl) do
			local info = MonthCardInfo.new(monthInfo)

			-- 是否为王者归来转悠月卡
			if self.kingReturnType[info.group] then
				info.beKingReturnCard = true
			end
			self.monthCardList[info.mItemId] = info
		end

		self:getTomorrowTime()
	end

	local subscriptions = _dict:objectForKey("subscriptions")
	if subscriptions then
		local tbl = arrayToLuaTable(subscriptions)
		for key, monthInfo in pairs(tbl) do
			local info = MonthCardInfo.new(monthInfo)
			self.monthCardList[info.mItemId] = info
		end
	end

	local monthLyCardsExtra = _dict:objectForKey("monthLyCardsExtra")
	if monthLyCardsExtra then
		local tbl = dictToLuaTable(monthLyCardsExtra)
		self:updateExtraData(tbl)
	end
end

function MonthCardController:purgeData()
	-- body
	self.monthCardList = nil
	self.tomorrowTime = nil
end

function MonthCardController:getMonthCardList()
	-- body
	return self.monthCardList or {}
end

function MonthCardController:getMonthExp()
	return self.exp or {}
end

function MonthCardController:getMonthPower()
	return self.power or {}
end

function MonthCardController:getTomorrowTime()
	if not self.tomorrowTime then
		self.tomorrowTime = GlobalDataCtr.getTomorrowTime()
	end
	return self.tomorrowTime
end

function MonthCardController:resetAllMonthCardLIst()
	self.tomorrowTime = self.tomorrowTime + 86400
	for key, month in pairs(self.monthCardList) do
		month:resetCard()
	end
end

function MonthCardController:syncMonthCardData(cardId, funcName)
	local monthCardList = GlobalDataCtr.getMonthCardInfoList()

	if monthCardList[cardId] then
		monthCardList[cardId]:call(funcName)
	end
end


function MonthCardController:getMonthcardReward(cardId)
	local cmd = MonthCardRewardCommand.create(cardId)
	cmd:send()
end

function MonthCardController:getMonthcardInfo(cardId)
	local monthCardList = self:getMonthCardList()
	if monthCardList[cardId] then
		return monthCardList[cardId]
	end
	return nil
end

function MonthCardController:getSpecialMonthcardReward()
	local cmd = SpecialMonthCardRewardCommand.create()
	cmd:send()
end

function MonthCardController:getSpecialMonthCmdInfo()
	local cmd = SpecialMonthCardInfoCommand.create()
	cmd:send()
end

function MonthCardController:checkSpecialMonthCardOpen(  )
	local funOpen = CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders_recover")
	local monthCardInfo = MonthCardController.getInstance():getMonthcardInfo(SPECIAL_MONTH_CARD_ID_QJS) -- 获取信息
	if funOpen and monthCardInfo then
		return true
	else
		return false
	end
end

function MonthCardController:checkIsBuySpecialMonthCard( dict )
	local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
    local isBuy = false
    for i,v in ipairs(monthCardList) do
    	if v.data and v.data[1] and v.data[1].monthData and  v.data[1].monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS and v.data[1].monthData.mBuy then --进入特权月卡界面
			isBuy = true
			break
		end
    end
    if dict and isBuy then
        dict:setObject(CCString:create("1"), "isBuy")
    end
end

function MonthCardController:getSpecialMonthCardInfo(  )
	local monthCardList = MonthCardController.getInstance():getGroupMonthCardList()
    for i,v in ipairs(monthCardList) do
    	if v.data and v.data[1] and v.data[1].monthData and  v.data[1].monthData.mItemId == SPECIAL_MONTH_CARD_ID_QJS then --进入特权月卡界面
			return v
		end
    end
end

-- 获取的月卡数据格式为：
-- {
-- 	[groupId] = {

-- 		data = {
-- 			1 = {
-- 				monthData = {} -- 月卡数据
-- 				goldItem = {} -- 月卡对应礼包数据
-- 			},
-- 			2 = {
-- 				monthData = {} -- 月卡数据
-- 				goldItem = {} -- 月卡对应礼包数据
-- 			}	
-- 		}
-- 	}
-- }
function MonthCardController:getGroupMonthCardList(checkFunc)
	local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
	local monthCardList = self:getMonthCardList()
	local MonthCardInfo = {}

	-- 蛋疼的group筛除逻辑
	-- if checkFunc == nil then
	-- 	checkFunc = function(monthData)
	-- 		if monthData.group 
	-- 			and self.kingReturnType[monthData.group]   -- 礼包为回归礼包的情况下
	-- 			then
	-- 			if ToNewServerController.getInstance():getStatus() ~= 1 and monthData:canReward() == false then
	-- 				-- 不是回归用户，若不可领奖则不购买或续费
	-- 				return false
	-- 			end
	-- 		end
	-- 		return true
	-- 	end
	-- end
	for _, monthData in pairs(monthCardList) do
		-- dump(monthData, " in getGroupMonthCardList monthData is: ")
		local goldItem = GoldExchangeList[monthData.mItemId]
		if goldItem and goldItem.type == "5" then
			local beAdd = true
			if checkFunc then
				beAdd = checkFunc(monthData)
			end
			
			if beAdd then
				beAdd = FunOpenController:isShow(string.format("card_%s", monthData.mItemId))
			end

			if beAdd then
				local tbl = {monthData = monthData, goldItem = goldItem}
				if not MonthCardInfo[goldItem.group] then
					MonthCardInfo[goldItem.group] = {data = {}}
				end
				local data = MonthCardInfo[goldItem.group].data
				data[#data+1] = tbl
			end
		end
	end

	local newTbl = {}
	local function sortFunc(a, b)
		return tonumber(a.goldItem.dollar) < tonumber(b.goldItem.dollar)
	end
	for key, monthInfo in pairs(MonthCardInfo) do
		if #monthInfo.data > 1 then
			-- 多组月卡，先判断是否有购买
			monthInfo.canReward = false
			monthInfo.mAccepted = false
			monthInfo.misCanXuFei = false
			monthInfo.orgData = clone(monthInfo.data) --原始数据
			-- 如果礼包能领奖，则把该月卡作为唯一数据显示
			for _, data in pairs(monthInfo.data) do
				if data.monthData:canReward() then
					-- monthInfo.data = {}
					monthInfo.data = {data}
					monthInfo.canReward = true
					monthInfo.mAccepted = data.monthData.mAccepted
					monthInfo.misCanXuFei = data.monthData:isCanXuFei()
					break
				end 
			end

			if monthInfo.canReward == false then
				-- 未购买的，则显示为组数据，进行排序
				table.sort(monthInfo.data, sortFunc)
			else
				-- 续费的必然是已购买的，把原始数据也排下序，用于续费显示
				table.sort(monthInfo.orgData, sortFunc)
			end
		else
			-- 单独月卡走自己的数据
			monthInfo.canReward = monthInfo.data[1].monthData:canReward()
			monthInfo.mAccepted = monthInfo.data[1].monthData.mAccepted
			monthInfo.misCanXuFei = monthInfo.data[1].monthData:isCanXuFei()
		end
		newTbl[#newTbl + 1] = monthInfo
	end

	local function getSortOrder(tbl)
		-- if tbl.misCanXuFei then
		-- 	return tbl.mAccepted and 198 or 199
		-- end
		if not tbl.canReward then
			return 100
		end
		if tbl.mAccepted then
			return 0
		end
		return 200
	end
	table.sort(newTbl, function(a, b)
		local orderA = getSortOrder(a)
		local orderB = getSortOrder(b)
		if orderA == orderB then
			return a.data[1].goldItem.m_sortorder > b.data[1].goldItem.m_sortorder
		else
			return orderA > orderB
		end
	end)
	return newTbl
end

function MonthCardController:hasBuyMonthWeekCard()
	local monthCardList = self:getMonthCardList()
    for k,v in pairs(monthCardList) do 
        if v and v:canReward() then 
            return true
        end
    end
    return false
end

function MonthCardController:setKingReturnCardType(cardType)
	self.kingReturnType = {}
	-- cardType = "763861"
	local tbl = string.split(cardType or {}, ";")
	for _, groupId in pairs(tbl) do
		if groupId ~= "" then
			self.kingReturnType[groupId] = true
		end
	end
end

function MonthCardController:getKingReturnCardType()
	return self.kingReturnType
end


-- 取某几种groupList的月卡
function MonthCardController:getGroupMonthCardListByGroup(groupList)
	if groupList == nil then
		groupList = self.kingReturnType
	end
	local checkFunc = function(monthData)
		if monthData.group 
			and groupList[monthData.group]   -- 礼包为回归礼包的情况下
			then
			return true
		end
		return false
	end
	return self:getGroupMonthCardList(checkFunc)
end

function MonthCardController:getCurData(  )
	return self.m_curData
end

function MonthCardController:_isOpen( memKey,serverKey )
    if self[memKey] then
        return self[memKey]
    end

    self[memKey] = CCCommonUtilsForLua:isFunOpenByKey(serverKey)
    return self[memKey]
end

function MonthCardController:_isReturnPerIsOpen(  )
    return self:_isOpen("m_returnPerFlag","miracle_stone_return_per")
end

function MonthCardController:_isValidReturnPerData( data )
	data = data or self.m_curData
	local check_key = {"stoneSumNum","returnPer","returnExchangeIds","isBoughtMirStoneVIP"}
	for _,v in ipairs(check_key) do
		if not data[v] then
			return false
		end
	end
	return true
end

function MonthCardController:isReturnPerOpen(  )
	return self:_isReturnPerIsOpen() and self:_isValidReturnPerData(self.m_curData)
end

function MonthCardController:getReturnPerStoneData(  )
	local itemStoneData = {}
    itemStoneData.itemId = "213576" --奇迹石
    itemStoneData.stoneSumNum = tonumber( self.m_curData.stoneSumNum)
    itemStoneData.returnPer = tonumber(self.m_curData.returnPer)
    itemStoneData.returnExchangeIds = self.m_curData.returnExchangeIds
    itemStoneData.isBoughtMirStoneVIP = tonumber(self.m_curData.isBoughtMirStoneVIP)
    return itemStoneData
end

function MonthCardController:hasEverBuyVip(  )
	return self.m_curData and self.m_curData.isBoughtMirStoneVIP == '1'
end

function MonthCardController:libaoBuySecondNotice( libaoId,call_back )
	if not libaoId then
		return
	end

	if not self.m_curData then
		return
	end

	if not self:isReturnPerOpen() then
		return
	end

	if self:hasEverBuyVip() then
		return
	end

	local ei_arr = self.m_curData and (not string.isNilOrEmpty(self.m_curData.returnExchangeIds)) and string.split(self.m_curData.returnExchangeIds,";")
	local need_hand = ei_arr and table.contains(ei_arr,libaoId)
	if need_hand then
		local YesNoDialog2 = Drequire("game.LiBao.MonthCard.MonthCardYesNo")
		local view = YesNoDialog2.create(getLang("107527"), getLang("9900155"), call_back, libaoId)
		PopupViewController:addPopupView(view)
	end

	return need_hand
end

function MonthCardController:accessOpenViewFlag( value )
	if value == nil then
		return self.m_accessViewFlag
	else
		self.m_accessViewFlag = value
	end
end

return MonthCardController