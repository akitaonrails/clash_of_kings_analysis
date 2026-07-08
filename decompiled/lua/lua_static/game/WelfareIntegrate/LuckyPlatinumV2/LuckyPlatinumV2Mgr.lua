-- @Author:fenghaibin 
-- @Date: 2021-07-30
-- @Description: 新白金币转盘 信息管理类

local LuckyPlatinumV2Mgr = class("LuckyPlatinumV2Mgr")

local _instance = nil
function LuckyPlatinumV2Mgr.getInstance()
    if not _instance then 
        _instance = LuckyPlatinumV2Mgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LuckyPlatinumV2Mgr:purge()
    self.m_curData = nil
    self.m_curLibaoData = nil
end

function LuckyPlatinumV2Mgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

-- 必须实现的函数，依赖返回的值来判定是否开启
function LuckyPlatinumV2Mgr:checkOpen()
    if not isCrossServerNow() and self:isActFunOpen() and self:isResReady() 
    and ActivityController.getInstance():isActivityOpenWithTime(self:getActId()) then 
        if table.isNilOrEmpty(self.m_curData) then
            self:reqData()
        else
            self:tryCreateIcon()
            return true
        end
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function LuckyPlatinumV2Mgr:getTipsCount()
    local count = 0
    if self.m_curData then
        count = tonumber(self.m_curData.freeNum) or 0
    else
        self:reqData()
    end
    return count
    -- return 1
end

-- 必须实现的函数，创建对应页面
function LuckyPlatinumV2Mgr:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2View"):create(viewSize)
    return view
end

-- 必须实现的函数
function LuckyPlatinumV2Mgr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "52097701"
    end
    return getLang(nameStr)
end

-- 必须实现的函数
function LuckyPlatinumV2Mgr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "LuckyPlatinum_face")
    local pic = self:getBigLuckIcon()
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isdef then
        tpic:setScale(0.5)
    end
    return tpic
end

function LuckyPlatinumV2Mgr:getActId(  )
    return "57630"
end

function LuckyPlatinumV2Mgr:isActFunOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('new_coin_lucky_wheel')
end

function LuckyPlatinumV2Mgr:getViewKey()
    return 'integrateLuckyPlatinumV2'
end

function LuckyPlatinumV2Mgr:isResReady()
    return CCLoadSprite:call("loadDynamicResourceByName", string.format("LuckyPlatinum_face"))
end

function LuckyPlatinumV2Mgr:pushUpdateTipCountMsg()
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(self:getViewKey()), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function LuckyPlatinumV2Mgr:getBigLuckIcon()
    return 'luckydraw_bigbounus.png'
end

-- 请求打开界面数据
function LuckyPlatinumV2Mgr:reqData( isRefresh )
    utils.requestServer( 'newCoinLuckyWheel.data', nil, nil, function ( tbl )
        self.m_curData = tbl
        self:parseData()
        if isRefresh then
            self:getEvent('refreshView'):emit(tbl)
        else
            self:getEvent('initViewEvent'):emit(tbl)
        end
	end )
end

function LuckyPlatinumV2Mgr:parseData()
    if table.isNilOrEmpty(self.m_curData) then
        return
    end
    local firstWheel = self:getCurDataMem('firstWheel')
    if not table.isNilOrEmpty(firstWheel) then
        table.sort(firstWheel, function(a,b)
            return atoi(a.index) < atoi(b.index)
        end)
    end

    local secondWheel = self:getCurDataMem('secondWheel')
    if not table.isNilOrEmpty(secondWheel) then
        table.sort(secondWheel, function(a,b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
end

function LuckyPlatinumV2Mgr:requestLoterry( type, num )
    local params = {{"type",CCInteger:create(type)},{"num",CCInteger:create(num)}}
    if type == 2 then
        params = {{"type",CCInteger:create(type)}}
    end
	utils.requestServer( 'newCoinLuckyWheel.lottery', params, nil, function ( tbl )
		if not table.isNilOrEmpty( tbl ) and not table.isNilOrEmpty(self.m_curData) then
            self:getEvent('lotteryEvent'):emit(tbl)
            self:pushUpdateTipCountMsg()
		end
	end )
end

function LuckyPlatinumV2Mgr:getIconConfig()
    return {iconName = "game.WelfareIntegrate.LuckyPlatinumV2.LuckyPlatinumV2NodeIcon", iconType = 1, order = 2}
end

function LuckyPlatinumV2Mgr:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function LuckyPlatinumV2Mgr:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function LuckyPlatinumV2Mgr:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end

function LuckyPlatinumV2Mgr:getCurData()
    -- 主页面数据
    return self.m_curData or {}
end

function LuckyPlatinumV2Mgr:getCurDataMem( dataStr )
    return self.m_curData and self.m_curData[dataStr] or {}
end

function LuckyPlatinumV2Mgr:getShowTVNum()
    -- 主页上显示的弹幕条数
    local data = self:getCurData()
	return data.showInfoLimit or '0'
end

function LuckyPlatinumV2Mgr:createIcon(node, itemId, limit)
    limit = limit or 50
    itemId = tonumber(itemId)
    node:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, node, cc.size(limit, limit))
    node:removeChildByTag(GOODS_BG_TAG)
end

function LuckyPlatinumV2Mgr:getTimeDes(time)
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

function LuckyPlatinumV2Mgr:parseNoticeList(data)
    -- 解析弹幕
    local noticeList = {}
	for _,v in ipairs(data) do
		local sid, uid, uname, item_id, item_type, time = unpack(v.para)
		local noticeData = {}
		noticeData.dialog_id = '52097702'
		noticeData.sid = sid
		noticeData.uid = uid
		noticeData.uname = uname
		local time_txt = self:getTimeDes(math.floor(time/1000))
		noticeData.time = time
		noticeData.time_txt = time_txt
		local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, item_type, item_id)
        local item_name = item_cp:getName()
        --52097702=恭喜{0}好运降临，获得了{1}
		noticeData.item_name = item_name
        table.insert(noticeList, noticeData)
	end
	table.sort(noticeList, function (a, b)
		return tonumber(a.time) > tonumber(b.time)
    end)
    return noticeList
end

function LuckyPlatinumV2Mgr:getNoticeList()
    -- 展示的弹幕
    local data = self:getCurData().lotteryInfoArray or {}
    local noticeList = self:parseNoticeList(data)
	return noticeList
end

function LuckyPlatinumV2Mgr:getLotteryLeftTime()
    -- 抽奖的剩余时间
    local lotteryEndTime = self.m_curData.lotteryEndTime or 0
    lotteryEndTime = tonumber(lotteryEndTime)/1000
    local nowTime = getTimeStamp()
    local leftTime = lotteryEndTime - nowTime
    return leftTime
end

function LuckyPlatinumV2Mgr:handlePushedMsg(tbl)
	if table.isNilOrEmpty(tbl) then
		return
	end
	if self.m_curData and self.m_curData.lotteryInfoArray then
		self.m_curData.lotteryInfoArray = tbl.lotteryInfoArray
		self:getEvent('refreshNoticeEvent'):emit(tbl.lotteryInfoArray)
	end
end

return LuckyPlatinumV2Mgr