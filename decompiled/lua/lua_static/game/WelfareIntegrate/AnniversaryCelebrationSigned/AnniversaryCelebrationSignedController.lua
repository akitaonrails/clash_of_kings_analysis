
local AnniversaryCelebrationSignedController = class("AnniversaryCelebrationSignedController")
local _instanceAnniversaryCelebrationSignedController = nil

-- self._acsRedPtCount = self._acsRedPtCount or 0
---------------Command------------------
-- 获取界面数据
local AnniversaryCelebrationSignedDataCmd = class("AnniversaryCelebrationSignedDataCmd",LuaCommandBase)
function AnniversaryCelebrationSignedDataCmd.create(activityId) --57416
    local ret = AnniversaryCelebrationSignedDataCmd.new()    
    ret:initWithName("festivalview.data")
    ret:putParam("activityId",CCString:create(activityId))
    ret:send()
end

function AnniversaryCelebrationSignedDataCmd:handleReceive(dict)
    Dprint("AnniversaryCelebrationSignedDataCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("AnniversaryCelebrationSignedDataCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl, "AnniversaryCelebrationSignedDataCmd:handleReceive+++ ")
    AnniversaryCelebrationSignedController.getInstance():ackData(tbl)
    return true
end

-- 领取奖励 
local AnniversaryCelebrationSignedRewardCmd = class("AnniversaryCelebrationSignedRewardCmd",LuaCommandBase)
function AnniversaryCelebrationSignedRewardCmd.create(activityId,rewardType)
    local ret = AnniversaryCelebrationSignedRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId",CCString:create(activityId))
    ret:putParam("type",CCInteger:create(rewardType))
    ret:send()
end

function AnniversaryCelebrationSignedRewardCmd:handleReceive(dict)
    Dprint("AnniversaryCelebrationSignedRewardCmd:handle data+++")
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("AnniversaryCelebrationSignedRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "AnniversaryCelebrationSignedRewardCmd:handleReceive+++ ", 10)
    AnniversaryCelebrationSignedController.getInstance():ackRewardData(tbl)
    return true
end
---------------Command------------------

function AnniversaryCelebrationSignedController.getInstance()
    if _instanceAnniversaryCelebrationSignedController == nil then
        _instanceAnniversaryCelebrationSignedController = AnniversaryCelebrationSignedController.new()
    end
    return _instanceAnniversaryCelebrationSignedController
end

function AnniversaryCelebrationSignedController:ctor(id)
    self.actId = id or "57416" --活动ID
    self.type = 0
    self.freeCurrDay = 0 -- 免费解锁第几天
    self.payCurrDay = 0 -- 付费解锁第几天
    self.curSignedDays = 0 -- 当前登录天数
    self.freeRewardArray = {} -- 奖励配置
    self.payRewardArray = {} -- 奖励配置
    self.freeRewardStr = "" -- 已领奖的天数
    self.payRewardStr = "" -- 已领奖的天数
    self.rewardsTab1 = {} -- 前进之路 奖励
    self.rewardsTab2 = {} -- 周年庆典 奖励
    self.isGetRewardTab1 = 0 -- 0:未解锁 1:可领取 2:已领取
    self.isGetRewardTab2 = 0 -- 0:未解锁 1:未充值 2:可领取 3:已领取
    self.needSignedDaysTab1 = 0 -- 前进之路需要登录天数
    self.needSignedDaysTab2 = 0 -- 周年庆典需要登录天数
    self.exchangeId = "" -- 付费礼包ID
    self.payPrice = "" -- 礼包价格
    self.payPrice1 = ""
    self.freeUnlock = "0" -- 免费打卡解锁
    self.payUnlock = "0" -- 付费打卡解锁
    self.payRewardCanBuy = "0" -- 是否有资格购买付费打卡
end

-- 清理数据
function AnniversaryCelebrationSignedController:purge()
    self.freeRewardArray = nil
    self.payRewardArray = nil
    self.freeRewardStr = "" 
    self.payRewardStr = "" 
    self.rewardsTab1 = nil
    self.rewardsTab2 = nil
    self.isGetRewardTab1 = 0
    self.isGetRewardTab2 = 0
    self.curSignedDays = 0
    self.exchangeId = ""
    self.payPrice = ""
    self.payPrice1 = ""
    self._acsRedPtCount = nil
end

-- 请求打开界面数据
function AnniversaryCelebrationSignedController:reqData()
    AnniversaryCelebrationSignedDataCmd.create(self.actId)
end

function AnniversaryCelebrationSignedController:ackData(data)
    if data == nil then
        return
    end

    self.m_curData = data
    self.freeCurrDay = tonumber(data.freeCurrDay)
    self.payCurrDay = tonumber(data.payCurrDay)
    self.curSignedDays = tonumber(data.continuousLoginDays)
    self.needSignedDaysTab1 = tonumber(data.continueDayLimit)
    self.needSignedDaysTab2 = tonumber(data.payContinueDayLimit)
    self.exchangeId = tostring(data.exchangeId) or ""

    local GoldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
    local goldItem = GoldExchangeList[self.exchangeId]
    if goldItem ~= nil then
        local goldStr = goldItem.dollar
        self.payPrice = LuaController:call("getDollarString", goldItem.dollar, goldItem.product_id)
        self.payPrice1 = goldItem.dollar
    end 

    if data.rewardData then
        self.freeRewardArray = {}
        self.payRewardArray = {}
        for i = 1, #data.rewardData do
            local oneData = data.rewardData[i]
            if oneData.raw_type == "0" then
                table.insert(self.freeRewardArray, #self.freeRewardArray + 1, oneData)
            else
                table.insert(self.payRewardArray, #self.payRewardArray + 1, oneData)
            end
        end
    end

    self.freeRewardStr = tostring(data.freeRewardStr)
    self.payRewardStr = tostring(data.payRewardStr)

    self.freeUnlock = data.freeUnlock
    self.payUnlock = data.payUnlock
    self.payRewardCanBuy = data.payRewardCanBuy

    self._acsRedPtCount = 0
    self:parseData(0)
    self:parseData(1)

    CCSafeNotificationCenter:postNotification("AnniversaryCelebrationSignedView:update")
end

-- 解析数据
function AnniversaryCelebrationSignedController:parseData(type)
    local rewardStr = ""
    local rewardArr = {}
    local rewardsTab = {}
    local curDay = 0
    if type == 0 then
        self.isGetRewardTab1 = 0 -- 0:未解锁 1:可领取 2:已领取
        self.rewardsTab1 = {} -- 前进之路 奖励
        if self.freeUnlock == "0" then
            self.isGetRewardTab1 = 0
        else
            self.isGetRewardTab1 = 1
            self._acsRedPtCount = self._acsRedPtCount + 1
        end
        rewardStr = tostring(self.freeRewardStr)
        rewardArr = self.freeRewardArray
        curDay = self.freeCurrDay
    else
        self.isGetRewardTab2 = 0 -- 0:未解锁 1:未充值 2:可领取 3:已领取
        self.rewardsTab2 = {} -- 周年庆典 奖励
        if self.payRewardCanBuy == "0" then
            self.isGetRewardTab2 = 0
        else
            if self.payUnlock == "0" then
                self.isGetRewardTab2 = 1
            else
                self.isGetRewardTab2 = 2
                self._acsRedPtCount = self._acsRedPtCount + 1
            end
        end
        rewardStr = tostring(self.payRewardStr)
        rewardArr = self.payRewardArray
        curDay = self.payCurrDay
    end

    -- 判断当前天是否领取
    local arrRewardStr = string.split(rewardStr, ";")
    for i=1, #arrRewardStr do
        if tonumber(arrRewardStr[i]) == curDay or ( #rewardArr < curDay ) then -- 打卡天数超过了
            if type == 0 then 
                self.isGetRewardTab1 = 2
                self._acsRedPtCount = math.max(0, self._acsRedPtCount - 1)
            else
                self.isGetRewardTab2 = 3
                self._acsRedPtCount = math.max(0, self._acsRedPtCount - 1)
            end
        end

        
    end

    for j=1, #rewardArr do
        local configData = rewardArr[j]
        configData["passed"] = false
        configData["receive"] = false
        configData["isToday"] = false

        if configData.raw_day and curDay then
            if tonumber(configData.raw_day) < curDay then -- passed
                configData["passed"] = true 
            elseif tonumber(configData.raw_day) == curDay then -- isToday
                configData["passed"] = false 
                configData["isToday"] = true 
            else
                configData["passed"] = false 
            end
            
            for i=1, #arrRewardStr do
                if tonumber(arrRewardStr[i]) == tonumber(configData.raw_day) then
                    configData.receive = true 
                end
            end
            table.insert( rewardsTab, #rewardsTab+1, configData )
        end
    end

    local oneArrData = {}
    for i=1, #rewardsTab do
        if i % 5 == 0 then
            table.insert( oneArrData, #oneArrData+1, rewardsTab[i])
            if type == 0 then
                table.insert( self.rewardsTab1, #self.rewardsTab1+1, oneArrData)
            else
                table.insert( self.rewardsTab2, #self.rewardsTab2+1, oneArrData)
            end
            oneArrData = {}
        else
            table.insert( oneArrData, #oneArrData+1, rewardsTab[i])
            if i == #rewardsTab then
                if type == 0 then
                    table.insert( self.rewardsTab1, #self.rewardsTab1+1, oneArrData)
                else
                    table.insert( self.rewardsTab2, #self.rewardsTab2+1, oneArrData)
                end
                oneArrData = {}
            end
        end
    end

    -- utils.dump(self.rewardsTab1,"self.rewardsTab1 ,,, "..tostring( self))
    -- utils.dump(self.rewardsTab2,"self.rewardsTab2 ,,, "..tostring( self))
end

-- 请求领取奖励
function AnniversaryCelebrationSignedController:reqReward(type)
    self.type = type 
    AnniversaryCelebrationSignedRewardCmd.create(self.actId,type)
end

function AnniversaryCelebrationSignedController:ackRewardData(data)
    if data.rewardArray then
        local allRewards = {}
        for k, v in pairs(data.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end

    if self.type == 0 then 
        self.freeRewardStr = tostring(data.freeRewardStr)
        self.freeUnlock = "0"
        self:parseData(0)
    else
        self.payRewardStr = tostring(data.payRewardStr)
        self.payUnlock = "0"
        self:parseData(1)
    end

    CCSafeNotificationCenter:postNotification("AnniversaryCelebrationSignedView:update")
    self:pushUpdateTipCountMsg()
end

function AnniversaryCelebrationSignedController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AnniversaryCelebrationSigned"), tonumber(1))
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

-- 函数必须存在，依赖返回的值来判定是否开启
function AnniversaryCelebrationSignedController:checkOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("daily_check") then 
        local obj = ActivityController:call("getActObj", self.actId) 
        local nowtime = tonumber(GlobalData:call("getWorldTime"))       
		if obj then
			local sT = tonumber(obj:getProperty("startTime"))
            local eT = tonumber(obj:getProperty("endTime"))

    		if nowtime >= sT  and nowtime < eT then    
                if not self.m_hadReqInCheckOpen then
                    self.m_hadReqInCheckOpen = true
                    self:reqData()            
                end            
                return true                
			end
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function AnniversaryCelebrationSignedController:getTipsCount()
    return self._acsRedPtCount or 0
end

-- 必须实现的函数，创建对应页面
function AnniversaryCelebrationSignedController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.AnniversaryCelebrationSigned.AnniversaryCelebrationSignedView"):create(viewSize)
    return view
end

-- 必须实现的函数
function AnniversaryCelebrationSignedController:getObjName()
    return getLang("9461048")
end

-- 必须实现的函数
function AnniversaryCelebrationSignedController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("loadDynamicResourceByName", "57416_face")
    local pic = "57416_icon.png"
	local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

return AnniversaryCelebrationSignedController


