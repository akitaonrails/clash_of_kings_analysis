-- 天空之境控制类，包括协议和数据处理
local TheHeavensController = class("TheHeavensController")
local _TheHeavensController_ = _TheHeavensController_ or nil

-----------------------1.页面信息-----------------------------
local TheHeavensInfoCommand = class("TheHeavensInfoCommand", LuaCommandBase)
function TheHeavensInfoCommand:create(params,callback)
    local ret = TheHeavensInfoCommand.new()
    local name = params.newHeaven and "newHeaven.info" or "heaven.info"
    ret:initWithName(name)
    ret.callback = callback
    return ret
end

function TheHeavensInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        TheHeavensController.isActOutTime = false
        return tbl
    end
    TheHeavensController:getInstance():lazyInitXmlData()
    TheHeavensController:getInstance():setInfo(tbl)
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensInfoCommand", params)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if self.callback ~= nil then
        self.callback(tbl, params)
    end
    require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():syncData(cmdname, tbl)
    return true
end
-----------------------------------------------------------------


-----------------------2.领取探索奖励-----------------------------
local TheHeavensGetExporeRewardCommand = class("TheHeavensGetExporeRewardCommand", LuaCommandBase)
function TheHeavensGetExporeRewardCommand:create(params)
    local ret = TheHeavensGetExporeRewardCommand.new()
    local name = params.newHeaven and "newHeaven.reward" or "heaven.get.explore.reward"
    ret:initWithName(name)
    return ret
end

function TheHeavensGetExporeRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    if TheHeavensController:getInstance():isUIV2NewOpen() then 
        -- 合并奖励
        local total = {}
        local function merge(rewardArray)
            if rewardArray then
                for _, rwd in ipairs(rewardArray) do
                    table.insert(total, rwd)
                end
            end
        end
        merge(tbl.fightReward)
        merge(tbl.exploreReward)
        merge(tbl.reward)
        if table.getn(total) > 0 then createTableFlyReward(total) end
    else
        createTableFlyReward(tbl.reward)
    end

    CCSafeNotificationCenter:postNotification("MsgTheHeavensGetExporeRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------3.开始探索-----------------------------
local TheHeavensStartExporeCommand = class("TheHeavensStartExporeCommand", LuaCommandBase)
function TheHeavensStartExporeCommand:create(params)
    local ret = TheHeavensStartExporeCommand.new()
    local name = params.newHeaven and "newHeaven.explore" or "heaven.explore" 
    ret:initWithName(name)
    if not params.newHeaven then
        ret:putParam("heroId", CCInteger:create(params.heroId))
        ret:putParam("dragonId", CCInteger:create(params.dragonId))
        ret:putParam("reward", luaToDict4Cmd(params.reward))
    else
        ret:putParam("num", CCInteger:create(params.num))--探索次数
    end
    return ret
end

function TheHeavensStartExporeCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensStartExporeCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------4.打开任务界面-----------------------------
local TheHeavensOpenTaskCommand = class("TheHeavensOpenTaskCommand", LuaCommandBase)
function TheHeavensOpenTaskCommand:create()
    local ret = TheHeavensOpenTaskCommand.new()
    ret:initWithName("heaven.task.info")
    return ret
end

function TheHeavensOpenTaskCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensOpenTaskCommand", params)
    require("game.TheHeavens.TheHeavensRedDotMgr").getInstance():syncData("heaven.task.info", tbl)
    return true
end
-----------------------------------------------------------------

-----------------------5.获取任务奖励-----------------------------
local TheHeavensGetTaskRewardCommand = class("TheHeavensGetTaskRewardCommand", LuaCommandBase)
function TheHeavensGetTaskRewardCommand:create(params)
    local ret = TheHeavensGetTaskRewardCommand.new()
    ret:initWithName("heaven.task.get.reward")
    ret:putParam("taskId", CCString:create(params.taskId))
    return ret
end

function TheHeavensGetTaskRewardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    createTableFlyReward(tbl.reward)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensGetTaskRewardCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------6.玩家升级-----------------------------
local TheHeavensLvUpgradeCommand = class("TheHeavensLvUpgradeCommand", LuaCommandBase)
function TheHeavensLvUpgradeCommand:create(params)
    local ret = TheHeavensLvUpgradeCommand.new()
    local name = params.newHeaven and "newHeaven.upgrade" or "heaven.upgrade" 
    ret:initWithName(name)
    return ret
end

function TheHeavensLvUpgradeCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    -- 同步玩家作用号
    DataController.LuaEffectController:pullEffectSystems()
    CCSafeNotificationCenter:postNotification("MsgTheHeavensLvUpgradeCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------7.战力详情-----------------------------
local TheHeavensPowerInfoCommand = class("TheHeavensPowerInfoCommand", LuaCommandBase)
function TheHeavensPowerInfoCommand:create()
    local ret = TheHeavensPowerInfoCommand.new()
    ret:initWithName("heaven.power.info")
    return ret
end

function TheHeavensPowerInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensPowerInfoCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------8.选择英雄-----------------------------
local TheHeavensChooseHeroCommand = class("TheHeavensChooseHeroCommand", LuaCommandBase)
function TheHeavensChooseHeroCommand:create(params)
    local ret = TheHeavensChooseHeroCommand.new()
    local name = params.newHeaven and "newHeaven.chooseGeneral" or "heaven.choose.hero" 
    ret:initWithName(name)
    if params.newHeaven then
        ret:putParam("heroInfo", CCString:create(params.selectedInfoStr))
    else
        ret:putParam("heroId", CCInteger:create(params.heroId))
    end
    return ret
end

function TheHeavensChooseHeroCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensChooseHeroCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------9.选择龙-----------------------------
local TheHeavensChooseDragonCommand = class("TheHeavensChooseDragonCommand", LuaCommandBase)
function TheHeavensChooseDragonCommand:create(params)
    local ret = TheHeavensChooseDragonCommand.new()
    local name = params.newHeaven and "newHeaven.chooseDragon" or "heaven.choose.dragon" 
    ret:initWithName(name)
    if params.newHeaven then
        ret:putParam("dragonInfo", CCString:create(params.selectedInfoStr))
    else
        ret:putParam("dragonId", CCInteger:create(params.dragonId))
    end
    return ret
end

function TheHeavensChooseDragonCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensChooseDragonCommand", params)
    return true
end
-----------------------------------------------------------------

-----------------------10.选择道具-----------------------------
local TheHeavensChooseItemCommand = class("TheHeavensChooseItemCommand", LuaCommandBase)
function TheHeavensChooseItemCommand:create(params)
    local ret = TheHeavensChooseItemCommand.new()
    local name = params.newHeaven and "newHeaven.chooseReward" or "heaven.choose.reward" 
    ret:initWithName(name)
    ret:putParam("reward", luaToArray(params.reward))  
    return ret
end

function TheHeavensChooseItemCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensChooseItemCommand", params)
    return true
end
-----------------------------------------------------------------

----------------------------- newHeaven -----------------------------
-- 选择岛屿
local TheHeavensChooseIslandCommand = class("TheHeavensChooseIslandCommand", LuaCommandBase)
function TheHeavensChooseIslandCommand:create(landId)
    local ret = TheHeavensChooseIslandCommand.new()
    ret:initWithName("newHeaven.chooseIsland")
    ret:putParam("landId", CCString:create(landId))
    return ret
end

function TheHeavensChooseIslandCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensChooseIslandCommand", params)
    return true
end

-- 刷新编队战力
local TheHeavensRefreshFormationCommand = class("TheHeavensRefreshFormationCommand", LuaCommandBase)
function TheHeavensRefreshFormationCommand:create()
    local ret = TheHeavensRefreshFormationCommand.new()
    ret:initWithName("newHeaven.refreshFormation")
    return ret
end

function TheHeavensRefreshFormationCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    TheHeavensController:getInstance():parseData(tbl)
    CCSafeNotificationCenter:postNotification("MsgTheHeavensRefreshFormationCommand", params)
    return true
end

-- 改造装置
local TheHeavensReformCommand = class("TheHeavensReformCommand", LuaCommandBase)
function TheHeavensReformCommand:create(deviceId)
    local ret = TheHeavensReformCommand.new()
    ret:initWithName("newHeaven.reform")
    ret:putParam("id", CCString:create(deviceId))
    return ret
end

function TheHeavensReformCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    local device = tbl.device
    if device then
        TheHeavensController:getInstance():updateDeviceData(device.id, atoi(device.level))
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensReformCommand", params)
    return true
end

-- 战斗日志
local TheHeavensFightLogCommand = class("TheHeavensFightLogCommand", LuaCommandBase)
function TheHeavensFightLogCommand:create()
    local ret = TheHeavensFightLogCommand.new()
    ret:initWithName("newHeaven.fightLog")
    return ret
end

function TheHeavensFightLogCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensFightLogCommand", params)
    return true
end
----------------------------- newHeaven -----------------------------

function TheHeavensController.getInstance()
    if not _TheHeavensController_ then
        _TheHeavensController_ = TheHeavensController.new()
    end
    return _TheHeavensController_
end

function TheHeavensController:ctor()
    self.dataInfo = {} -- 基础信息
    self.itemLvData = {} -- 等级奖励配置信息
    self.levelData = {} -- 等级配置信息
    self.positionUnlockLv = {} -- 奖励槽位解锁数据
    self.max_position_num = 0 -- 最大槽位数
    self.maxLevel = 100 -- 最大等级数
    self.skyUpData = {} -- 英雄和龙的buff信息
    self.chooseRw = {} -- 所选择的道具列表
    self.exploreStatus = -1 -- 当前探索状态
    self.addItemBuff = 1 -- 探索收益比
    self.selectIndex = -1 -- 选择龙的index
    self.luckyConfig = {} -- 幸运英雄和龙界面数据

    self.initXml = false
    self.m_skyIslandBase = {}
    self.m_skyMonsters = {}
    self.m_skyDeviceBase = {}
    self.m_skyDeviceUpCfg = {}
    self.deviceData = {} -- 改造装置
    self.deviceBuffData = {} -- 改造装置Buff
    self.staffData = {}
end

function TheHeavensController:purge()
    self.dataInfo = nil
    self.itemLvData = nil
    self.levelData = nil
    self.positionUnlockLv = nil
    self.max_positon_num = nil
    self.maxLevel = nil
    self.skyUpData = nil
    self.chooseRw = nil
    self.exploreStatus = nil
    self.addItemBuff = nil
    self.selectIndex = nil
    self.luckyConfig = nil
    self.m_V2OpenFlag = nil

    self.initXml = false
    self.m_skyIslandBase = nil
    self.m_skyMonsters = nil
    self.m_skyDeviceBase = nil
    self.m_skyDeviceUpCfg = nil
    self.deviceData = nil
    self.deviceBuffData = nil
    self.staffData = nil
end

function TheHeavensController:requestTheHeavensInfoData(callback)
    local params = {newHeaven = self:isUIV2NewOpen()}
    local reqCmd = TheHeavensInfoCommand:create(params,callback)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestGetExporeReward()
    local params = {newHeaven = self:isUIV2NewOpen()}
    local reqCmd = TheHeavensGetExporeRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestStartExpore(params)
    if not params then params = {} end
    params.newHeaven = self:isUIV2NewOpen()
    local reqCmd = TheHeavensStartExporeCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestOpenTask()
    local reqCmd = TheHeavensOpenTaskCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestGetTaskReward(params)
    local reqCmd = TheHeavensGetTaskRewardCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestLvUpgrade()
    local params = {newHeaven = self:isUIV2NewOpen()}
    local reqCmd = TheHeavensLvUpgradeCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestPowerInfo()
    local reqCmd = TheHeavensPowerInfoCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestChooseHero(params)
    params.newHeaven = self:isUIV2NewOpen()
    local reqCmd = TheHeavensChooseHeroCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestChooseDragon(params)
    params.newHeaven = self:isUIV2NewOpen()
    local reqCmd = TheHeavensChooseDragonCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestChooseItem(params)
    params.newHeaven = self:isUIV2NewOpen()
    local reqCmd = TheHeavensChooseItemCommand:create(params)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function TheHeavensController:requestChooseIsland(landId)
    local reqCmd = TheHeavensChooseIslandCommand:create(landId)
    reqCmd:send()
end

function TheHeavensController:requestRefreshFormation()
    local reqCmd = TheHeavensRefreshFormationCommand:create()
    reqCmd:send()
end

function TheHeavensController:requestReform(deviceId)
    local reqCmd = TheHeavensReformCommand:create(deviceId)
    reqCmd:send()
end

function TheHeavensController:requestTheHeavensFightLog()
    local reqCmd = TheHeavensFightLogCommand:create()
    reqCmd:send()
end

function TheHeavensController:setInfo(tbl)
    self.dataInfo = tbl
end

function TheHeavensController:getInfo()
    return self.dataInfo
end

function TheHeavensController:parseData(tbl)
    if tbl.exploreLv then 
	    self.curExploreLv = tonumber(tbl.exploreLv)
	end
    if self:isUIV2NewOpen() then
        if tbl.state then -- 当前探索状态 0空闲 1探索中 2完成未领奖
            self.exploreStatus = atoi(tbl.state)
        end
        if tbl.chooseRewards then -- 奖励
            self.chooseRw = tbl.chooseRewards or {}
        end
        if tbl.deviceInfo then -- 改造装置信息
            local tempBuffData = {}
            for _, value in pairs(tbl.deviceInfo) do
                self.deviceData[value.id] = atoi(value.level)

                local deviceCfg = self:getSkyDeviceUpData(value.id, atoi(value.level))
                if deviceCfg then
                    local paraNum = tempBuffData[deviceCfg.type] or 0
                    tempBuffData[deviceCfg.type] = paraNum + atoi(deviceCfg.para1)
                end
            end
            self.deviceBuffData = tempBuffData
        end
        if tbl.landId then
            self.dataInfo.landId = tbl.landId
        end
        if tbl.forceLandId then --领奖后强制修改岛屿 
            self.dataInfo.landId = tbl.forceLandId
        end
        if tbl.endTime then
            self.dataInfo.endTime = tbl.endTime
        end
        if tbl.powerRefreshCdTime then
            self.dataInfo.powerRefreshCdTime = tbl.powerRefreshCdTime
        end
        if tbl.fightPower then
            self.dataInfo.fightPower = tbl.fightPower
        end
        if tbl.armyType then
            self.dataInfo.armyType = tbl.armyType
        end
        if tbl.sky_city_guide then 
            self.dataInfo.sky_city_guide = tbl.sky_city_guide
        end
        if tbl.isLandConfig then 
            local tempIsLandData = {}
            for _, value in pairs(tbl.isLandConfig) do
                tempIsLandData[value.id] = value
            end
            self.dataInfo.isLandConfig = tempIsLandData
        end
        return
    end

    if tbl.exploreStatus then 
	    self.exploreStatus = atoi(tbl.exploreStatus)
	end
	if tbl.luckyConfig then --幸运英雄和龙
		self.luckyConfig = tbl.luckyConfig
	end
    if tbl.chooseItem then -- 奖励
	    self.chooseRw = tbl.chooseItem.chooseRewards or {}
    end
end

function TheHeavensController:getLevelConfig()
    self.levelData = {}
    self.positionUnlockLv = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sky_level")
    if xmlData then
        for k,v in pairs(xmlData) do
            local oneData = v
            oneData.consume = {
                itemid = string.split(oneData.item_consume, ";")[1],
                num = atoi(string.split(oneData.item_consume, ";")[2])
            }
           -- oneData.paramType = atoi(string.split(oneData.param, ";")[2])
            oneData.paramValue = tonumber(string.split(oneData.param, ";")[1])
            local effectId = oneData.effect ~= "" and string.split(oneData.effect,";")[1] or ""
            oneData.paramType = CCCommonUtilsForLua:call("getEffFormat", effectId)
            oneData.paramPlusMinus = CCCommonUtilsForLua:call("getEffPM", effectId)
            table.insert( self.levelData, #self.levelData + 1, oneData )
        end
    end
    table.sort( self.levelData, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
    self.maxLevel = #self.levelData
    local item_unlock = ""
    self.max_position_num = atoi(self.levelData[#self.levelData].position_num)
    -- 更新解锁等级
    for k=1, self.max_position_num do
        table.insert( self.positionUnlockLv, #self.positionUnlockLv+1, {lv=1})
    end
    local temp_position_num = 1
    for k, v in ipairs(self.levelData) do
        v.specialItem = ""
        if item_unlock ~= "" and v.item_unlock ~= "" then
            v.itemTotal = item_unlock .. ";" .. v.item_unlock
        else 
            v.itemTotal = item_unlock .. v.item_unlock
        end
        
        item_unlock = v.itemTotal
        if v.item_unlock ~= "" then
            v.specialItem = string.split(v.item_unlock, ";")[1]
        end
        if atoi(v.position_num) > temp_position_num then
            self.positionUnlockLv[atoi(v.position_num)].lv = k
            temp_position_num = atoi(v.position_num)
        end
    end
    -- 解析英雄龙信息
    self:getSkyUpData()
end

function TheHeavensController:getSkyUpData()
    self.skyUpData = CCCommonUtilsForLua:getGroupByKey("sky_up") or {}
end

function TheHeavensController:getPositionReward(chooseRewards, nowLv)
    for i=1, self.max_position_num do 
        self.positionUnlockLv[i].nowLv = nowLv
        self.positionUnlockLv[i].reward = {}
        if chooseRewards[i]then
            self.positionUnlockLv[i].reward = self:getCanChooseItem(chooseRewards[i], nowLv)
        end 
    end
    return self.positionUnlockLv
end

function TheHeavensController:getRewardPoolByLv(lv)
    local rewardPool = {}
    -- 可选奖励
    if atoi(lv) > 0 and atoi(lv) <= #self.levelData then
        local lvData = self.levelData[atoi(lv)]
        local itemArr = string.split(lvData.itemTotal, ";")
        for k, v in ipairs(itemArr) do
            local data = {
                config = v,
                reward = {},
                isChoose = 0,
                canChoose = true
            }
            data.reward = self:getCanChooseItem(v, lv)
            
            table.insert( rewardPool, #rewardPool+1, data )
        end
    end
    -- 更新选中状态
    rewardPool = self:updateRewardPoolStatus(rewardPool)

    -- 不可选奖励
    if atoi(lv) + 1 <= #self.levelData then
        for k= atoi(lv) + 1, #self.levelData do
            local v = self.levelData[k]
            if v.specialItem ~= "" then
                local data = {
                    config = v.specialItem,
                    reward = {},
                    isChoose = 0,
                    canChoose = false,
                    level = k,
                }
                data.reward = self:getCanChooseItem(v.specialItem, k)

                table.insert( rewardPool, #rewardPool+1, data )
            end
        end
    end
    
    return rewardPool
end

function TheHeavensController:updateRewardPoolStatus(rewardPool)
    for k, v in ipairs(self.chooseRw or {}) do
        for k1, v1 in ipairs(rewardPool) do
            if atoi(v) == atoi(v1.config) then
                v1.isChoose = 1
            end
        end
    end
    return rewardPool
end

function TheHeavensController:getTaskData(data)
    local taskData = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("sky_task")
    if xmlData and not table.isNilOrEmpty(data) then
        for _, v in ipairs(data) do
            if xmlData[v.taskId] then
                local config = xmlData[v.taskId]
                v.task_type =  config.task_type
                v.task_reward =  config.task_reward
                v.task_title =  config.task_title
                v.task_go_type =  config.task_go_type
                v.task_go =  config.task_go
                v.lvLimit =  config.lvLimit
            end
            table.insert( taskData, #taskData + 1, v )
        end
    end
    table.sort( taskData, function(a, b) return atoi(a.taskId) < atoi(b.taskId) end )
    return taskData
end

-- 检查任务红点
function TheHeavensController:checkTaskRed(tbl)
    if tbl and tbl.tasks then
        local taskList = self:getTaskData(tbl.tasks)
        for k, v in ipairs(taskList) do
            local curNum = v.value or v.cur
            local targetNum = v.config or v.target
            local isGet = v.isGet
            local reachLimitLv = atoi(self.curExploreLv) >= atoi(v.lvLimit)
            if v.rewards then
                isGet = string.isNilOrEmpty(v.rewards) and "0" or "1"
            end
            if isGet == "0" and tonumber(curNum) >= tonumber(targetNum) and reachLimitLv then
                return 1
            end
        end
    end
    return 0
end

function TheHeavensController:getCanChooseItem(id, lv)
    local chooseItem = {}
    if table.isNilOrEmpty(self.itemLvData) then
        self:getItemLvConfig()
    end
    if not table.isNilOrEmpty(self.itemLvData) then
        chooseItem.itemid = self.itemLvData[id].itemid
        chooseItem.num = self.itemLvData[id].lvData[atoi(lv)].num
        chooseItem.numMin = self.itemLvData[id].lvData[atoi(lv)].numMin
    end
    
    return chooseItem
end

function TheHeavensController:getItemLvConfig()
    self.itemLvData = CCCommonUtilsForLua:getGroupByKey("sky_item")
    if not table.isNilOrEmpty(self.itemLvData) then
        for k,v in pairs(self.itemLvData) do
            local itemLvArr = string.split(v.level_value, "|")
            local itemLvArrMin = string.split(v.level_value_min, "|")
            v.lvData = {}
            for k, v1 in ipairs(itemLvArr) do
                local lvArr = string.split(v1, ";")
                local lvArrMin = string.split(itemLvArrMin[k], ";")
                local per = {lv=lvArr[1], num=lvArr[2] or "0", numMin=lvArrMin[2] or "0"}
                table.insert( v.lvData, #v.lvData + 1, per )
            end
        end
    end
end

function TheHeavensController:getLevelAddBuffData(curLv)
    self.addBuffData = {}
    local tempData = {}
    if not table.isNilOrEmpty(self.levelData) then
        local firstData = {type = 1}
        if curLv >= self.maxLevel then
            firstData.isMax = true
        else
            local nextData = self.levelData[curLv+1]
            firstData.isMax = false
            firstData.name = nextData.description
            
           
            if nextData.paramType == "%" then
                firstData.value = tostring(nextData.paramValue * 100) .. "%"
            else
                firstData.value = nextData.paramValue
            end
            firstData.value = table.concat({nextData.paramPlusMinus,firstData.value})
        end

        if not firstData.isMax then 
            if self:isUIV2NewOpen() then
                local titleData = {type=0,titleIdx=1,dialog_lbl1="9200277"}
                table.insert( self.addBuffData, #self.addBuffData+1,  titleData)
            end
            table.insert( self.addBuffData, #self.addBuffData+1,  firstData)
        end 
        
        for k, v in ipairs(self.levelData) do
            if atoi(v.level) <= curLv then
                if tempData[v.description] then
                    tempData[v.description].paramValue = tempData[v.description].paramValue + v.paramValue
                else
                    tempData[v.description] = {}
                    tempData[v.description].name = v.description
                    tempData[v.description].paramValue = v.paramValue
                    tempData[v.description].id = v.id 
                    tempData[v.description].paramType = v.paramType 
                    tempData[v.description].paramPlusMinus = v.paramPlusMinus 
                end
            end
        end

        for k, v in pairs(tempData) do 
            
            if v.paramType == "%" then
                v.value = tostring(v.paramValue * 100) .. "%"
            else
                v.value = v.paramValue
            end
           
            v.value = table.concat({v.paramPlusMinus,v.value})
            table.insert( self.addBuffData, #self.addBuffData+1,  v)
        end
        table.sort( self.addBuffData, function (a, b)
            return atoi(a.id) < atoi(b.id)
        end )

        for  index = 1,#self.addBuffData do  --找到第一个不是下一档的数据
            if self.addBuffData[index].type ~= 0 and self.addBuffData[index].type ~= 1 then
                self.addBuffData[index].isViewTittle = true 
                if self:isUIV2NewOpen() then
                    local titleData = {type=0,titleIdx=2,dialog_lbl1="9200294"}
                    table.insert( self.addBuffData, index,  titleData)
                end 
                break;
            end 
        end 
    end
    return self.addBuffData
end

function TheHeavensController:getExploreLvAndValue(headId, lv, isObtain)
    local value = 0
    local level = 0
    for k, v in pairs(self.skyUpData) do
        if atoi(v.value) == atoi(headId) then
            local strBuffArr = string.split(v.section_value, ";")
            local strSectionArr = string.split(v.section, ";")
            for k1, v1 in ipairs(strSectionArr) do
                local lvArr = string.split(v1, "-")
                if isObtain then
                    if atoi(lvArr[1]) <= lv then
                        level = lv
                        value = tonumber(strBuffArr[k1])
                    end
                else
                    level = atoi(lvArr[1])
                    value = tonumber(strBuffArr[k1])
                end
            end
        end
    end
    return level, value
end

function TheHeavensController:getLuckyConfigDict()
    local luckyConfigDict = CCDictionary:create()
    local herosArr = CCArray:create()
    local dragonDict = CCDictionary:create()
    
    if not table.isNilOrEmpty(self.luckyConfig) then
        for k, v in ipairs(self.luckyConfig.luckyHeros or {}) do
            local heroInfo = HeroManager.getHeroInfoById(v)
            if heroInfo and heroInfo.obtain == true then
                local heroDict = CCDictionary:create()
                local level,value = heroInfo.level, 0
                level,value = self:getExploreLvAndValue(v, level, true)
                heroDict:setObject(CCString:create(v),"headId")
                heroDict:setObject(CCString:create(tostring(value)),"value")
                herosArr:addObject(heroDict)
            end
        end
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", self.luckyConfig.luckyDragon)
        if dragonInfo and dragonInfo:call("getObtain") and dragonInfo:call("getState") == 3 then
            local level = dragonInfo:call("getLevel")
            local value = 0
            level,value = self:getExploreLvAndValue(self.luckyConfig.luckyDragon, level, true)
            dragonDict:setObject(CCString:create(self.luckyConfig.luckyDragon),"headId")
            dragonDict:setObject(CCString:create(tostring(value)),"value")
        end
    end
    luckyConfigDict:setObject(herosArr, "heros")
    luckyConfigDict:setObject(dragonDict, "dragon")
    luckyConfigDict:setObject(CCInteger:create(1), "isHeaven")
    return luckyConfigDict
end

function TheHeavensController:getWeekCardLeftDay()
    local leftDay = 0
    local statusId = "22605998" -- 作用号 5970 和 5971 对应的  22605998
    local statusMap = GlobalData:call("shared"):getProperty("statusMap")
    local statusEndTime = atoi(statusMap[atoi(statusId)])
    local nowTime = GlobalData:call("getWorldTime")
    if statusEndTime > nowTime then
        leftDay = math.ceil((statusEndTime - nowTime) / 86400)
    end
    return leftDay
end
--判断是否获得某龙
function TheHeavensController:isHaveDragon(id)
    local dragons = DragonController:call("getDragonVector")
   
    for index, value in ipairs(dragons) do
        
        if (value:call("getBaseId") == id and value:call("getObtain") and value:call("getState") == DragonState.Normal) then
           return true
        end
    end
    return false
end
--判断是否获得某英雄
function TheHeavensController:isHaveHero(id)
    local hasHeros = self:isUIV2Open() and self.dataInfo and self.dataInfo.luckyConfig and self.dataInfo.luckyConfig.hasHeros
    if not table.isNilOrEmpty(hasHeros) then
        local id_new = type(id) == "string" and id or tostring(id)
        return table.contains(hasHeros, id_new)
    end

    local heroTable = HeroManager.getHeroInfo()
    if heroTable[id] then
        return  heroTable[id].obtain 
    end
    return false
end
--请求刷新幸运英雄龙
function TheHeavensController:reqRefresh()
    utils.requestServer( 'heaven.refresh', 
    {}, nil, function ( tbl )
       self:requestTheHeavensInfoData()
      
    end )
end

function TheHeavensController:isUIV2Open()
    if self.m_V2OpenFlag then
        return self.m_V2OpenFlag
    end

    self.m_V2OpenFlag = CCCommonUtilsForLua:isFunOpenByKey("skyLand_opti1")
    return self.m_V2OpenFlag
end

function TheHeavensController:isUIV2NewOpen()
    if self.m_V2NewOpenFlag then
        return self.m_V2NewOpenFlag
    end
    self.m_V2NewOpenFlag = CCCommonUtilsForLua:isFunOpenByKey("skyLand_opti2")
    return self.m_V2NewOpenFlag
end

function TheHeavensController:getBuildBtnFrame()
    if self:isUIV2Open() or self:isUIV2NewOpen() then
        return "tiankongzhijing_rukou.png"
    end
    return "TH_entrance_icon.png"
end

function TheHeavensController:tryListenReddotEvent()
    if self:isUIV2Open() then

    end
end

function TheHeavensController:getTaskListenTable()

end

function TheHeavensController:lazyInitXmlData()
    if self.initXml == false then
		self:initXmlData()
		self.initXml = true
	end
end

function TheHeavensController:initXmlData()
    self:getSkyIslandBase()
    self:getSkyDeviceBase()
end

-- 岛屿表
function TheHeavensController:getSkyIslandBase()
    if table.isNilOrEmpty(self.m_skyIslandBase) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_island')
        for _,v in pairs(xmlData) do
            local exploreMaxCount = 0
            local exploreTimeTbl = {}
            if v and v.explore_time then
                local timesArr = string.split(v.explore_time, "|")
                for key, value in pairs(timesArr or {}) do
                    local tempTbl = string.split(value, ";")
                    if not table.isNilOrEmpty(tempTbl) then 
                        exploreTimeTbl[atoi(tempTbl[1])] = tempTbl[2]
                        exploreMaxCount = exploreMaxCount + 1
                    end
                end
            end
            v.exploreTimeTbl = exploreTimeTbl
            v.exploreMaxCount = exploreMaxCount
            v.exploreLowerLimitLv = self:getLandLowerLimitLv(v.id)
            self.m_skyIslandBase[v.id] = v
        end
    end
    return self.m_skyIslandBase
end

-- 获取岛屿数据
function TheHeavensController:getLandCfgById(landId)
    self:getSkyIslandBase()
    return self.m_skyIslandBase[landId]
end

--  获取岛屿选择页数据
function TheHeavensController:getSkyIslandChoose()
    local isLandConfig = self.dataInfo and self.dataInfo.isLandConfig or nil
    
    local function checkIslandShow(id, timeCfg)
        local showState = false
        local state,time = self:getConfigState(timeCfg)
        if timeCfg.isShow == "1" and state ~= 2 then
            showState =  true
        end
        return showState
    end

    local chooseArr = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_island_order')
    for _,v in pairs(xmlData) do
        local islandTbl = {}
        if v.island_id then
            local tempTbl = string.split(v.island_id, ";")
            local nodePosArr = {}
            local posStr = v.island_location
            if not string.isNilOrEmpty(posStr) then
                nodePosArr = string.split(posStr,"|")
            end
            for index, value in ipairs(tempTbl or {}) do
                local timeCfg = isLandConfig and isLandConfig[value] or {}
                if checkIslandShow(value,timeCfg) then
                    table.insert(islandTbl, {island_id=value, timeCfg=timeCfg, posPara=nodePosArr[index]})
                end
            end
        end
        v.islandTbl = islandTbl
        if #v.islandTbl > 0 then
            table.insert(chooseArr, v)
        end
    end
    table.sort(chooseArr, function ( a, b )
        return tonumber(a.order) < tonumber(b.order)
    end)
    self.m_skyIslandChoose = chooseArr
    return self.m_skyIslandChoose
end

-- 获取岛屿探索时间
function TheHeavensController:getLandCfgExploreTime(landId,exploreNum)
    local exploreTime = 0
    local landCfg = self:getLandCfgById(landId)
	if not landCfg then 
        Dprint("config error..LandCfg")
        return exploreTime	
	end
    exploreTime = atoi(landCfg.exploreTimeTbl[exploreNum])
    return exploreTime
end

-- 获取岛屿等级限制
function TheHeavensController:getLandLowerLimitLv(landId)
    local skyIslandRefreshCfg = CCCommonUtilsForLua:getGroupByKey("sky_island_refresh") or {}
    local tempTbl = {}
    for key, v in pairs(skyIslandRefreshCfg) do
		table.insert(tempTbl, v)
	end
    table.sort(tempTbl, function(a, b) return tonumber(a.id) < tonumber(b.id) end )
    local exploreLowerLimitLv = 0
	for key, v in pairs(tempTbl) do
		if v.sky_level and v.island_id then 
			local levelArr = string.split(v.sky_level, "-")
			if string.find(v.island_id, landId) ~= nil and levelArr and #levelArr>1 then
				exploreLowerLimitLv = tonumber(levelArr[1])
                break
			end
		end
	end
    return exploreLowerLimitLv
end

-- 岛屿怪表
function TheHeavensController:getSkyMonsters()
    if table.isNilOrEmpty(self.m_skyMonsters) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_monster')
        for key, monsterCfg in pairs(xmlData or {}) do
            local mData = {}
            mData.cfg = monsterCfg
            if monsterCfg.item and monsterCfg.num then 
                local tempItemTbl = string.split(monsterCfg.item, ";")
                local tempNumTbl = string.split(monsterCfg.num, ";")
                if #tempItemTbl ~= #tempNumTbl then 
                    Dprint("config error..")
                    return {}
                end
                local rewardTemp = {}
                for index, _itemid in ipairs(tempItemTbl) do
                    table.insert(rewardTemp, {itemId=_itemid,num=atoi(tempNumTbl[index])})
                end
                -- dump(rewardTbl, "rewardTbl")
                mData.rewardTbl = self:getMonsterRewards(rewardTemp)
            end
            self.m_skyMonsters[monsterCfg.id] = mData
        end
    end
    return self.m_skyMonsters
end

-- 获取怪奖励
function TheHeavensController:getMonsterRewards(rewardArr)
    local rewardTbl = {}
    for _, _value in pairs(rewardArr) do
        local isItemBling = self:isBlingItem(_value.itemId)
        local rData = {type=getRewardType(_value.itemId), value=_value, isBling=isItemBling}
        table.insert(rewardTbl, rData)
    end
    return rewardTbl
end

function TheHeavensController:isBlingItem(itemId)
	local blingStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_land", "k3")
	if not string.isNilOrEmpty(blingStr) and itemId then 
        local itemArr = string.split(blingStr,";")
        local one = table.find(itemArr, function(cur)
            return cur == itemId
        end)
		if one ~= nil then
    		return true
    	end
	end
	return false
end

-- 获取怪数据通过怪id
function TheHeavensController:getMonsterById(monsterId)
    self:getSkyMonsters()
    return self.m_skyMonsters[monsterId]
end

-- 获取怪类型名
function TheHeavensController:getMonsterTypeName(monsterType)
    if string.isNilOrEmpty(monsterType) then
        return ""
    end
    if not self.monsterTypeNameTbl then
        local typeNameStr = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_land", "monser_tname")
        if string.isNilOrEmpty(typeNameStr) then 
            self.monsterTypeNameTbl = string.split(typeNameStr, ";") or {}
        end
    end
    local nameid = self.monsterTypeNameTbl[tonumber(monsterType)]
    local tname = nameid and getLang(nameid) or ""
    return tname
end

-- 获取怪类型icon
function TheHeavensController:getMonsterTypePic(monsterType)
    if string.isNilOrEmpty(monsterType) then
        return ""
    end
    local arr = {'purongguai','jingyingguai','BOSS','baoxiang'}
    local pic = arr[tonumber(monsterType)] or ""
    pic = "tiankongzhijing_biaoqian_"..pic
    return pic
end

-- 获取难度1=岛屿;2=怪
function TheHeavensController:getHardLevelByPower(power,mType,id)
    if not power then return nil end
    local cfg = nil
    if mType == 1 then
        cfg = self:getLandCfgById(id)
    else
        cfg = self:getMonsterById(id)
        cfg = cfg.cfg
    end
    if not cfg then return nil end
    local recommendPower = atoi(cfg.recommend_power)
    local key = mType == 1 and "k1" or "k2"
    local hardRate = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_land", key)
    local hardLevelName = ""
    if hardRate and hardRate ~= "" then 
        local hardRateArr = string.split(hardRate, ";")
        local hardLevelNameArr = {"52645388","52645389","52645390","52645391","52645392","52645393","52645394"}
        for index, value in ipairs(hardRateArr or {}) do
            local hardPower = power * atoi(value)
            if recommendPower < hardPower then
                hardLevelName = hardLevelNameArr[index] and getLang(hardLevelNameArr[index]) or ""
                return index,hardLevelName
            end
			if recommendPower >= hardPower and #hardRateArr == index then
                hardLevelName = getLang(hardLevelNameArr[#hardLevelNameArr])
				return #hardLevelNameArr,hardLevelName
			end
        end
	end
    return nil,hardLevelName
end

function TheHeavensController:getFightTotalPower()
    local cardAddBuff = CCCommonUtilsForLua:call("getStateEffectValueByNum", 5971)
	local buffData = self:getDeviceBuffData()
	local devicePowerNum = atoi(buffData["6"])
	local zlxzPer = atoi(buffData["5"])
    local fightPower = (self.dataInfo and self.dataInfo.fightPower) or 0
	local fightTotalPower = (fightPower+devicePowerNum)*(100+zlxzPer)*0.01
    return fightTotalPower
end

-- 获取难度图
function TheHeavensController:getHardLevelPic(hardLevel)
    local pic = ""
    if hardLevel<7 then
        pic = string.format("tiankongzhijing_hard_%d.png", hardLevel)
    else
        pic = "tiankongzhijing_hard_6.png"
    end
    return pic
end

-- 探索所需和是否满足
function TheHeavensController:getExploreRewards(landId)
	local landData = self:getLandCfgById(landId)
    local canExplore = true
	local rewardTbl = {}
	if landData and not string.isNilOrEmpty(landData.cost_item) then
		local costArr = string.split(landData.cost_item, "|")
		for key, value in pairs(costArr or {}) do
			local tempTbl = string.split(value, ";")
			if not table.isNilOrEmpty(tempTbl) then 
                local itemId = tempTbl[1]
				local num = tonumber(tempTbl[2])
				local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
				local count = toolInfo and toolInfo:call("getCNT") or 0
                if count < num then
					canExplore = false
				end
				local rData = {type=getRewardType(itemId), value={itemId=itemId,num=num}, showNumType=1}
				table.insert(rewardTbl, rData)
			end
		end
	end
	return rewardTbl,canExplore
end

--type:装置作用 0开龙槽，1开英雄槽，2探索奖励增加，3打怪奖励，4岛屿解锁，5战力修正，6探索值增加，7减少探索时间
-- 改造装置表
function TheHeavensController:getSkyDeviceBase()
    if table.isNilOrEmpty(self.m_skyDeviceBase) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_device_base')
        for _,v in pairs(xmlData) do
            self.m_skyDeviceBase[v.id] = v
        end
    end
    return self.m_skyDeviceBase
end

-- 获取改造装置one
function TheHeavensController:getSkyDeviceCfgById(deviceId)
    return self.m_skyDeviceBase[deviceId]
end

-- 改造装置升级表
function TheHeavensController:getSkyDeviceUpCfg()
    if table.isNilOrEmpty(self.m_skyDeviceUpCfg) then
        local xmlData = CCCommonUtilsForLua:getGroupByKey('sky_device_up')
        for _,v in pairs(xmlData) do
            if not self.m_skyDeviceUpCfg[v.deviceId] then 
                self.m_skyDeviceUpCfg[v.deviceId] = {}
            end
            self.m_skyDeviceUpCfg[v.deviceId][tonumber(v.level)] = v
        end
    end
    return self.m_skyDeviceUpCfg
end

-- 获取改造装置one
function TheHeavensController:getSkyDeviceUpData(deviceId, level)
    self:getSkyDeviceUpCfg()
    local devices = self.m_skyDeviceUpCfg[deviceId]
    return devices and devices[level]
end

-- 获取改造装置最大等级
function TheHeavensController:getSkyDeviceMaxLevelById(deviceId)
    local devices = self.m_skyDeviceUpCfg[deviceId] or {}
    local maxLevel = #devices or 100
    return maxLevel
end

-- 获取所有改造装置信息
function TheHeavensController:getDeviceData()
    return self.deviceData
end

function TheHeavensController:getDeviceBuffData()
    return self.deviceBuffData
end

function TheHeavensController:updateDeviceData(deviceId, level)
    self.deviceData[deviceId] = level
    
    local deviceCfg = self:getSkyDeviceUpData(deviceId, level)
    if deviceCfg then
        self.deviceBuffData[deviceCfg.type] = atoi(deviceCfg.para1)
    end
end

-- 获取改造装置等级
function TheHeavensController:getDeviceLevelById(deviceId)
    return self.deviceData[deviceId] or 0
end

-- 是否可解锁升级
function TheHeavensController:checkUpCondition(deviceId, deviceLv) 
	local cfg = self:getSkyDeviceUpData(deviceId, deviceLv)
    if not cfg then return end
    local upCondition = cfg.up_condition
    if not upCondition then return true end

    local tempTbl = string.split(upCondition, "|")
    for key,v in pairs(tempTbl) do
        local vTbl = string.split(v, ";")
        local level = self:getDeviceLevelById(vTbl[1])
        if level < atoi(vTbl[2]) then 
            return false 
        end
    end
    return true
end

-- 获取探索的兵种克制
function TheHeavensController:getSkyArmyRestraint(armyType)
    if string.isNilOrEmpty(armyType) then return end
    local num = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_army_restraint", string.format("k%s",armyType))
    return atoi(num)
end

-- 判定一个itemId是否可以通过礼包箱子购买 
function TheHeavensController:checkItemIsJump(itemId)
    if self.staffData == nil then 
        self.staffData = CCCommonUtilsForLua:getGroupByKey("staff_get")
    end

    for k,v in pairs(self.staffData) do
        if v.item_id == nil then 
            dump(v,"nil id tempData")
        end
        if v.item_id ~= nil and string.find(v.item_id, itemId) ~= nil then
    		return true
    	end
  	end

	return false 
end

--获得数据状态
function TheHeavensController:getConfigState(config)
    if table.isNilOrEmpty(config) then return 2 end 
    --0 未开始 1 进行中 2 已结束 --3 进行中常开
	local now = getTimeStamp()
	local startTime = tonumber(config.openTime)/1000
	local endTime = tonumber(config.endTime)/1000
    if endTime == 0 then
        return 3,endTime  
    end

	if now < startTime then
        return 0,startTime
    elseif now < endTime then
        return 1,endTime
    else
        return 2 
    end
end

-- 获取家园限制开启的天空等级
function TheHeavensController:getSkyCityLimitExploreLv()
    local level = CCCommonUtilsForLua:getPropByIdGroup("data_config","sky_land", "skycity_limitElv")
	if not string.isNilOrEmpty(level) then 
        return atoi(level)
	end
	return -1
end

-- 检查家园入口是否开放
function TheHeavensController:checkSkyCityOpen(skyCityGuide)
    if not CCCommonUtilsForLua:isFunOpenByKey("sky_city_v2") then return false end
    if string.isNilOrEmpty(skyCityGuide) then return false end
	if skyCityGuide == "1" and atoi(self.curExploreLv)>=self:getSkyCityLimitExploreLv() then 
        return true
	end
	return false
end

function TheHeavensController:changeTabByIndex(curPageIdx, index, m_lastInfoData, parentView)
	if curPageIdx == index then return end
    if index == 1 then
        PopupViewController:call("removePopupView", parentView)
		local view = Drequire("game.TheHeavens.TheHeavensLevelUpView"):create("levelup", m_lastInfoData)
    	PopupViewController:addPopupInView(view)
	elseif index == 2 then
        PopupViewController:call("removePopupView", parentView)
        if self:isUIV2NewOpen() then
            local view = Drequire("game.TheHeavens.TheHeavensDiscoveryViewV2"):create("discovery", m_lastInfoData)
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.TheHeavens.TheHeavensDiscoveryView"):create("discovery", m_lastInfoData)
            PopupViewController:addPopupInView(view)
        end
	elseif index == 3 then -- 家园
        local skyCityGuide = m_lastInfoData.sky_city_guide
        if not self:checkSkyCityOpen(skyCityGuide) then
            local limitLv = self:getSkyCityLimitExploreLv()
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52679948",limitLv), 3, 0, true)
            return
        end
        PopupViewController:call("removeAllPopupView")
		local view = Drequire("game.SkyCity.InnerCity.SkyInnerCityView"):create(0)
        PopupViewController:addPopupInView(view)
	end
end

function TheHeavensController:getExploreSomeData()
    local t = {}
    if self.dataInfo then
        t.state = self.exploreStatus --当前探索状态 0空闲 1探索中 2完成未领奖
        if self.dataInfo.endTime then
            t.endTime = tonumber(self.dataInfo.endTime)
        end
        t.totalTime = self:getLandCfgExploreTime(self.dataInfo.landId, tonumber(self.dataInfo.exploreNum))
    end
    return t
end

function TheHeavensController:getExploreLandName()
    if self.dataInfo then
        local landId = self.dataInfo.landId
        local config = self:getLandCfgById(landId)
        return getLang(config.name)
    end
    return ""
end

return TheHeavensController
