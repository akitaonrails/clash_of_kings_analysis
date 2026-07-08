--[[ 
    领主试炼控制类
    2019.8.26   Awen
 ]]

local pairs = pairs;
local math = math;
local table = table;
local string = string;
local atoi = atoi;
local ipairs = ipairs

local BattlePassController = class("BattlePassController")
local ACT_ID = "57394"


local tabelRemove = function (arr, value)
    if arr == nil then
        return nil;
    end
    for i = #arr, 1, -1 do
        if value == arr[i] then
            table.remove(arr, i)
        end            
    end
    return arr
end

-----------------------消息协议-----------------------------
-- 请求主界面协议
local BattlePassDataCmd = class("BattlePassDataCmd", LuaCommandBase)
function BattlePassDataCmd.create()
    local ret = BattlePassDataCmd.new()
    ret:initWithName("festivalview.data")
    Dprint('BattlePassDataCmd.create', ACT_ID)
    ret:putParam("activityId", CCString:create(ACT_ID))
    ret:send()
end

function BattlePassDataCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("BattlePassDataCmd:handle error+++")
        return tbl
    end
    --dump(tbl, "BattlePassDataCmd:handleReceive+++ ")
    BattlePassController.getInstance():ackData(tbl)
    return true
end

-----------------------
-- 领取等级奖励
local BattlePassGetRewardCmd = class("BattlePassGetRewardCmd", LuaCommandBase)
function BattlePassGetRewardCmd.create(rewardType,level,rewardIndex)
    local ret = BattlePassGetRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(ACT_ID))
    ret:putParam("rewardType",  CCInteger:create(atoi(rewardType)))
    ret:putParam("level",  CCInteger:create(atoi(level)))
    ret:putParam("type",  CCInteger:create(rewardIndex))
    ret:send()
end

function BattlePassGetRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("BattlePassGetRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "BattlePassGetRewardCmd:handleReceive+++ ")
    BattlePassController.getInstance():dealReward(tbl.rewardArray)
    BattlePassController.getInstance():ackGetLevelReward(tbl)
    return true
end

-----------------------
--[[
    批量领取等级奖励
    params:"
        levelRewardTypeMapStr:  "1;0|1;2" ------- "层数;列数|层数;列数"
]]
local BattlePassGetLevelRewardsCmd = class("BattlePassGetLevelRewardsCmd", LuaCommandBase)
function BattlePassGetLevelRewardsCmd.create(rewardType, levelRewardTypeMapStr)
    local ret = BattlePassGetLevelRewardsCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(ACT_ID))
    ret:putParam("rewardType",  CCInteger:create(atoi(rewardType)))
    ret:putParam("levelRewardTypeMapStr",  CCString:create(levelRewardTypeMapStr))
    ret:send()
end

function BattlePassGetLevelRewardsCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("BattlePassGetLevelRewardsCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "BattlePassGetLevelRewardsCmd:handleReceive+++ ")
    BattlePassController.getInstance():dealReward(tbl.rewardArrayArray, true)
    BattlePassController.getInstance():ackGetLevelMultReward(tbl)
    return true
end

-----------------------
-- 领取任务奖励
local BattlePassGetTaskRewardCmd = class("BattlePassGetTaskRewardCmd", LuaCommandBase)
function BattlePassGetTaskRewardCmd.create(rewardType,taskId,battlePassRewardType)
    local ret = BattlePassGetTaskRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(ACT_ID))
    ret:putParam("rewardType", CCInteger:create(rewardType))
    if CCCommonUtilsForLua:isFunOpenByKey("battlepass_one_click") then
        ret:putParam("battlePassRewardType", CCInteger:create(battlePassRewardType)) 
    else
        ret:putParam("taskId", CCString:create(taskId)) 
	end
    ret:send()
end

function BattlePassGetTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("BattlePassGetTaskRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "BattlePassGetTaskRewardCmd:handleReceive+++ ")
    BattlePassController.getInstance():dealReward(tbl.taskRewardArray)
    BattlePassController.getInstance():ackGetTaskReward(tbl)
    return true
end

-----------------------
-- 领取宝箱奖励
local BattlePassGetBoxRewardCmd = class("BattlePassGetBoxRewardCmd", LuaCommandBase)
function BattlePassGetBoxRewardCmd.create(num,rewardType)
    local ret = BattlePassGetBoxRewardCmd.new()
    ret:initWithName("festivalview.reward")
    ret:putParam("activityId", CCString:create(ACT_ID))
    ret:putParam("num", CCInteger:create(num))
    ret:putParam("rewardType", CCInteger:create(rewardType))
    ret:send()
end

function BattlePassGetBoxRewardCmd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    if type(tbl) == "boolean" then
        Dprint("BattlePassGetBoxRewardCmd:handle error+++")
        return tbl
    end
    -- dump(tbl, "BattlePassGetBoxRewardCmd:handleReceive+++ ")
    CCSafeNotificationCenter:postNotification("BattlePassBoxView.getBoxRwd",params)
    return true
end

---使用  vip道具 协议
local BattlePassUseVipItemCmd = class("BattlePassUseVipItemCmd", LuaCommandBase)
function BattlePassUseVipItemCmd.create(activityId,useNum)
    local ret = BattlePassUseVipItemCmd.new()
    ret:initWithName("festivalview.donate")
    ret:putParam("activityId", CCString:create(activityId))
    ret:putParam("useNum", CCInteger:create(useNum))
    ret:send()
end

function BattlePassUseVipItemCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("BattlePassUseVipItemCmd:handle error+++")
        return tbl
    end
    BattlePassController.getInstance():parseUseVipItemData(tbl)
    return true
end

-----------------------消息协议-end----------------------------

local _instance = _instance or nil
function BattlePassController.getInstance()
	if _instance == nil then
		_instance = BattlePassController.new()
	end
	return _instance
end

function BattlePassController:ctor()
    self.taskData = {}
    self.levelData = {}
    self.leftTime = 0
    self.maxLevel = 0	
    self.vipPrice = 0
    self.rewardXMLData = {}
    self.battlepass_task_xml = "battlepass_task"
    self.m_hasGetReward = nil

    local rewardXMLData = CCCommonUtilsForLua:getGroupByKey("battlepass_reward")
    for k,v in pairs(rewardXMLData or {}) do
        if not self.rewardXMLData[v.reward_type] then
            self.rewardXMLData[v.reward_type] = {}
        end
        self.rewardXMLData[v.reward_type][v.item] = v
    end
    -- dump(self.rewardXMLData, "self.rewardXMLData is: ")

    self.taskXmlData = {}  --组id为key
    local _xmlData = CCCommonUtilsForLua:getGroupByKey( self.battlepass_task_xml)
    for k,v in pairs(_xmlData or {}) do
        if v.group then
            self.taskXmlData[v.group] = self.taskXmlData[v.group] or {}
            table.insert(self.taskXmlData[v.group], {id = v.id, index = v.index})
        end
    end
    for k,v in pairs(self.taskXmlData or {}) do
        table.sort(v, function(a, b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
    -- dump(self.taskXmlData, "self.taskXmlData is: ")
end

-- 打开主界面
function BattlePassController:openView()
    local view = Drequire("game.activity.battlepass6.BattlePassView").create()
    PopupViewController:addPopupInView(view)
end

-- 获取活动剩余时间
function BattlePassController:getActivityLeftTime()
    local leftTime = 0
    if CCCommonUtilsForLua:isFunOpenByKey("battlepass_3level") then
        local act = ActivityController:call("getActObj", ACT_ID)
        if act then
            local startTime = act:getProperty("startTime")
            local endTime = act:getProperty("endTime")
            local now = getWorldTime()
            if startTime <= now and now < endTime then
                leftTime = endTime - now
            end
        end    
    end
    return leftTime
end

-- 请求数据
function BattlePassController:reqData()
    BattlePassDataCmd.create()
end

---解析数据
function BattlePassController:ackData( tbl)
    -- dump(tbl,"FestivalActivitiesRankRwdsCtlr:ackData-----",10)
    self.level = atoi(tbl.level)    --当前等级
    self.exp = atoi(tbl.exp)        --当前经验

    self.isVipUnlock = tbl.unlock ~= "0"                --解锁vip标识
    self.isSuperVipUnlock = tbl.superPayUnlock ~= "0"   --解锁超级vip标识
    self.maxLevel = atoi (tbl.maxLevel)
    self.openBoxCfg = tbl.openBoxCfg or {}
    self.commonRewardId = self.openBoxCfg.commonRewardId or ""
    self.grandPrizeId = self.openBoxCfg.grandPrizeId or ""
    self.seniorRewardId = self.openBoxCfg.seniorRewardId or ""
    
    self.exchangeId = tbl.exchangeId or ""              --VIP礼包Id
    self.superExchangeId = tbl.superExchangeId or ""    --超级VIP礼包Id
    self.taskOverTime = (atoi(tbl.taskOverTime)) / 1000
   
    --处理任务数据
    self:ackTaskData(tbl)

    --处理等级数据
    local _hasGetReward = {}
    table.insert(_hasGetReward, string.split(tbl.freeMark or "", ";"))      --已经领取了哪些等级的免费奖励
    table.insert(_hasGetReward, string.split(tbl.payMark or "", ";"))       --已经领取了哪些等级的付费奖励
    table.insert(_hasGetReward, string.split(tbl.superPayMark or "", ";"))  --已经领取了哪些等级的超级付费奖励
    local _isUnlock = {true, self.isVipUnlock, self.isSuperVipUnlock}
    
    self.levelData = {}

    for k,v in pairs(tbl.levelConfigObject or {}) do
        local _level = atoi(k)
        if _level > 0 then
            local item = {}  
            item.point = atoi(v.points)
            item.level = _level
            
            item.rewards = {}
            -- 免费奖励数据（可能没有）
            local _reward1 = self:setReward(k, v.freeReward, "1", _hasGetReward[1], _isUnlock[1])
            table.insert(item.rewards, _reward1)

            -- 付费奖励数据（可能没有）
            local _reward2 = self:setReward(k, v.payReward, "2", _hasGetReward[2], _isUnlock[2])
            table.insert(item.rewards, _reward2)

            -- 超级vip奖励数据（可能没有）
            local _reward3 = self:setReward(k, v.superPayReward, "3", _hasGetReward[3], _isUnlock[3])
            table.insert(item.rewards, _reward3)

            table.insert(self.levelData, item)
        end                 
    end

    if #self.levelData > 0 then
        table.sort( self.levelData,function (a,b)
            return atoi(a.level) < atoi(b.level)
        end)

        --更新每一个等级的需要积分
        for i=1, #self.levelData do
            if self.levelData[i].level > 0 and i > 1 then
                self.levelData[i].curLevelPoint = self.levelData[i-1].point + self.levelData[i-1].curLevelPoint
            else
                self.levelData[i].curLevelPoint = self.levelData[i].point or 0
            end  
        end     
    end    

    -- 新增 循环等级
    self:setLoopLevelState(tbl, _hasGetReward, _isUnlock)
    self.m_hasGetReward = _hasGetReward

    --幸运之星数据
    self.notice  = {}
    if tbl.noticeHistoryArray then
        if #tbl.noticeHistoryArray > 0 then
            for i, v in ipairs(tbl.noticeHistoryArray) do
                local nameStr = table.concat({"[",v.para[1],"]",v.para[3]})
                local itemStr = getLang(CCCommonUtilsForLua:call("getPropById",v.para[4], "name")).."x"..v.para[5]
                local data = {name = nameStr,item = itemStr,time = atoi(v.para[6]),uid = v.para[2]}
                table.insert(self.notice,data)
            end
            table.sort( self.notice, function (a,b)
                return a.time > b.time
            end)
        end
    end

    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh") 
    
    --刷新icon小红点
    if tbl.infoDic.activityId == ACT_ID then
        local count = self:getAllCanGetRewardCount()
        local dict1 = CCDictionary:create()
        dict1:setObject(CCString:create(count), "finishTaskNum")
        CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassIconRedDot_refresh",dict1)
    end
end

--处理任务数据
function BattlePassController:ackTaskData(tbl)
    if table.isNilOrEmpty(tbl.taskArray) then return end
    self.taskData = {} 
    for k,v in pairs(tbl.taskArray or {}) do
        local item = {}
        item.taskId = v.taskId
        item.point = v.point    --完成此任务可获得的经验点数
        item.target = atoi(v.targetNum)
        item.process = math.min(atoi(v.process), item.target)
        item.dialog = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "task_dialog")
        item.jump_type = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "task_go_type")
        item.jumpTarget = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "task_go")
        item.index = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "index")
        item.group = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "group")
        item.rewardId = v.rewardId
        item.isreward = atoi(v.finishCount) >= 1    --是否已领取奖励
        item.type = CCCommonUtilsForLua:call("getPropByIdGroup",  self.battlepass_task_xml, v.taskId, "open_type")
        self.taskData[item.type] = self.taskData[item.type] or {}
        table.insert(self.taskData[item.type], item)
    end
    for _,v in pairs(self.taskData or {}) do
        table.sort(v, function (a, b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
end

function BattlePassController:reqCompose(itemId,pernum,targetId,isUseGold)
    utils.requestServer( 'item.compose', 
    {{"itemId",CCString:create(itemId)},{"pernum",CCInteger:create(pernum)},{"allneed",CCInteger:create(1)},
    {"targetId",CCString:create(targetId)},{"useGold",CCBool:create(isUseGold)}}, nil, function ( tbl )
       self:parseCompose(tbl)
    end )
end
function BattlePassController:parseCompose(tbl)
 
    local targetId = tbl.infoDic.targetId
    local pernum = atoi(tbl.infoDic.pernum)
    local itemId = tbl.infoDic.itemId
    local info = ToolController:call("getToolInfoByIdForLua",atoi(targetId))
    local count = info and info:call("getCNT") or 0
    ToolController:call("addTool", atoi(targetId), atoi(count) + pernum,tbl.uuid) 
    
    
    info =  ToolController:call("getToolInfoByIdForLua",atoi(itemId))
    if info then
        local useCount = atoi(CCCommonUtilsForLua:call("getPropById",itemId, "para3"))
        
        info:call("setCNT",math.max(info:call("getCNT") - pernum * useCount,0))
    end
   
    CCSafeNotificationCenter:postNotification(MSG_REFREASH_TOOL_DATA,CCString:create(itemId))

end
-- 设置奖励数据
function BattlePassController:setReward(key, data, xmlType, hasGetList, isUnlock)
    local _reward = {}
    if data and data[1] then
        -- 奖励参数
        _reward.itemId = data[1].value.id
        _reward.itemNum = data[1].value.num
        if atoi(data[1].type) == RewardTypeConfig.R_EQUIP then
            _reward.type = 1
        elseif atoi(data[1].type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
            _reward.type = 2
        else
            _reward.type = 0
        end
        -- 是否加特效
        _reward.hot = false
        local _xmlData = self.rewardXMLData[xmlType]
        if _xmlData and _xmlData[_reward.itemId] then
            _reward.hot = atoi(_xmlData[_reward.itemId].hot) == 1
        end

        -- 设置状态
        _reward.state = -1  --2：已领过 1：已解锁还未领 0：未解锁
        for i=1, #hasGetList do
            if key == hasGetList[i] then
                _reward.state = 2   
                break
            end
        end

        if _reward.state < 0 then
            _reward.state = (isUnlock and self.level >= atoi(key)) and 1 or 0
        end
    end
    return _reward
end

-- 获取用于显示的任务数据
function BattlePassController:getTaskForShow(tag)
    -- dump(self.taskData, 'BattlePassController:getTaskForShow  '..tag)
    local _data = {}
    for _,v in ipairs(self.taskData[tag] or {}) do
        if v.group == nil or v.group == "" then
            table.insert(_data, v)
        else
            local _groupSize = 1
            if self.taskXmlData and self.taskXmlData[v.group] then
                _groupSize = #self.taskXmlData[v.group]
            end
            if _groupSize == 1 then
                table.insert(_data, v)
            else
                for ii,vv in ipairs(self.taskXmlData[v.group] or {}) do
                    if vv.isAd then    --如果该组已经有任务被添加
                        break
                    end
                    if v.taskId == vv.id then
                        -- 如果该任务已经被领取
                        if v.isreward then
                            -- 如果该任务是组最后一个也添加
                            if ii == _groupSize then
                                table.insert(_data, v)
                                break
                            end
                        else
                            vv.isAd = true
                            table.insert(_data, v)
                            break
                        end
                    end
                end
            end
        end
    end

    -- 恢复数据
    for _,v in pairs(self.taskXmlData or {}) do
        if #v > 1 then
            for _,vv in pairs(v or {}) do
                if vv.isAd then
                    vv.isAd = nil
                end
            end
        end
    end
    -- 排序
    table.sort(_data, function(a, b)
        local isRewardA = a.isreward and 1 or 0
        local isRewardB = b.isreward and 1 or 0
        local indexA = atoi(a.index)
        local indexB = atoi(b.index)
        if isRewardA == isRewardB then
            local isCompA = atoi(a.process) >= atoi(a.target)
            local isCompB = atoi(b.process) >= atoi(b.target)
            if isCompA == isCompB then
                return indexA < indexB
            else
                return isCompA
            end
        else
            return isRewardA < isRewardB
        end
        return indexA < indexB
    end)
    return _data
end

-- 任务是否超时
function BattlePassController:isTaskOverTime()
    if self.taskOverTime > 0 then
        return getWorldTime() > self.taskOverTime
    end
    return false
end

-------------------
-- 获取道具数据，1：箱子    2：钥匙
function BattlePassController:getGoodsArray()
    if nil == self.goodsArr and self.openBoxCfg then
        self.goodsArr = {}
        local _goodsArr = string.split(self.openBoxCfg.cost or "", "|")
        for i,v in ipairs(_goodsArr or {}) do
            local _itemArr = string.split(_goodsArr[i], ";")
            if #_itemArr > 1 then
                table.insert(self.goodsArr, _itemArr[1])
            end
        end
    end
    return self.goodsArr
end

--获得可领取奖励领取数
function BattlePassController:getCanGetRewardCount(type)
    local count = 0
    local typeId = tostring(type)
    -- dump(self.taskData[typeId],"getCanGetRewardCount---")
    if self.taskData[typeId] then
        for i=1, #self.taskData[typeId] do
            local data = self.taskData[typeId][i]
            if atoi(data.process) >= atoi(data.target) and (not data.isreward) then
                -- Dprint('BattlePassController:getCanGetRewardCount', data.taskId)
                count = count +1
            end
        end
    end
    return count   
end

--获得任务全部可领取的数据
function BattlePassController:getAllCanGetRewardCount()
    local count = 0
    for i=1,2 do
        count = count + self:getCanGetRewardCount(i)        
    end
    return count
end

-- 获取各类总奖励
function BattlePassController:getRewardsByType(type)
    self.rewardData = self.rewardData or {}
    if self.rewardData[type] then
        return self.rewardData[type]
    end
    
    local _tempReward = {}
    for i,v in ipairs(self.levelData or {}) do
        for i = 1, 3 do
            _tempReward[i] = _tempReward[i] or {}
            if v.rewards[i].itemId then
                if _tempReward[i][v.rewards[i].itemId] then
                    local _num = _tempReward[i][v.rewards[i].itemId].itemNum
                    _tempReward[i][v.rewards[i].itemId].itemNum = atoi(_num) + atoi(v.rewards[i].itemNum)
                else
                    _tempReward[i][v.rewards[i].itemId] = clone(v.rewards[i])
                end
            end
        end
    end
    for i = 1, 3 do
        self.rewardData[i] = self.rewardData[i] or {}
        for _,vv in pairs(_tempReward[i] or {}) do
            table.insert(self.rewardData[i], vv)
        end
    end
    return self.rewardData[type] 
end

-------------------
-- 请求领取等级奖励
function BattlePassController:reqGetLevelReward(rewardType,level,type)
    Dprint("BattlePassController:reqGetLevelReward",rewardType,level,type)
    BattlePassGetRewardCmd.create(rewardType,level,type)
end

--[[
    请求批量领取等级奖励
    param: canGetList  某等级可领取奖励的索引列表
    ]]
function BattlePassController:reqGetLevelMultReward(rewardType,level,canGetList)
    Dprint("BattlePassController:reqGetLevelMultReward",rewardType, level )
    local levelRewardTypeMapStr = ""
    for k, rewardType in ipairs(canGetList) do
        local temp = string.format("%d;%d", level, rewardType)
        levelRewardTypeMapStr = levelRewardTypeMapStr .. temp
        if k ~= #canGetList then
            levelRewardTypeMapStr = levelRewardTypeMapStr .. "|"
        end
    end
    BattlePassGetLevelRewardsCmd.create(rewardType, levelRewardTypeMapStr)
end

-- 循环关卡 领取奖励
function BattlePassController:reqGetLoopLevelMultReward(rewardType, colectLevels, _type)
    local levelRewardTypeMapStr = self:getLooplevelRewardStr(rewardType, colectLevels, _type)
    if 1 == rewardType then
        if not string.isNilOrEmpty(levelRewardTypeMapStr) then
            self:reqGetLevelReward(rewardType, levelRewardTypeMapStr, _type)
        end
        return nil
    end

    BattlePassGetLevelRewardsCmd.create(4, levelRewardTypeMapStr)
end

function BattlePassController:getLooplevelRewardStr(rewardType, colectLevels, _type)
    local levelRewardTypeMapStr = ""
    local getLevelRewardStr = function(rewardType, levels) 
        local levelStr = ""
        local _count = 0
        for l, level in ipairs(levels or {}) do
            _count = _count + 1
            local temp = string.format("%d;%d", level, rewardType)
            if levelStr ~= "" then
                levelStr = levelStr .. "|" .. temp
            else
                levelStr = levelStr .. temp
            end
        end
        return levelStr
    end

    if 1 == rewardType then
        if colectLevels[_type + 1] ~= nil and #colectLevels[_type + 1]> 0 then
            levelRewardTypeMapStr = colectLevels[_type + 1][1]
        end
        return levelRewardTypeMapStr
    end

    levelRewardTypeMapStr = levelRewardTypeMapStr .. getLevelRewardStr(0, colectLevels[1])

    if self.isVipUnlock then
        local levelStr = getLevelRewardStr(1, colectLevels[2])
        if 0 ~= #levelStr then
            levelRewardTypeMapStr = 0 == #levelRewardTypeMapStr and levelRewardTypeMapStr or levelRewardTypeMapStr .. "|"
            levelRewardTypeMapStr = levelRewardTypeMapStr .. levelStr
        end        
    end

    if self.isSuperVipUnlock then
        local levelStr = getLevelRewardStr(2, colectLevels[3])
        if 0 ~= #levelStr then
            levelRewardTypeMapStr = 0 == #levelRewardTypeMapStr and levelRewardTypeMapStr or levelRewardTypeMapStr .. "|"
            levelRewardTypeMapStr = levelRewardTypeMapStr .. levelStr
        end
    end
    return levelRewardTypeMapStr
end

-- 试炼领取一键（等级和循环）
function BattlePassController:reqGetLevelMultRewardBatch()
    local str = ""
    for _,v in ipairs(self.levelData or {}) do
        if self.level >= v.level then
            if v.isLoopLevel then
                local loopStr = self:getLooplevelRewardStr(4, v.colectLevels)
                if not string.isNilOrEmpty(loopStr) then
                    local prefix = string.isNilOrEmpty(str) and "" or "|"
                    str = str..prefix..loopStr
                end
            else
                for i,vv in ipairs(v.rewards or {}) do
                    if vv.state == 1 then
                        local prefix = string.isNilOrEmpty(str) and "" or "|"
                        local temp = string.format("%d;%d", v.level, i-1)
                        str = str..prefix..temp
                    end
                end
            end
        end
	end
    BattlePassGetLevelRewardsCmd.create(4, str)
end

function BattlePassController:ackGetLevelReward(tbl)
    -- dump(tbl,"BattlePassController----ackGetLevelReward---")
    local level = atoi(tbl.infoDic.level)
    local type = atoi(tbl.infoDic.type)

    if level > self.maxLevel then   -- 31 32 33 等 都是循环关卡领取奖励的
        local levelData = self:getLoopLevel(); -- 默认最后一个就是循环等级
        if levelData then
            local rewardType = type + 1
            levelData.colectLevels[rewardType] = tabelRemove(levelData.colectLevels[rewardType], level);
            if levelData.rewards[rewardType] then
                if levelData.rewards[rewardType].state == 1 then
                    if levelData.colectLevels[rewardType] == nil or #levelData.colectLevels[rewardType] == 0 then
                        levelData.rewards[rewardType].state = 2      --免费领取的等级奖励状态更新
                    end
                end                                                                                    
            end                                              
        end
    else
        -- body
        for i=1,#self.levelData do
            if self.levelData[i].level == level then            
                if type + 1 <= #self.levelData[i].rewards then
                    self.levelData[i].rewards[type + 1].state = 2
                end
                break
            end
        end

    end    

    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh") 
end

function BattlePassController:ackGetLevelMultReward(tbl)    
    if tbl.freeMark then
        local freeRecievedList = string.split(tbl.freeMark, ";")
        for k ,v in ipairs(freeRecievedList) do
            local level = atoi(v)
            if level > 0 then
                if level <= self.maxLevel then
                    local levelData = self.levelData[level]
                    if levelData.level == level then
                        if levelData.rewards[1] then
                            levelData.rewards[1].state = 2      --免费领取的等级奖励状态更新
                        end
                    end
                else    -- 超过最大等级 是新增的循环等级
                    local levelData = self:getLoopLevel() -- 默认最后一个就是循环等级
                    if levelData then
                        local rewardType = 1
                        levelData.colectLevels[rewardType] = tabelRemove(levelData.colectLevels[rewardType], level);
                        if levelData.rewards[rewardType] then
                    
                            if levelData.rewards[rewardType].state == 1 then
                                if levelData.colectLevels[rewardType] == nil or #levelData.colectLevels[rewardType] == 0 then
                                    levelData.rewards[rewardType].state = 2      --免费领取的等级奖励状态更新
                                end
                            end                                                                                    
                        end                                              
                    end                    
                end
            end
        end
    end

    if tbl.payMark then
        local payRecievedList = string.split(tbl.payMark, ";")
        for k ,v in ipairs(payRecievedList) do
            local level = atoi(v)
            if level > 0 then
                if level <= self.maxLevel then
                    local levelData = self.levelData[level]
                    if levelData.level == level then
                        if levelData.rewards[2] then
                            levelData.rewards[2].state = 2      --付费领取的等级奖励状态更新
                        end
                    end
                else    -- 超过最大等级 是新增的循环等级
                    local levelData = self:getLoopLevel()-- 默认最后一个就是循环等级
                    if levelData then
                        local rewardType = 2
                        levelData.colectLevels[rewardType] = tabelRemove(levelData.colectLevels[rewardType], level);
                        if levelData.rewards[rewardType] then
                            if levelData.rewards[rewardType].state == 1 then
                                if levelData.colectLevels[rewardType] == nil or #levelData.colectLevels[rewardType] == 0 then
                                    levelData.rewards[rewardType].state = 2      --免费领取的等级奖励状态更新
                                end
                            end                                                                                    
                        end                       
                    end  
                end
            end
        end
    end

    if tbl.superPayMark then
        local superPayRecievedList = string.split(tbl.superPayMark, ";")
        for k ,v in ipairs(superPayRecievedList) do
            local level = atoi(v)
            if level > 0 then
                if level <= self.maxLevel then
                    local levelData = self.levelData[level]
                    if levelData.level == level then
                        if levelData.rewards[3] then
                            levelData.rewards[3].state = 2      --超级付费领取的等级奖励状态更新
                        end
                    end
                else    -- 超过最大等级 是新增的循环等级
                    local levelData = self:getLoopLevel()-- 默认最后一个就是循环等级
                    if levelData then
                        local rewardType = 3
                        levelData.colectLevels[rewardType] = tabelRemove(levelData.colectLevels[rewardType], level);
                        if levelData.rewards[rewardType] then                        
                            if levelData.rewards[rewardType].state == 1 then
                                if levelData.colectLevels[rewardType] == nil or #levelData.colectLevels[rewardType] == 0 then
                                    levelData.rewards[rewardType].state = 2      --免费领取的等级奖励状态更新
                                end
                            end                                                                                    
                        end                                          
                    end
                end
            end
        end
    end

    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh") 
end

-------------------
-- 请求领取任务奖励
function BattlePassController:reqGetTaskReward(rewardType, taskId, battlePassRewardType)
    BattlePassGetTaskRewardCmd.create(rewardType,taskId,battlePassRewardType)
end

function BattlePassController:ackGetTaskReward(tbl)
    self.level = atoi(tbl.level)
    self.exp = atoi(tbl.exp)
    if CCCommonUtilsForLua:isFunOpenByKey("battlepass_one_click") then
        self:ackTaskData(tbl)
    else
        local taskId = tbl.infoDic.taskId
        for k,v in pairs(self.taskData) do
            for i=1,#v do
                if v[i].taskId == taskId then
                    v[i].isreward = true
                    break
                end
            end
        end
    end
    
    --更新等级奖励状态 
    for i,v in ipairs(self.levelData or {}) do
        if self.level >= v.level then
            if v.rewards[1].state == 0 then
                v.rewards[1].state = 1
            end
            if self.isVipUnlock and v.rewards[2].state == 0 then
                v.rewards[2].state = 1
            end
            if self.isSuperVipUnlock and v.rewards[3].state == 0 then
                v.rewards[3].state = 1
            end
        end    
        
        -- 任务奖励积分 等级超过 maxLevel  到 循环等级处理
        if v.isLoopLevel and self.level > self.maxLevel then
            v.level = self.level
            local hasGetReward = self.m_hasGetReward
            local _colectLevels = {}
            for k, levelList in pairs(hasGetReward) do
                table.sort(levelList,function(a, b) return atoi(a) < atoi(b) end)
                _colectLevels[k] = {};
                for l = self.level, self.maxLevel + 1, -1 do
                    if table.isNilOrEmpty(levelList) or l > atoi(levelList[#levelList]) then
                        table.insert(_colectLevels[k], l)           
                    else 
                        break
                    end
                end     
            end    
        
            if #_colectLevels[1] > 0 then
                v.rewards[1].state = 1
            end
            if self.isVipUnlock then
                if #_colectLevels[2] > 0 then
                    v.rewards[2].state = 1
                end
            end
            if self.isSuperVipUnlock then
                if #_colectLevels[3] > 0 then
                    v.rewards[3].state = 1
                end
            end
            v.colectLevels = _colectLevels;            
        end        
    end

    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh") 
    if tbl.infoDic.activityId == ACT_ID then
         --刷新icon小红点
        local count = self:getAllCanGetRewardCount()
        local dict1 = CCDictionary:create()
        dict1:setObject(CCString:create(count), "finishTaskNum")
        CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePassIconRedDot_refresh",dict1)
    end
end

-------------------
-- 请求领取宝箱奖励
function BattlePassController:reqGetBoxRewardData(num)
    if num == 1 then 
        BattlePassGetBoxRewardCmd.create(num,3) --rewardType：3 一个宝箱
    else
        BattlePassGetBoxRewardCmd.create(num,5) --rewardType：5 多个宝箱
    end
end

-------------------
function BattlePassController:reqUseVipItem(activityId,useNum)
     BattlePassUseVipItemCmd.create(activityId,useNum)
end

function BattlePassController:parseUseVipItemData(tbl)
    -- dump(tbl,"BattlePassController---parseUseVipItemData--")
    self.level = atoi(tbl.newLevel)

     --更新 等级奖励状态 
     for i=1,#self.levelData do
         if self.level >=  self.levelData[i].level then
            if  self.levelData[i].freeState == 0 then
                self.levelData[i].freeState =1
            end
            if self.isVipUnlock and  self.levelData[i].payState == 0 then
                self.levelData[i].payState = 1
            end
         end

     end
    CCSafeNotificationCenter:postNotification("FestivalActivitiesBattlePass_refresh",dict) 
end

function BattlePassController:getItemColor(itemId,type)
    local tinfo = nil
    local color = 0
    if type == 0 then
        tinfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
        color = atoi(tinfo:getProperty("color")) 
    elseif type == 1 then
        tinfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId)) 
        color =  atoi(tinfo:call("getColor")) 
    end
    return color
end

function BattlePassController:getBattlePassLevel()
    return self.level
end

--[[
    1	在30级的框架下新增1个等级，此等级不设上限
    2	此等级一直可见
    3	当玩家达到30级30000分时，继续获得积分可提升此等级
    4	玩家每获得1000积分，则可领取一次对应奖励
    5	奖励可持续累计，知道玩家点击领取
    6	每有一次可领取的奖励，在前方的等级展示出就增加一次，例如2次就是X2
    新增等级 配置在 item表中
--]]
function BattlePassController:setLoopLevelState(tbl, hasGetReward, isUnlock)

    -- 如果没有这个字段说明就没有循环等级
    if not tbl.loopLevel then
        return nil
    end
    local _loopLevelCfg = tbl.loopLevel

    -- body
    local _level = #self.levelData + 1;
    if self.level > #self.levelData then
        _level = self.level
    end
    
    local item = {}  
    item.isLoopLevel = true;
    item.point = atoi(_loopLevelCfg.points)
    item.level = _level
    item.rewards = {}
    item.curLevelPoint = self.levelData[#self.levelData].curLevelPoint + (item.point * ( _level - #self.levelData ))

    -- 免费奖励数据（可能没有）
    local _reward1 = self:setReward(_level .. "", _loopLevelCfg.freeReward, "1", hasGetReward[1], isUnlock[1])
    table.insert(item.rewards, _reward1)

    -- 付费奖励数据（可能没有）
    local _reward2 = self:setReward(_level .. "", _loopLevelCfg.payReward, "2", hasGetReward[2], isUnlock[2])
    table.insert(item.rewards, _reward2)

    -- 超级vip奖励数据（可能没有）
    local _reward3 = self:setReward(_level .. "", _loopLevelCfg.superPayReward, "3", hasGetReward[3], isUnlock[3])
    table.insert(item.rewards, _reward3)


    if self.level > self.maxLevel then
        local _colectLevels = {}
        for k, levelList in pairs(hasGetReward) do
            _colectLevels[k] = {};
            for l = self.level, self.maxLevel + 1, -1 do
                if table.isNilOrEmpty(levelList) or table.findVar(levelList, l .. "") == nil then                
                    table.insert(_colectLevels[k], l);          
                end
            end     
        end    
        item.colectLevels = _colectLevels;
    else
        -- body
        item.colectLevels = {{}, {}, {}} 
    end
    
    for k, reward in pairs(item.rewards) do
        if isUnlock[k] then            
            if #item.colectLevels[k]>0 then
                reward.state = 1
            end
        end        
    end

    table.insert(self.levelData, item)
end

-- 获取循环关卡，默认最后一个关卡是循环关卡。
function BattlePassController:getLoopLevel()
    if not table.isNilOrEmpty(self.levelData) then
        local level = self.levelData[#self.levelData]
        if level.isLoopLevel then
            return level
        end
        return nil;
    end    
    return nil;
end

function BattlePassController:dealReward(rewards, isRewardArrayArray)
    if table.isNilOrEmpty(rewards) then return end
    local list = {}
    local allRewards = {}
    local function mergeReward(temp)
		for i, v in ipairs(temp or {}) do
            -- allRewards[#allRewards + 1] = v
            local itemId = v.value.itemId
            if list[itemId] then
                local add = tonumber(list[itemId].value.rewardAdd) + tonumber(v.value.rewardAdd)
                list[itemId].value.rewardAdd = tostring(add)	
                list[itemId].value.count = v.value.count
            else
                list[itemId] = v
            end
        end
	end
    if isRewardArrayArray then
        for index, rewardArray in ipairs(rewards) do
            mergeReward(rewardArray)
        end
    else
        mergeReward(rewards)
    end
    
    for k,v in pairs(list) do
        table.insert(allRewards,v)
    end
    
    createTableFlyReward(allRewards)
end

return BattlePassController