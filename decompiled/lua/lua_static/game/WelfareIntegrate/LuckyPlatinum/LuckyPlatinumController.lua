-- @Author: yanwei
-- @Date: 2021-01-14 14:54:28
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-01-14 14:54:28
--白金币幸运抽奖controller
local LuckyPlatinumController = class('LuckyPlatinumController')
------必须实现-------
local _instance = nil
function LuckyPlatinumController.getInstance()
    if not _instance then 
        _instance = LuckyPlatinumController.new() 
    end
    return _instance
end

function LuckyPlatinumController:ctor()
    -- 初始化
    self.activityId = '57598'
    self.m_luckyWheelData = nil --转盘数据
    self.isGreenServer = GlobalDataCtr.checkIsGreenServer()
    if self.isGreenServer then
        self.activityId = '57602'
    end
    self.m_newFinalInfo = nil --最新的大奖数据
end

function LuckyPlatinumController:getViewKey()
    -- 活动的key
    return "integrateLuckyPlatinum"
end
-- 必须实现的函数，依赖返回的值来判定是否开启
function LuckyPlatinumController:checkOpen()
    if isCrossServerNow() then return false end
    if self.isGreenServer then
        if not CCCommonUtilsForLua:isFunOpenByKey("integrateLuckyPlatinum_green") then 
            return false 
        end
    else
        if not CCCommonUtilsForLua:isFunOpenByKey("integrateLuckyPlatinum") then 
            return false 
        end
    end
    local obj = ActivityController:call("getActObj", self.activityId)
	if not obj then return false end
	local nowtime = tonumber(GlobalData:call("getWorldTime"))  
	local sT = tonumber(obj:getProperty("startTime"))
	local eT = tonumber(obj:getProperty("endTime"))
    if nowtime >= sT and nowtime < eT then
        self:tryCreateIcon()
		return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function LuckyPlatinumController:getTipsCount()
    local count = 0
    if self.m_luckyWheelData then
        count = tonumber(self.m_luckyWheelData.remainFree) or 0
    else
        self:reqLuckyWheel()
    end
    return count
end

-- 必须实现的函数，创建对应页面
function LuckyPlatinumController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumView"):create(viewSize)
    return view
end

-- 必须实现的函数
function LuckyPlatinumController:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52097701"
    end
    return getLang(nameStr)
end

function LuckyPlatinumController:getDataConfig()
    -- 固定配置
    if self.m_dataConfig then
        return self.m_dataConfig
    end
    self.m_dataConfig = CCCommonUtilsForLua:getGroupByKey('data_config')['integrateLuckyPlatinum'] or {}
    return self.m_dataConfig
end

function LuckyPlatinumController:getBigLuckIcon()
    -- 超级大奖的图标
    local icon = self:getDataConfig().k1 or 'luckydraw_bigbounus'
    icon = icon..'.png'
    return icon
    -- return 'luckydraw_bigbounus_gold.png'
end

function LuckyPlatinumController:getIconConfig()
    return {iconName = "game.WelfareIntegrate.LuckyPlatinum.LuckyPlatinumNodeIcon", iconType = 1, order = 2}
end
function LuckyPlatinumController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

-- 必须实现的函数
function LuckyPlatinumController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "LuckyPlatinum_face")
    local pic = self:getBigLuckIcon()
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setScale(0.5)
    end
    return tpic
end

-- 刷新红点
function LuckyPlatinumController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateLuckyPlatinum"), '1')
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

------end----------

------请求信息-------
function LuckyPlatinumController:reqLuckyWheel(  )
    -- 主页基础信息
	utils.requestServer( 'coinLuckyWheel.data', {{'actId', CCString:create(self.activityId)}}, nil, function ( tbl )
        self:parseLuckyWheel(tbl)
        self:pushUpdateTipCountMsg()
	end )
end
function LuckyPlatinumController:parseLuckyWheel(tbl)
    --解析
    -- (long) startTime             活动开始时间
    -- (long) lotteryEndTime        抽奖结束时间(过了这个时间，就不能再抽奖了，也不能兑换抽奖券了)
    -- (long) endTime               活动结束时间(过了这个时间，活动就真正结束了，活动入口关闭)
    -- (int) remainFree             今日剩余免费抽奖次数
    -- (String) ticketId            抽奖券的itemId
    -- (String) coinId              白金币的itemId
    -- (int) coinExchangeTicket     多少白金币可以兑换一张抽奖券
    -- (int) nextFreeTime           下次免费抽奖时间(时间戳)
    -- (int) showInfoLimit          电视墙显示限制(参照之前的幸运转盘)
    -- (int) baseCoinValue          大奖池子的基础知值(活动一上来，大奖池子里的白金币数量)
    -- (Long) totalCoin             大奖池子的白金币的总数
    -- (ISFSArray) lotteryInfoArray 全服电视墙(参照之前的幸运转盘)
    -- (ISFSArray) lotteryConfigArray 转盘上的10个奖励
    -- (int) addCoinMin 抽奖券抽奖一次,有多少白金币加入到池子中，最小值
    -- (int) addCoinMax 抽奖券抽奖一次,有多少白金币加入到池子中，最大值
    self.m_luckyWheelData = tbl
    -- 计算抽奖概率
    local arr = tbl.lotteryConfigArray or {}
    local total = 0
    for i,v in ipairs(arr) do
        v.power = v.power or 1
        total = total + tonumber(v.power)
    end
    for i,v in ipairs(arr) do
        v.type = RewardTypeConfig.R_GOODS
        v.value = {}
        v.value.rate = string.format("%.2f",tonumber(v.power) / total * 100)
        v.value.itemId = v.item
        v.value.num = v.num
    end
    gNotifierCenter:trigger(Events.LuckyPlatinumData, tbl)
end

function LuckyPlatinumController:requestLoterry( num )
    -- 转盘转动
    -- (int) remainFree 抽完之后，剩余的免费次数
    -- (long) nextFreeTime  下次免费抽奖时间(时间戳)
    -- (long) totalCoin  抽完之后大奖池子的白金币的总数
    -- (ISFSArray) lotteryResultArray 抽奖得到的奖励(参照幸运转盘)
	utils.requestServer('coinLuckyWheel.lottery', {{"num",CCInteger:create(num)}, {'actId', CCString:create(self.activityId)}}, nil, function ( tbl )
		if not table.isNilOrEmpty( tbl ) and not table.isNilOrEmpty(self.m_luckyWheelData) then
            local keys = {'remainFree', 'nextFreeTime', 'totalCoin', 'lotteryResultArray'}
            for k,v in pairs(keys) do
                self.m_luckyWheelData[v] = tbl[v]
            end
            tbl.drawNum = num
            gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
            self:pushUpdateTipCountMsg()
		end
	end )
end

function LuckyPlatinumController:reqExchange(num)
    -- 抽奖券兑换 coinLuckyWheel.exchange
    utils.requestServer('coinLuckyWheel.exchange', {{"num",CCInteger:create(num)}, {'actId', CCString:create(self.activityId)}}, nil, function ( tbl )
        --兑换完成
        Dprint('coinLuckyWheel.exchange:finish')
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end

function LuckyPlatinumController:reqTotal()
    -- 奖池中白金币数量 coinLuckyWheel.total
    utils.requestServer('coinLuckyWheel.total', {{'actId', CCString:create(self.activityId)}}, nil, function ( tbl )
        --(long) totalCoin 大奖池子的白金币的总数
        if self.m_luckyWheelData then
            self.m_luckyWheelData.totalCoin = tbl.totalCoin
        end
        gNotifierCenter:trigger(Events.LuckyPlatinumTotal, tbl.totalCoin)
	end )
end

function LuckyPlatinumController:reqFinalLog()
    -- 大奖弹幕的信息
    utils.requestServer('coinLuckyWheel.finalLog', {{'actId', CCString:create(self.activityId)}}, nil, function ( tbl )
        local log = tbl.log or {}
        log = self:parseNoticeList(log)
        gNotifierCenter:trigger(Events.LuckyPlatinumFinalLog, log)
	end )
end


--中奖信息推送
function LuckyPlatinumController:handlePushedMsg(tbl)
    if table.isNilOrEmpty(tbl) then
		return
	end
	if self.m_luckyWheelData then
		self.m_luckyWheelData.lotteryInfoArray = tbl.lotteryInfoArray
		gNotifierCenter:trigger(Events.LuckyPlatinumLotteryInfoArray, tbl.lotteryInfoArray)
	end
end

------end----------

function LuckyPlatinumController:getLuckyWheelData()
    -- 主页面数据
    return self.m_luckyWheelData or {}
end

function LuckyPlatinumController:getWheelConfigArray()
    -- 转盘数据
    return self:getLuckyWheelData().lotteryConfigArray or {}
end

function LuckyPlatinumController:getShowTVNum()
    -- 主页上显示的弹幕条数
    local data = self:getLuckyWheelData()
	return data.showInfoLimit or '0'
end

function LuckyPlatinumController:createIcon(node, itemId, limit)
    limit = limit or 50
    itemId = tonumber(itemId)
    node:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, node, cc.size(limit, limit))
    node:removeChildByTag(GOODS_BG_TAG)
end

function LuckyPlatinumController:getTimeDes(time)
    --格式化时间
    local SEC_OF_MIN  = 60
    local SEC_OF_HOUR = 3600
    local SEC_OF_DAY = 86400
    local timeTxtTbl = {'9461479','9461480','9461481','9461482','9461483','9461484','9461485','9461486'}

	local curTime = getTimeStamp()
	if time < 0 or time > curTime then
		return ''
	elseif curTime < time + 5 * SEC_OF_MIN then
		return timeTxtTbl[1]
	elseif curTime < time + 10 * SEC_OF_MIN then
		return timeTxtTbl[2]
	elseif curTime < time + 30 * SEC_OF_MIN then
		return timeTxtTbl[3]
	elseif curTime < time + SEC_OF_HOUR then
		return timeTxtTbl[4]
	elseif curTime < time + 5 * SEC_OF_HOUR then
		return timeTxtTbl[5]
	elseif curTime < time + 10 * SEC_OF_HOUR then
		return timeTxtTbl[6]
	elseif curTime < time + SEC_OF_DAY then
		return timeTxtTbl[7]
	else
		return timeTxtTbl[8]
	end
end

function LuckyPlatinumController:parseNoticeList(data)
    -- 解析弹幕
    local noticeList = {}
	for _,v in ipairs(data) do
		local sid, uid, uname, item_id, item_type, time, tpe, num = unpack(v.para)
		local noticeData = {}
		noticeData.dialog_id = '52097702'
		noticeData.sid = sid
		noticeData.uid = uid
		noticeData.uname = uname
		local time_txt = self:getTimeDes(math.floor(time/1000))
		noticeData.time = time
		noticeData.time_txt = time_txt
        -- 针对怀旧服改动，id、type为'0'时默认为金币
        local item_name = getLang('107518')
        if item_id ~= '0' and item_type ~= '0' then
            local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, item_type, item_id)
            item_name = item_cp:getName()
        end
        --tpe 类型: 2为超级大奖，其它为普通奖励
        --52097702给type=0   52097703  给type=1或2
        --52097702=恭喜{0}好运降临，获得了{1}
        --52097703=恭喜{0}运气超神，获得了{1}
        tpe = tonumber(tpe)
        if tpe == 2 or tpe == 3 then
            noticeData.dialog_id = '52097703'
        end
        if tpe == 2 then
            item_name = num..item_name
        end
		noticeData.item_name = item_name
        table.insert(noticeList, noticeData)
        -- 最新的大奖
        if tpe == 2 then
            if not self.m_newFinalInfo then
                self.m_newFinalInfo = noticeData
            elseif tonumber(time)>tonumber(self.m_newFinalInfo.time or 0) then
                self.m_newFinalInfo = noticeData
            end
        end
	end
	table.sort(noticeList, function (a, b)
		return tonumber(a.time) > tonumber(b.time)
    end)
    return noticeList
end

function LuckyPlatinumController:getNoticeList()
    -- 展示的弹幕
    local data = self:getLuckyWheelData().lotteryInfoArray or {}
    local noticeList = self:parseNoticeList(data)
	return noticeList
end

function LuckyPlatinumController:getNewFinalInfo()
    -- 最新的大奖信息
    return self.m_newFinalInfo
end

function LuckyPlatinumController:getLotteryResult()
    -- 获取抽奖结果
    local lotteryResultArray = self:getLuckyWheelData().lotteryResultArray or {}
    local find_arr = {}
    local find_idx_arr = {}
    local rwdData = self:getWheelConfigArray()
	local function findItem(v, configId)
		local findInfo,idx = table.find(rwdData,function ( cur )
            --用id判断
            return cur.id == configId
		end)
		if findInfo then
			table.insert(find_idx_arr,idx)
			table.insert(find_arr,{v, findInfo})
		end
	end
	for _,v in ipairs(lotteryResultArray) do
		local itemId = v.itemId
		if string.isNilOrEmpty(itemId) then
			if v.equip then
				for key,val in ipairs(v.equip) do
					itemId = val.itemId
					findItem(val, v.id)
				end
			elseif v.dragonSkillArray then
				for key,val in ipairs(v.dragonSkillArray) do
					itemId = val.itemId
					findItem(val,v.id)
				end
			end
		else
			local addNum = v.addNum
			findItem(v, v.id)
		end
	end

    local itemArray = {}
	if not table.isNilOrEmpty( find_idx_arr ) then
		for _,v in ipairs(find_arr) do
			local find_item = table.find(itemArray,function ( cur )
				return cur.value.itemId == v[2].item
			end)
			local addNum = atoi(v[1].addNum)
			if addNum == 0 then
				addNum = v[1].num and atoi(v[1].num) or atoi(v[1].rewardAdd)
			end
			if find_item then
				find_item.value.rewardAdd = tostring( (tonumber( find_item.value.rewardAdd) or 0) + addNum)
            else
				local item_cp = utils.getExtendClass('itemComponent'):create(nil,v[2].goodsType,v[2].item)
				table.insert(itemArray,{
					type = item_cp:getRewardType(),
					value = {
						itemId=v[2].item,
						rewardAdd=tostring(addNum),
						itemName=item_cp:getName()
					}}
				)
			end
        end
    end
    return itemArray, find_idx_arr
end

function LuckyPlatinumController:getLotteryLeftTime()
    -- 抽奖的剩余时间
    local lotteryEndTime = self.m_luckyWheelData.lotteryEndTime or 0
    lotteryEndTime = tonumber(lotteryEndTime)/1000
    local nowTime = getTimeStamp()
    local leftTime = lotteryEndTime - nowTime
    return leftTime
end

function LuckyPlatinumController:getActivityLeftTime()
    -- 活动的剩余时间
    local endTime = self.m_luckyWheelData.endTime or 0
    endTime = tonumber(endTime)/1000
    local nowTime = getTimeStamp()
    local leftTime = endTime - nowTime
    return leftTime
end

return LuckyPlatinumController