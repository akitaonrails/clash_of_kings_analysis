-- 周年庆BP新兵种
local Anniversary11BPNACtl = class("Anniversary11BPNACtl")
local _instance = nil
function Anniversary11BPNACtl.getInstance()
	if _instance == nil then
		_instance = Anniversary11BPNACtl.new()
	end
	return _instance
end

BPRewardStatus = {
    REWARD_STATUS_NO            = "0", --不可以领取
    REWARD_STATUS_YES           = "1", --不可领取
    REWARD_STATUS_FINISHED      = "2",  --已领取
}

function Anniversary11BPNACtl:ctor()
    self.activityId = "57737"
    self.curLevel = 0 
    self.curExp = 0 --当前等级当前经验
    self.curMaxExp = 0 --当前等级总经验
    self.levelInfo = {}
    self.rewardState = {}
    self.giftInfo = {}
    self.isGiftBuyT = {}
    self.maxLv = 0
    self.maxLoopLv = 0
end

-- 必须实现的函数，按钮显示
function Anniversary11BPNACtl:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("festival_newBP_a") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function Anniversary11BPNACtl:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function Anniversary11BPNACtl:createView(viewSize)
    local view = Drequire("game.anniversary11.BP.Anniversary11BPNAView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function Anniversary11BPNACtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

function Anniversary11BPNACtl:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "desc"))
    return desc
end

-- 必须实现的函数:图片
function Anniversary11BPNACtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NA_face")
    CCLoadSprite:call("loadDynamicResourceByName", "Anniversary11NABP_face")
    local icon = "anni11bp_a_icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function Anniversary11BPNACtl:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqUIData()
    end
    local count = 0
    for _level, receives in pairs(self.rewardState) do
        local canGetReward = false
        for j,state in ipairs(receives) do
            if state == "1" then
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

function Anniversary11BPNACtl:getGoPara()
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para2")
    return para2
end

function Anniversary11BPNACtl:reqUIData()
    utils.requestServer( 'festival_main.data', 
    {{"activityId",CCString:create(self.activityId)}}, nil, function ( tbl )
        self:parseData(tbl,true)

        gNotifierCenter:trigger("msg_Anniversary11BPNA_refresh",tbl)
        self:pushUpdateTipCountMsg(true)
    end ,nil)
end

function Anniversary11BPNACtl:parseData(tbl,updMain)
    if tbl.curLevel then
        self.curLevel = tonumber(tbl.curLevel)
    end
    if tbl.curExp then
        self.curExp = tonumber(tbl.curExp)
    end
    if tbl.exp then
        self.curMaxExp = tonumber(tbl.exp)
    end
    if tbl.levelInfo then --经验奖励的array
        self.levelInfo = tbl.levelInfo or {}
        for i,v in ipairs(tbl.levelInfo) do
            self.rewardState[v.level] = {}
            if v.receives ~= "" then
                local temp = string.split(v.receives,",")
                for j,state in ipairs(temp) do
                    self.rewardState[v.level][tonumber(j)] = state
                end
            end
        end
    end
    self.giftInfo = tbl.giftInfo or {}
    for i,v in ipairs(tbl.giftInfo or {}) do
        self.isGiftBuyT[v.exchangeId] = v.isBuy == "1"
    end
end

function Anniversary11BPNACtl:getRewardState(level,index)
    level = tostring(level)
    local state = (self.rewardState and self.rewardState[level] and self.rewardState[level][index]) or 0
    return state
end

function Anniversary11BPNACtl:getRewardStateByLevel(level)
    local arr = self.rewardState and self.rewardState[tostring(level)] or {}
    return arr
end

-- 领奖/一键领取level=-1
function Anniversary11BPNACtl:reqTaskReward(level)
    utils.requestServer( 'festival_main.reward',
    {{"activityId",CCString:create( self.activityId)},{"level",CCInteger:create(level)}}, nil, function ( tbl )
        -- 更新奖励状态
        -- 此处最多会有三个奖励，客户端进行合并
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
        merge(tbl.rewardArray3,3)
        if table.getn(total) > 0 then createTableFlyReward(total) end

        self:parseData(tbl,true)
        gNotifierCenter:trigger("msg_Anniversary11BPNA_refresh",tbl)
        self:pushUpdateTipCountMsg(true)
    end ,nil) 
end 

--bp任务表
function Anniversary11BPNACtl:getBPLevelConfigs()
    if table.isNilOrEmpty(self.bpLevelConfig)  then
        self.bpLevelConfig = {}
        local xmlData = luaXmlController:getGroupByKey("festival_reward")
        local loopLvConfig = {}
        for k,v in pairs(xmlData) do
            if v.activityId == self.activityId then
                local temp = string.split(v.stage,"-")
                local level = tonumber(temp[1])
                if level > 0 then
                    if #temp > 1 then
                        v.isLoop = true
                        table.insert( loopLvConfig,v)
                        if tonumber(temp[2]) > self.maxLoopLv then
                            self.maxLoopLv = tonumber(temp[2])
                        end
                    else
                        self.bpLevelConfig[level]= v
                        if level > self.maxLv then
                            self.maxLv = level
                            self.maxLoopLv = level
                        end
                    end
                end
            end
        end
        for i,v in ipairs(loopLvConfig) do
            table.insert(self.bpLevelConfig,v)
        end
    end
    return self.bpLevelConfig or {}
end

--循环等级之前的最大等级
function Anniversary11BPNACtl:getMaxLv()
    return self.maxLv
end

function Anniversary11BPNACtl:getGiftIds()
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.activityId, "para1")  
    local temp = string.split(para1,";")
    return temp
end

function Anniversary11BPNACtl:isGiftBuy(id)
    if self.isGiftBuyT[id] then
        return true
    end
    return false
end

 -- 获取奖励解锁信息
function Anniversary11BPNACtl:getUnLockInfoByGroup(giftIds)
    local ret = {}
    for i = 1, 2 do
        local info = {}
        info.groupId = 1
        info.activityId = self.activityId
        info.id = giftIds[i]
        info.buy = self:isGiftBuy(giftIds[i])
        --exchange
        local exchange = LiBaoController.getInstance():getGoldExchangeItemById(info.id)
        info.exchange = exchange
        table.insert(ret, info)
    end
    return ret
end

function Anniversary11BPNACtl:checkBPOneClick()
    local isOpen = CCCommonUtilsForLua:isFunOpenByKey("festival_newBP_oneclick_a")
    return isOpen
end

function Anniversary11BPNACtl:getFirstRedKey()
    local act = ActivityController:call("getActObj", tostring(self.activityId))
    local startTime = act and act:getProperty("startTime") or 0
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local _playerUid = _playerInfo:getProperty("uid")
	local key = "ANNI11_BPNA_RED_SAVE_" .._playerUid.."_".. startTime
    return key
end

function Anniversary11BPNACtl:saveRedPoint()
    if not self:checkOpen() then return end

    local key = self:getFirstRedKey()
    CCUserDefault:sharedUserDefault():setBoolForKey(key, false)
    
    self:pushUpdateTipCountMsg()
end

function Anniversary11BPNACtl:checkRedPoint()
    local key = self:getFirstRedKey()
    local isFirst = cc.UserDefault:getInstance():getBoolForKey(key, true)
    return isFirst
end

function Anniversary11BPNACtl:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.activityId)), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_A, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    end
end

function Anniversary11BPNACtl:purge()
    _instance = nil
end

return Anniversary11BPNACtl
