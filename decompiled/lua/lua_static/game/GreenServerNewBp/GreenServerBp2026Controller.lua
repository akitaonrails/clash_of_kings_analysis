-- 新手常规城建BP
local GreenServerBp2026Controller = class("GreenServerBp2026Controller")
local _instance = nil
function GreenServerBp2026Controller.getInstance()
	if _instance == nil then
		_instance = GreenServerBp2026Controller.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end

function GreenServerBp2026Controller:ctor()
    self.m_activityId = "57771"
    self.m_curLevel = 0 
    self.m_levelInfo = {}
    self.m_rewardState = {}
    self.m_giftInfo = {}
    self.m_startTime = 0
    self.m_endTime = 0
    self.m_curPoints = 0
    self.m_bpLevelConfig = {}
    self.m_bpProgressPoints = 0
    self.m_bpNeedPoints = 0
    self.m_bpPercent = 0
    self.m_bpIsMax = false
    self.isRequest = false

    self.RewardStateDefine = {
        No = 0, -- 不可领
        Yes = 1, -- 可领
        Finish = 2 -- 已领
    }
end

-- 必须实现的函数，按钮显示
function GreenServerBp2026Controller:checkOpen()
    --开关开启
    local isFunOn = CCCommonUtilsForLua:isFunOpenByKey("green_server_build_bp_2026_fun")

    --大本等级满足
    local isLvOK = false
    local needLv = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
    if not string.isNilOrEmpty(needLv) then
        local cityLv = FunBuildController:call("getMainCityLv")
        if tonumber(needLv) <= cityLv then
            isLvOK = true
        end 
    end

    --活动时间
    local isActTime = false
    if self.m_startTime > 0 and self.m_endTime > 0 then
        local nowTime = getTimeStamp()
        isActTime = nowTime >= self.m_startTime and nowTime < self.m_endTime
    end

    local isOpen = isFunOn and isLvOK and isActTime
    return isOpen
end

function GreenServerBp2026Controller:updateActTime(tbl)
    if not tbl then
        return
    end
    if tbl.startTime then
        self.m_startTime = (tonumber(tbl.startTime) or 0)/1000
    end
    if tbl.endTime then
        self.m_endTime = (tonumber(tbl.endTime) or 0)/1000
    end
    self:pushUpdateTipCountMsg(true)
    gNotifierCenter:trigger("GreenServerBp2026View_refresh", tbl)
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function GreenServerBp2026Controller:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function GreenServerBp2026Controller:createView(viewSize)
    local view = Drequire("game.GreenServerNewBp.GreenServerBp2026View"):create(self.m_activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function GreenServerBp2026Controller:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

function GreenServerBp2026Controller:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.m_activityId, "desc_info"))
    return desc
end

-- 必须实现的函数:图片
function GreenServerBp2026Controller:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServer2026Bp_face")
    local icon = "icon_GreenServer2026Bp.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function GreenServerBp2026Controller:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    
    --首次请求界面数据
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

--请求主界面数据
function GreenServerBp2026Controller:reqUIData()
    utils.requestServer('greenServerBuild.data', 
    {{"activityId", CCString:create(self.m_activityId)}}, nil, function(tbl)
        self:parseData(tbl)
        gNotifierCenter:trigger("GreenServerBp2026View_refresh", tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil)
end

function GreenServerBp2026Controller:parseData(tbl)
    if not tbl then
        return
    end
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
    if tbl.giftInfo then
        self.m_giftInfo = tbl.giftInfo or {}
        if self.m_giftInfo[1] then
            self.m_giftId = self.m_giftInfo[1].exchangeId
            self.m_isBuy = self.m_giftInfo[1].isBuy == "1"
        end
    end

    local points = tbl.points or tbl.curPoints
    if points ~= nil then
        self.m_curPoints = tonumber(points) or 0
    end
    self:updateBPProgressData()
end

function GreenServerBp2026Controller:getRewardState(level,index)
    level = tostring(level)
    local state = (self.m_rewardState and self.m_rewardState[level] and self.m_rewardState[level][index]) or 0
    return state
end

function GreenServerBp2026Controller:getRewardStateByLevel(level)
    local arr = self.m_rewardState and self.m_rewardState[tostring(level)] or {}
    return arr
end

-- 领奖
function GreenServerBp2026Controller:reqTaskReward(level)
    utils.requestServer('greenServerBuild.reward',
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
        tbl.scrollToNotRewardCell = true
        gNotifierCenter:trigger("GreenServerBp2026View_refresh",tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil) 
end 

--购买等级
function GreenServerBp2026Controller:reqBuyLevel(level)
    level = tonumber(level) or 0
    if level <= 0 then
        return
    end

    utils.requestServer('greenServerBuild.buyLevelGold',
    {{"activityId", CCString:create(self.m_activityId)}, {"level", CCInteger:create(level)}}, nil, function(tbl)
        if tbl and tbl.rewardExp then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("165823", tbl.rewardExp))
        end
        SoundController:call("sharedSound"):call("playEffects", SoundName.push_harbor)
        self:parseData(tbl or {})
        gNotifierCenter:trigger("GreenServerBp2026View_refresh", tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil)
end

function GreenServerBp2026Controller:getLevelInfo()
    return self.m_levelInfo
end

function GreenServerBp2026Controller:getCurPoints()
    return self.m_curPoints or 0
end

function GreenServerBp2026Controller:getBPLevelConfigs()
    if table.isNilOrEmpty(self.m_bpLevelConfig) then
        self.m_bpLevelConfig = {}
        local xmlData = luaXmlController:getGroupByKey("festival_reward")
        for k, v in pairs(xmlData or {}) do
            if tostring(v.activityId) == tostring(self.m_activityId) then
                local stage = tonumber(v.stage) or 0
                if stage > 0 then
                    self.m_bpLevelConfig[stage] = v
                end
            end
        end
    end
    return self.m_bpLevelConfig
end

function GreenServerBp2026Controller:updateBPProgressData()
    local configs = self:getBPLevelConfigs()
    local curPoints = self:getCurPoints()
    local curLevel = 0
    local curLevelPoint = 0
    local nextLevelPoint = 0
    local maxLevel = 0
    local maxLevelPoint = 0

    local level = 1
    while configs[level] do
        local point = tonumber(configs[level].point) or 0
        maxLevel = level
        maxLevelPoint = point
        if curPoints >= point then
            curLevel = level
            curLevelPoint = point
            level = level + 1
        else
            nextLevelPoint = point
            break
        end
    end

    if maxLevel > 0 and curPoints >= maxLevelPoint then
        self.m_curLevel = maxLevel
        self.m_bpProgressPoints = 0
        self.m_bpNeedPoints = 0
        self.m_bpPercent = 100
        self.m_bpIsMax = true
        return
    end

    local needPoints = nextLevelPoint - curLevelPoint
    local progressPoints = curPoints - curLevelPoint
    local percent = 100
    if needPoints > 0 then
        progressPoints = math.max(math.min(progressPoints, needPoints), 0)
        percent = progressPoints / needPoints * 100
    else
        progressPoints = 0
    end

    self.m_curLevel = curLevel
    self.m_bpProgressPoints = progressPoints
    self.m_bpNeedPoints = needPoints
    self.m_bpPercent = percent
    self.m_bpIsMax = false
end

function GreenServerBp2026Controller:getBuyLevelGold(info, index)
    if not info then
        return 0
    end
    local gold = info.need_gold or info.needGold or info.gold or info.buyGold or info.costGold or info.price
    gold = tonumber(gold)
    if gold then
        return gold
    end
    return math.max(tonumber(index) or 1, 1) * 100
end

function GreenServerBp2026Controller:getEndTime()
    return self.m_endTime or 0
end

function GreenServerBp2026Controller:getGiftId()
    return self.m_giftId
end

function GreenServerBp2026Controller:isGiftBuy()
    return self.m_isBuy
end

 -- 获取奖励解锁信息
function GreenServerBp2026Controller:getUnLockInfoByGroup(giftId)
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

function GreenServerBp2026Controller:checkBPOneClick()
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("build_bp_2026_fun_oneclick")
    return isOpen
end

-- function GreenServerBp2026Controller:getFirstRedKey()
--     local act = ActivityController:call("getActObj", tostring(self.m_activityId))
--     local startTime = act and act:getProperty("startTime") or 0
--     local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
--     local _playerUid = _playerInfo:getProperty("uid")
-- 	local key = "GreenServerNewBp" .._playerUid.."_".. startTime
--     return key
-- end

-- function GreenServerBp2026Controller:saveRedPoint()
--     if not self:checkOpen() then return end

--     local key = self:getFirstRedKey()
--     CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
--     --self:pushUpdateTipCountMsg()
-- end

function GreenServerBp2026Controller:checkRedPoint()
    return false
end

function GreenServerBp2026Controller:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GreenServerBp2026Controller"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function GreenServerBp2026Controller:purge()
    _instance = nil
end

function GreenServerBp2026Controller:getActivityId()
    return self.m_activityId
end

function GreenServerBp2026Controller:getCanReceiveItemList()
    local t = {}
    for _, info in ipairs(self.m_levelInfo) do
        if self.m_curLevel >= tonumber(info.level) then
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

    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end

    return arr
end

function GreenServerBp2026Controller:getAllItemList()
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

    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end

    return arr
end

function GreenServerBp2026Controller:isCurLevel(index)
    if index == #self.m_levelInfo then
        return true
    end

    local info = self.m_levelInfo[index + 1]
    if info then
        if self.m_curLevel < tonumber(info.level) then
            return true
        end
    end
    return false
end

function GreenServerBp2026Controller:getJumpType()
    return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1") or "1"
end

function GreenServerBp2026Controller:getGiftPackName()
    return CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para3") or "53119937"
end

return GreenServerBp2026Controller
