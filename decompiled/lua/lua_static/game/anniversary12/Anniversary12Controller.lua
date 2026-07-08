-- 周年庆掉落活动新兵种Ctl
local Anniversary12Controller = class("Anniversary12Controller")
local _instance = nil
function Anniversary12Controller.getInstance()
	if _instance == nil then
		_instance = Anniversary12Controller.new()
	end
	return _instance
end

function Anniversary12Controller:ctor()
	self.activityId = "57776"
    self.shopMallId = "148"
    self.m_data = {}
    self.m_taskList = {}
    self.m_endTime = 0
    self._cacheShopTblForRed = nil
    self._shopMallReqStarted = false
    self._mallNotifyReg = false
    self._toolChangeReg = false
end

function Anniversary12Controller:getActEndTime()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local endTime = tonumber(act:getProperty("endTime")) or 0
    return endTime
end

-- 必须实现的函数，按钮显示
function Anniversary12Controller:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("anniversary12_shop_switch") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function Anniversary12Controller:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function Anniversary12Controller:createView(viewSize)
    -- local view = Drequire("game.AbyssWar.AbyssWarShop"):create(146)
    -- PopupViewController:addPopupView(view)

    local view = Drequire("game.anniversary12.Anniversary12Shop"):create(self.shopMallId, self.activityId)
    return view
end
function Anniversary12Controller:getCurrencyId()
    return "36014052"
end

-- 必须实现的函数：名字
function Anniversary12Controller:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function Anniversary12Controller:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NADrop_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_bg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary12_face")
    
    local icon = "12_tab_icon_shangdian.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function Anniversary12Controller:getExchangeableFilterUserKey()
    return "Anniversary12Shop_showExchangeableOnly_" .. tostring(self.shopMallId) .. "_" .. tostring(self.activityId or "")
end

function Anniversary12Controller:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqData(true)
    end
    self:ensureShopMallForRedDot()
    local isRemind = cc.UserDefault:getInstance():getBoolForKey(self:getExchangeableFilterUserKey(), true)
    --local firstVisit = self:checkRedPoint()
    local anyExchange = self:hasAnyExchangeableShopItem()
    local count = (isRemind and anyExchange) and 1 or 0
    return count
end

--- 与 Anniversary12Shop 列表同步，用于入口红点（任意商品可兑换）
function Anniversary12Controller:syncShopListForMainRed(list)
    if table.isNilOrEmpty(list) then
        return
    end
    self._cacheShopTblForRed = list
    self:pushUpdateTipCountMsg()
end

function Anniversary12Controller:hasAnyExchangeableShopItem()
    local list = self._cacheShopTblForRed
    if table.isNilOrEmpty(list) and self.shopMallCtl then
        list = self.shopMallCtl:getShopItemInfo()
    end
    if table.isNilOrEmpty(list) then
        return false
    end
    local Anniversary12Shop = Drequire("game.anniversary12.Anniversary12Shop")
    for _, item in ipairs(list) do
        if Anniversary12Shop.isShopItemExchangeable(item) then
            return true
        end
    end
    return false
end

function Anniversary12Controller:ensureShopMallForRedDot()
    self:ensureShopMallNotifyRegistered()
    self:ensureToolChangeForRedDot()
    if self._shopMallReqStarted then
        return
    end
    if not table.isNilOrEmpty(self._cacheShopTblForRed) then
        return
    end
    self._shopMallReqStarted = true
    self.shopMallCtl = Drequire("game.shop.ShopMallController").new(self.shopMallId)
    self.shopMallCtl:getSellItem()
end

function Anniversary12Controller:ensureShopMallNotifyRegistered()
    if self._mallNotifyReg then
        return
    end
    self._mallNotifyReg = true
    registerScriptObserver(self, self.onGlobalShopItemNotify, Drequire("game.shop.ShopMallController").m_getShopItemnotifyKey)
end

function Anniversary12Controller:onGlobalShopItemNotify()
    if not self.shopMallCtl then
        return
    end
    local list = self.shopMallCtl:getShopItemInfo()
    if table.isNilOrEmpty(list) then
        return
    end
    self._cacheShopTblForRed = list
    self:pushUpdateTipCountMsg()
end

function Anniversary12Controller:ensureToolChangeForRedDot()
    if self._toolChangeReg then
        return
    end
    self._toolChangeReg = true
    registerScriptObserver(self, self.onToolChangedForShopRed, MSG_TOOL_CHANGE)
end

function Anniversary12Controller:onToolChangedForShopRed()
    if not self:checkOpen() then
        return
    end
    self:pushUpdateTipCountMsg()
end

function Anniversary12Controller:getActDesc()
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return str
end

function Anniversary12Controller:reqData(upRptMain)
    self:lazyInitXmlData()

    local params = {{"activityId",CCString:create(self.activityId)}}
    utils.requestServer('festival_main.data', params, nil, function ( tbl )
        self:parseData(tbl,upRptMain)
        CCSafeNotificationCenter:postNotification("MSG_ANNIDROPTASKNA_DATA")
    end)
end
----------------------------cfg start------------------------------------
function Anniversary12Controller:lazyInitXmlData()
	if not self.initXml then
		self:getTaskConfig()
		self.initXml = true
	end
end

function Anniversary12Controller:getTaskConfig()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("activity_new_bp_task")
     if table.isNilOrEmpty(self.taskConfig)  then
        self.taskConfig = {}
        for k,v in pairs(xmlData) do
            if v.activityId == self.activityId then
                table.insert(self.taskConfig, v)
                self.taskConfig[v.task_type] = v
            end
        end
       
    end
    return self.taskConfig or {}
end
----------------------------cfg end------------------------------------

function Anniversary12Controller:parseData(tbl)
    self.m_data = tbl
    if tbl.endTime then
        self.m_endTime = tbl.endTime
    end
    if tbl.items then
        self.m_data.itemId = tbl.items[1] and tbl.items[1].itemId or ""
    end
    if tbl.tasks then
        self.m_taskList = {}
        for key, value in pairs(tbl.tasks) do
            local one = clone(value or {})
            one.cfg = self.taskConfig[value.taskType]
            table.insert(self.m_taskList, one)
        end
        table.sort(self.m_taskList, function(a,b)
            if a.cfg and b.cfg then
                return tonumber(a.cfg.id) < tonumber(b.cfg.id)
            end
        end)
    end
    
    self:pushUpdateTipCountMsg(true)
end

function Anniversary12Controller:updateTaskList(tbl)
    for key, value in pairs(self.m_taskList or {}) do
        if value.taskId == tbl.taskId then
            value.curNum = tbl.curNum
            self.m_taskList[key] = value
            break
        end
    end
    CCSafeNotificationCenter:postNotification("MSG_ANNIDROPTASKNA_DATA")
end

function Anniversary12Controller:getInfo(tbl)
    return self.m_data
end

function Anniversary12Controller:getShowData()
    return self.m_taskList
end

function Anniversary12Controller:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI_DROPNA_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function Anniversary12Controller:saveRedPoint()
    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function Anniversary12Controller:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function Anniversary12Controller:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

return Anniversary12Controller