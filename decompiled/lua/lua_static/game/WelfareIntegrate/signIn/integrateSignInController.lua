
integrateSignInController = class("integrateSignInController")
integrateSignInController.__index = integrateSignInController

_signInMonthChestCfg = _signInMonthChestCfg or {}
_signInMonthRedPtCount = _signInMonthRedPtCount or 0

function integrateSignInController:ctor()
    self.data = nil
    self.dataRetTime = 0
    local rewardInfo = CCCommonUtilsForLua:getGroupByKey("sign_monthly")
    -- dump(rewardInfo, 'sign_monthly')
    if self:checkNewSignData() then

    else
        self.monthDaysCfg = {}
        for k,v in pairs(rewardInfo) do
            month = tonumber(v.month)
            if not self.monthDaysCfg[month] then
                self.monthDaysCfg[month] = {}
            end
            day = tonumber(v.day)
            v.quality = tonumber(v.quality)
            self.monthDaysCfg[month][day] = v
        end
    end
    -- dump(self.monthDaysCfg, 'self.monthDaysCfg')

    self.signedDaysMark = {}
    self.signedDays = {}
    self.claimedChests = {}
    self.mainItems = {}
    
    -- local function onInfoRet (ref)
    --     local tbl = dictToLuaTable(ref)
    --     self:refreshFromData(tbl)
    -- end
    -- registerScriptObserver(self, onInfoRet, 'MSG_SIGNIN_INFO_RET')

    _integrateSignInController = self
end

function integrateSignInController:requestData()
    self.signedDaysReturned = false
    local date = self:getTodayCacheKey()
    local data, key = self:getCachedSignInData()
    if data and date and date == key then
        self:refreshFromData(data)
        Dprint("integrateSignInController:requestData using cache key = "..key)
    else
        Drequire('game.WelfareIntegrate.signIn.integrateSignInCmd')('info', self):send()
        Dprint("integrateSignInController:requestData using request")
    end
end

function integrateSignInController:sendGetRewardDetail (month)
    MyPrint('integrateSignInController:sendGetRewardDetail', month)
    if not self:checkNewSignData() then
        local rewardIds = {}
        if self.monthDaysCfg[month] then 
            for k,v in pairs(self.monthDaysCfg[month]) do
                local reward_id = v.reward
                local rwd = GlobalData:call("getCachedRewardData", reward_id)
                rwd = arrayToLuaTable(rwd)
                if #rwd == 0 then
                    -- MyPrint('integrateSignInController:sendGetRewardDetail', reward_id)
                    GlobalData:call("checkAndRequestRewardData", reward_id)
                end
            end
        end
        if _signInMonthChestCfg[month] then 
            for k,v in pairs(_signInMonthChestCfg[month]) do
                local reward_id = v.reward
                local rwd = GlobalData:call("getCachedRewardData", reward_id)
                rwd = arrayToLuaTable(rwd)
                if #rwd == 0 then
                    -- MyPrint('integrateSignInController:sendGetRewardDetail', reward_id)
                    GlobalData:call("checkAndRequestRewardData", reward_id)
                end
            end
        end
    end
end

-- 函数必须存在，依赖返回的值来判定是否开启
function integrateSignInController:checkOpen ()
    -- MyPrint('integrateSignInController:checkOpen')
    -- return true
    if not CCCommonUtilsForLua:isFunOpenByKey('sign_monthly') then
        return false
    end
    -- MyPrint('integrateSignInController:checkOpen isFunOpenByKey')
    local act = ActivityController:call("getActObj", "57236")
    if act then
        if act:getProperty("endTime") then
            local endTime = tonumber(act:getProperty("endTime"))
            MyPrint('integrateSignInController:checkOpen endTime', endTime)
            if endTime > 0 and getWorldTime() > endTime then
                return false
            end
        end
        if act:getProperty("startTime") then
            local startTime = tonumber(act:getProperty("startTime"))
            MyPrint('integrateSignInController:checkOpen startTime', startTime)
            if startTime > 0 and getWorldTime() < startTime then
                return false
            end
        end
        --此处修改下逻辑，如果活动是开启的再去判断是非需要请求数据
        if not _bIsIntegrateSigninRedPtCountInited then 
            self:requestData()
            _bIsIntegrateSigninRedPtCountInited = true
        end
        return true
    end
    return false
end

function integrateSignInController:checkNewSignData()
    return true
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function integrateSignInController:getTipsCount ()
    -- dump("integrateSignInController:getTipsCount")
    return _signInMonthRedPtCount
end

-- 必须实现的函数，创建对应页面
function integrateSignInController:createView (viewSize)
    local view = Drequire("game.WelfareIntegrate.signIn.integrateSignInView"):create(viewSize, self)
    return view
end

-- 必须实现的函数
function integrateSignInController:getObjName ()
    return getLang("9200259")
end

-- 必须实现的函数
function integrateSignInController:getObjIcon ()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local pic = "monthlyqiandao_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

function integrateSignInController.initItemConfig (tbl)
    -- "k1"  = "3;250883|5;250883|10;250883|15;250883|20;250883"
    _signInMonthChestCfg = {}
    for i=1,12 do
        local str = tbl['k' .. i]
        local vec = string.split(str, '|')
        local chestCfg = {}
        for k,v in pairs(vec) do
            local pair = string.split(v, ';')
            table.insert(chestCfg, {day = tonumber(pair[1]), reward = pair[2]})
        end
        _signInMonthChestCfg[i] = chestCfg
    end
    -- dump(_signInMonthChestCfg, '_signInMonthChestCfg')
end

function integrateSignInController:updateSigninRedPtCount()
    local day = self:dayOfMonth()
    if not self.signedDaysMark[day] then
       _signInMonthRedPtCount = 1
    else
       _signInMonthRedPtCount = 0
    end
    self:pushUpdateTipCountMsg()
end

function integrateSignInController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateSignIn"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function integrateSignInController:refreshFromData (params)
    -- utils.dump(params, 'integrateSignInController:refreshFromData')
    -- params.days = "4;5;6;7;8;10;11;14"
    -- params.multiDays = "3;5"
    self.leftLostSignTimes = params.leftLostSignTimes
    self.signedDaysReturned = true
    self.dataRetTime = getWorldTime()
    local vec = string.split(params.days, ';')
    self.signedDaysMark = {}
    self.signedDays = {}
    for k,v in pairs(vec) do
        if string.len(v) > 0 then
            self.signedDaysMark[tonumber(v)] = true
            table.insert(self.signedDays, tonumber(v))
        end
    end
    vec = string.split(params.multiDays, ';')
    self.claimedChests = {}
    for k,v in pairs(vec) do
        if string.len(v) > 0 then
            self.claimedChests[tonumber(v)] = true
        end
    end
    
    if self:checkNewSignData() then
        self.monthDaysCfg = {}
        for k,v in pairs(params.rewardObj or {}) do
            if k and string.len(k) > 0 and v then
                local month = tonumber(v.month)
                local day = tonumber(v.day)
                if not self.monthDaysCfg[month] then
                    self.monthDaysCfg[month] = {}
                end
                self.monthDaysCfg[month][day] = {
                    year = v.year,
                    month = v.month,
                    day = v.day,
                    quality = tonumber(v.quality),
                    monthly_card = v.monthlyCard,
                    goods_id = v.goodsId,
                    goods_num = v.goodsNum,
                    rwdData = v.reward,
                }
            end
        end
    end

    self:updateSigninRedPtCount()


    ---主要物品
    
   if params.day2ItemIdStr and  params.day2ItemIdStr ~= "" then
    self.mainItems = {}
     local str = string.split(params.day2ItemIdStr,"|")
     if #str > 0 then
         for i=1,#str do
             local itemStr = string.split(str[i],";")
             if #itemStr > 1 then
                self.mainItems[itemStr[1]] = itemStr[2]
             end
          end
     end
     
   end
    CCSafeNotificationCenter:postNotification('integrateSignInView:refresh')
end

function integrateSignInController:claim ()
    Drequire('game.WelfareIntegrate.signIn.integrateSignInCmd')('claim', self):send()
    -- self:onClaimRet(CCDictionary:create())
    return 0
end

function integrateSignInController:onClaimRet (params)
    self.waitingRwdId = nil
    -- local params = dictToLuaTable(params)
    -- dump(params, "integrateSignInController:onClaimRet is: ")
    local d = self.dayOfMonth()
    if not self.signedDaysMark[d] then
        self.signedDaysMark[d] = true
        table.insert(self.signedDays, d)
        self:addCachedSignInDays(d)
    end
    self:updateSigninRedPtCount()
    CCSafeNotificationCenter:postNotification('integrateSignInView:onClaimRet')

    local rwdData = params:objectForKey("reward")
    if rwdData then
        GCMRewardController:call("retReward2", rwdData, true) 
    end
end

function integrateSignInController:chest (num)
    Drequire('game.WelfareIntegrate.signIn.integrateSignInCmd')('chest', self, num):send()
    return 0
end

function integrateSignInController:hasEquipReward( params )
    return params.reward and table.find(params.reward,function ( cur )
        return cur.type == tostring(RewardTypeConfig.R_EQUIP)
    end)
end

function integrateSignInController:onChestRet (params)
    local params = dictToLuaTable(params)
    local day = tonumber(params.infoDic.multiDays)
    self.claimedChests[day] = true
    self:addCachedSignInMultiDays(day)
    
    local rewardId
    for k,v in pairs(_signInMonthChestCfg[self.getMonth()]) do
        if day == v.day then
            rewardId = v.reward
            break
        end
    end
    MyPrint('integrateSignInController:onChestRet', rewardId)

    CCSafeNotificationCenter:postNotification('integrateSignInChest:refresh', CCInteger:create(day))
    
    local arr = {}

    if self:hasEquipReward(params) then
        local array = CCArray:create()

        for _,v in ipairs(params.reward) do
            v.value.rewardAdd = v.value.num
            table.insert(arr,v)

            local arrdic = CCDictionary:create()
            local value = CCDictionary:create()
            value:setObject(CCString:create(tostring(v.value.itemId)), "id")
            value:setObject(CCString:create(tostring(v.value.num)), "num")
            arrdic:setObject(CCString:create(tostring(RewardTypeConfig.R_EQUIP)), "type")
            value = tolua.cast(value, "cc.Ref")
            arrdic:setObject(value, "value")
            arrdic = tolua.cast(arrdic, "cc.Ref")
            array:addObject(arrdic)
        end

        local dic1 = CCDictionary:create()
        dic1:setObject(array, "1")
        dic1:setObject(CCBool:create(true), "2")
        PortActController:comFunc("flyReward",dic1)
    else
        self.waitingRwdIdChest = nil
        
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd)
        if not rwdData or #rwdData == 0 then
            MyPrint('integrateSignInController:checkAndRequestRewardData', rewardId)
            GlobalData:call("checkAndRequestRewardData", rewardId)
            self.waitingRwdIdChest = rewardId
            return
        end
        
        for k, v in pairs(rwdData) do
            local value = v.value
            dump(value, 'value')
            obj = {
                type = v.type or "7",
                value = {
                    itemId = value.id,
                    rewardAdd = value.num,
                    uuid = value.uuid or ""
                }
            }
            arr[k] =  obj
        end
    end

    createGCMRewardByRewardAdd(arr)
    -- GCMRewardController:call("flyToolReward", luaTableToArray(arr))

    return 0
end


function integrateSignInController.getYear ()
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", getWorldTime())
    local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    return tonumber(vec[1])
end

function integrateSignInController.getMonth ()
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", getWorldTime())
    local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    return tonumber(vec[2])
end

function integrateSignInController.dayOfMonth ()
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", getWorldTime())
    local vec = string.split(ymd, ' ')
    vec = string.split(vec[1], '-')
    return tonumber(vec[3])
end

function integrateSignInController.dayNumOfMonth (y, m)
    return os.date("%d", os.time({year=y, month=m+1, day=0}))
end

function integrateSignInController:getTodayCacheKey()
    local key = ''..self:getMonth()..'-'..self:dayOfMonth()
    return key
end
function integrateSignInController:getCachedSignInData() 
    return _cachedSignInNetData, _cachedSignInDateKey
end

function integrateSignInController:saveCachedSiginInData(data)
    _cachedSignInNetData = data
    _cachedSignInDateKey = self:getTodayCacheKey()
end
function integrateSignInController:addCachedSignInDays(day)
    if _cachedSignInNetData then
        if not _cachedSignInNetData.days or _cachedSignInNetData.days == "" then
            _cachedSignInNetData.days = ""..day
        else
            _cachedSignInNetData.days = _cachedSignInNetData.days .. ";"..day
        end
    end
end
function integrateSignInController:addCachedSignInMultiDays(day)
    if _cachedSignInNetData then
        if not _cachedSignInNetData.multiDays or _cachedSignInNetData.multiDays == "" then
            _cachedSignInNetData.multiDays = ""..day
        else
            _cachedSignInNetData.multiDays = _cachedSignInNetData.multiDays .. ";"..day
        end
    end
end

function integrateSignInController.purge()
    _cachedSignInNetData = nil
    _cachedSignInDateKey = nil
    _signInMonthChestCfg = nil
    _signInMonthRedPtCount = nil
end

function integrateSignInController:reqLostSign(day)
    if day then
        utils.requestServer( 'monthlySign.lostsign', 
            {{"cardDay",CCInteger:create(day)}}, nil, function ( tbl )
            -- utils.dump( tbl, 'monthlySign.lostsign,,,' )
            local data = self:getCachedSignInData()
            if data and data.leftLostSignTimes then
                data.leftLostSignTimes = tbl.leftLostSignTimes
            end
            self.leftLostSignTimes = tbl.leftLostSignTimes
            createTableFlyReward(tbl.reward)
            local d = tonumber(day)
            if not self.signedDaysMark[d] then
                self.signedDaysMark[d] = true
                table.insert(self.signedDays, d)
                self:addCachedSignInDays(d)
            end
            CCSafeNotificationCenter:postNotification('integrateSignInView:refresh')
        end )
    end
end

function integrateSignInController:getLostSignEvent()
	local lostSignEvent = self.m_lostSignEvent
	if not lostSignEvent then
	    lostSignEvent = utils.getEventClass(  ):create()
	    self.m_lostSignEvent = lostSignEvent
	end
	return lostSignEvent
end

return integrateSignInController

