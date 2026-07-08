-- 周年庆BP
local GreenServerNewBpController = class("GreenServerNewBpController")
local _instance = nil
function GreenServerNewBpController.getInstance()
	if _instance == nil then
		_instance = GreenServerNewBpController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end

function GreenServerNewBpController:ctor()
    self.m_activityId = "57760"
    self.m_curLevel = 0 
    self.m_levelInfo = {}
    self.m_rewardState = {}
    self.m_giftInfo = {}

    self.RewardStateDefine = {
        No = 0, -- 不可领
        Yes = 1, -- 可领
        Finish = 2 -- 已领
    }
end

-- 必须实现的函数，按钮显示
function GreenServerNewBpController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("green_server_growth_fund") then 
        return false
    end
    local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
    if not string.isNilOrEmpty(needLv) then
        local cityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) > cityLv then
            return false
        end 
    end

    local open = ActivityController.getInstance():isActivityOpenWithTime(self.m_activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function GreenServerNewBpController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function GreenServerNewBpController:createView(viewSize)
    local view = Drequire("game.GreenServerNewBp.GreenServerNewBpView"):create(self.m_activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function GreenServerNewBpController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

function GreenServerNewBpController:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.m_activityId, "desc_info"))
    return desc
end

-- 必须实现的函数:图片
function GreenServerNewBpController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServerNewBp_face")
    local icon = "jijin_icon_rukou.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function GreenServerNewBpController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    self:checkMainCityLv()
    if not self.isRequest then
        self.isRequest = true
        self:reqUIData()
    end
    local count = 0
    for _level, receives in pairs(self.m_rewardState) do
        local canGetReward = false
        for j, state in ipairs(receives) do
            if state == self.RewardStateDefine.Yes then
               canGetReward = true
               break
            end
        end
        if canGetReward then
            count = count + 1
        end
    end
    if count == 0 then
        count = self:checkRedPoint() and 1 or 0
    end
    return count
end

function GreenServerNewBpController:checkMainCityLv()
    local cityLv = FunBuildController:call("getMainCityLv")
    local cityStar = FunBuildController:call("getMainCityHonorLv")
    if not self.m_citylv then
        self.m_citylv = cityLv + cityStar
    else 
        if self.m_citylv ~= cityLv + cityStar then
            self.m_citylv = cityLv + cityStar
            self.isRequest = false
        end
    end
end

-- function GreenServerNewBpController:getGoPara()
--     local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.m_activityId, "para2")
--     return para2
-- end

function GreenServerNewBpController:reqUIData()
    utils.requestServer('greenServerGrowthFund.data', 
    {{"activityId", CCString:create(self.m_activityId)}}, nil, function(tbl)
        self:parseData(tbl)
        gNotifierCenter:trigger("GreenServerNewBpView_refresh", tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil)
end

function GreenServerNewBpController:parseData(tbl)
    if tbl.levelInfo then --经验奖励的array
        self.m_levelInfo = tbl.levelInfo or {}
        for i,v in ipairs(tbl.levelInfo) do
            v.index = i
            self.m_rewardState[v.level] = {}
            if v.receives ~= "" then
                local temp = string.split(v.receives, ",")
                for j, state in ipairs(temp) do
                    self.m_rewardState[v.level][tonumber(j)] = tonumber(state)
                end
            end
        end
    end
    self.m_giftInfo = tbl.giftInfo or {}
    if self.m_giftInfo[1] then
        self.m_giftId = self.m_giftInfo[1].exchangeId
        self.m_isBuy = self.m_giftInfo[1].isBuy == "1"
    end
end

function GreenServerNewBpController:getRewardState(level,index)
    level = tostring(level)
    local state = (self.m_rewardState and self.m_rewardState[level] and self.m_rewardState[level][index]) or 0
    return state
end

function GreenServerNewBpController:getRewardStateByLevel(level)
    local arr = self.m_rewardState and self.m_rewardState[tostring(level)] or {}
    return arr
end

-- 领奖/一键领取level=-1
function GreenServerNewBpController:reqTaskReward(level)
    utils.requestServer('greenServerGrowthFund.reward',
    {{"activityId",CCString:create( self.m_activityId)}, {"level", CCInteger:create(level)}}, nil, function(tbl)
        -- 更新奖励状态
        -- 此处最多会有2个奖励，客户端进行合并
        local total = {}
        local mult = 1
        if tbl.mult then 
            mult = tonumber(tbl.mult) 
        end
        local function merge(rewardArray,index)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    if rwd and rwd.value and rwd.value.rewardAdd then
                        local fixValue = tonumber(rwd.value.rewardAdd)*mult
                        rwd.value.rewardAdd = tostring(fixValue)
                    end
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.rewardArray1,1)
        merge(tbl.rewardArray2,2)

        if table.getn(total) > 0 then createTableFlyReward(total) end

        self:parseData(tbl,true)
        gNotifierCenter:trigger("GreenServerNewBpView_refresh",tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil) 
end 

function GreenServerNewBpController:getLevelInfo()
    return self.m_levelInfo
end

--循环等级之前的最大等级
-- function GreenServerNewBpController:getMaxLv()
--     return self.maxLv
-- end

function GreenServerNewBpController:getGiftId()
    return self.m_giftId
end

function GreenServerNewBpController:isGiftBuy()
    return self.m_isBuy
end

 -- 获取奖励解锁信息
function GreenServerNewBpController:getUnLockInfoByGroup(giftId)
    local ret = {}

    local info = {}
    info.groupId = 1
    info.activityId = self.m_activityId
    info.id = giftId
    info.buy = self:isGiftBuy(giftId)
    --exchange
    local exchange = LiBaoController.getInstance():getGoldExchangeItemById(info.id)
    info.exchange = exchange
    table.insert(ret, info)
    
    return ret
end

function GreenServerNewBpController:checkBPOneClick()
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("green_server_growth_fund_oneclick")
    return isOpen
end

-- function GreenServerNewBpController:getFirstRedKey()
--     local act = ActivityController:call("getActObj", tostring(self.m_activityId))
--     local startTime = act and act:getProperty("startTime") or 0
--     local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
--     local _playerUid = _playerInfo:getProperty("uid")
-- 	local key = "GreenServerNewBp" .._playerUid.."_".. startTime
--     return key
-- end

-- function GreenServerNewBpController:saveRedPoint()
--     if not self:checkOpen() then return end

--     local key = self:getFirstRedKey()
--     CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
--     --self:pushUpdateTipCountMsg()
-- end

function GreenServerNewBpController:checkRedPoint()
    return false
end

function GreenServerNewBpController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GreenServerNewBpController"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function GreenServerNewBpController:purge()
    _instance = nil
end

function GreenServerNewBpController:getActivityId()
    return self.m_activityId
end

function GreenServerNewBpController:getCanReceiveItemList()
    local t = {}
    local curLevel = FunBuildController:call("getMainCityLv")
    if curLevel == 30 then
        curLevel = curLevel + FunBuildController:call("getMainCityHonorLv")
    end
    for _, info in ipairs(self.m_levelInfo) do
        if curLevel >= tonumber(info.level) then
            local reward1 = GlobalData:call("getCachedRewardData", tostring(info.freeReward))
            local reward2 = GlobalData:call("getCachedRewardData", tostring(info.payReward))
            local rewardData1 = arrayToLuaTable(reward1)
            local rewardData2 = arrayToLuaTable(reward2)

            if self:getRewardState(tonumber(info.level), 1) ~= self.RewardStateDefine.Finish then
                for _, itemData in ipairs(rewardData1) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end

            if self:getRewardState(tonumber(info.level), 2) ~= self.RewardStateDefine.Finish then
                for _, itemData in ipairs(rewardData2) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end
        end
    end


    local giftArr = self:getGiftItemList()

    for _, item in ipairs(giftArr) do
        local itemId = item.value.id
        local num = tonumber(item.value.num)
        if not t[itemId] then
            t[itemId] = item
        else
            t[itemId].value.num = tostring(tonumber(t[itemId].value.num) + num)
        end
    end
    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end

    return arr
end

function GreenServerNewBpController:getAllItemList()
    local t = {}
    for _, info in ipairs(self.m_levelInfo) do
        local reward1 = GlobalData:call("getCachedRewardData", tostring(info.freeReward))
        local reward2 = GlobalData:call("getCachedRewardData", tostring(info.payReward))
        local rewardData1 = arrayToLuaTable(reward1)
        local rewardData2 = arrayToLuaTable(reward2)

        if self:getRewardState(tonumber(info.level), 1) ~= self.RewardStateDefine.Finish then
            for _, itemData in ipairs(rewardData1) do
                local id = itemData.value.id
                local num = tonumber(itemData.value.num)
                if not t[id] then
                    t[id] = itemData
                else
                    t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                end
            end
        end

        if self:getRewardState(tonumber(info.level), 2) ~= self.RewardStateDefine.Finish then
            for _, itemData in ipairs(rewardData2) do
                local id = itemData.value.id
                local num = tonumber(itemData.value.num)
                if not t[id] then
                    t[id] = itemData
                else
                    t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                end
            end
        end
    end


    local giftArr = self:getGiftItemList()

    for _, item in ipairs(giftArr) do
        local itemId = item.value.id
        local num = tonumber(item.value.num)
        if not t[itemId] then
            t[itemId] = item
        else
            t[itemId].value.num = tostring(tonumber(t[itemId].value.num) + num)
        end
    end


    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end

    return arr
end

function GreenServerNewBpController:getGiftItemList()
    local itemStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1")
    if string.isNilOrEmpty(itemStr) then
        return {}
    end

    local vec1 = string.split(itemStr, "|")
    local arr = {}
    for _, str in ipairs(vec1) do
        local vec2 = string.split(str, ";")
        if #vec2 == 2 then
            local t = {}
            t.type = "7"
            t.value = {}
            t.value.id = vec2[1]
            t.value.num = vec2[2]
            table.insert(arr, t)
        end
    end

    return arr
end

function GreenServerNewBpController:isCurLevel(index)
    if index == #self.m_levelInfo then
        return true
    end

    local info = self.m_levelInfo[index + 1]
    if info then
        local curLevel = FunBuildController:call("getMainCityLv")
        if curLevel == 30 then
            curLevel = curLevel + FunBuildController:call("getMainCityHonorLv")
        end
        if curLevel < tonumber(info.level) then
            return true
        end
    end
    return false
end

return GreenServerNewBpController
