--[[ 
    领地辅助控制类
    2019.9.19   Awen
 ]]

local CityAssistController = class("CityAssistController")
local instance = instance or nil
local taskHandle = {}
local PreviewController = require("game.CommonPopup.OverView.PreviewController").getInstance()
local MagicManager = require("game.magic.MagicManager")

local FormationActivityId
local FormationDrawId
------------------------------------------------- 
-- 精铁转盘 & 水晶转盘
local IRON_WHEEL_ID = "89699"
local IRON_WHEEL_TYPE = "hero_type"
local CRYSTAL_WHEEL_ID = "89698"
local CRYSTAL_WHEEL_TYPE = "crystal_type"

local OpenWheelCmd = class("OpenWheelCmd", LuaCommandBase)
function OpenWheelCmd.req(wheelId,wheelNum,turnType)
	local ret = OpenWheelCmd.new()
	ret:initWithName("generaltrun.openwheel")
	ret:putParam("num", CCInteger:create(wheelNum))
	ret:putParam("id", CCString:create(wheelId))
    ret:putParam("turnType", CCString:create(turnType))
    ret:putParam("wheelObject", CCString:create("auto"))
    ret:send()
end

function OpenWheelCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag, 'OpenWheelCmd:handleReceive')
    if flag.list then		
		local allRewards = {}
        for _, v in pairs(flag.list) do
            local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(v.item))
            local _count = 0
            local _uuid = ""
            if tinfo then
                _count = tinfo:call("getCNT") + (tonumber(v.num) or 0)
                _uuid = tinfo:getProperty("uuid")
            end
            allRewards[#allRewards + 1] = {type="7", value={
                count = tostring(_count),
                itemId = v.item, 
                rewardAdd = v.num,
                uuid = _uuid
            }}
        end

		createTableFlyReward(allRewards)  
	end

    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
	return true
end

-- 批量收集科研石
local BatchCollectScienceStoneCmd = class("BatchCollectScienceStoneCmd", LuaCommandBase)
function BatchCollectScienceStoneCmd.req(uuids)
    Dprint('CityAssistController-BatchCollectScienceStoneCmd.req', uuids)
	local ret = BatchCollectScienceStoneCmd.new()
	ret:initWithName("sagatower.collect")
    ret:putParam("uuid", CCString:create(uuids))
    ret.uuids = uuids
    ret:send()
end

function BatchCollectScienceStoneCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    -- dump(data, 'CityAssistController-BatchCollectScienceStoneCmd:handleReceive')
    local _addCount = atoi(data.num)
    if _addCount then		
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(data.itemid))
        if tinfo then
            createTableFlyReward({{type="7", value={
                count = tostring(tinfo:call("getCNT") + _addCount),
                itemId = data.itemid, 
                rewardAdd = data.num,
            }}})
        end
    end
    
    if data.refreshTime then
        local _refreshTime = GlobalData:call("changeTime", tonumber(data.refreshTime) / 1000)
        for i,v in ipairs(string.split(self.uuids, ";") or {}) do
            local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", v)
            if buildInfo then
                buildInfo:setProperty("refreshTime", _refreshTime)
            end
        end
    end

    CCSafeNotificationCenter:postNotification("postRemoveGetParNode", CCString:create(tostring(FUN_BUILD_SCIENCESTONE)))
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
	return true
end

-- 批量收集粮木铁银
local BatchCollectResCmd = class("BatchCollectResCmd", LuaCommandBase)
function BatchCollectResCmd.req(uuids)
    Dprint('CityAssistController-BatchCollectResCmd.req', uuids)
	local ret = BatchCollectResCmd.new()
	ret:initWithName("build.collect")
    ret:putParam("uuid", CCString:create(uuids))
    ret.uuids = uuids
    ret:send()
end

function BatchCollectResCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    -- dump(data, 'CityAssistController-BatchCollectResCmd:handleReceive')
    local _resInfo = GlobalData:call("shared"):getProperty("resourceInfo")
    if _resInfo then
        local allRewards = {}
        local _addFood = (tonumber(data.food) or 0) + (tonumber(data.food_bind) or 0) - _resInfo:call("totalFood")
        if _addFood > 0 then
            table.insert(allRewards, {type = tostring(RewardTypeConfig.R_FOOD), value = tostring(_addFood)})
        end

        local _addWood = (tonumber(data.wood) or 0) + (tonumber(data.wood_bind) or 0) - _resInfo:call("totalWood")
        if _addWood > 0 then
            table.insert(allRewards, {type = tostring(RewardTypeConfig.R_WOOD), value = tostring(_addWood)})
        end

        local _addIron = (tonumber(data.iron) or 0) + (tonumber(data.iron_bind) or 0) - _resInfo:call("totalIron")
        if _addIron > 0 then
            table.insert(allRewards, {type = tostring(RewardTypeConfig.R_IRON), value = tostring(_addIron)})
        end
        
        local _addStone = (tonumber(data.stone) or 0) + (tonumber(data.stone_bind) or 0) - _resInfo:call("totalStone")
        if _addStone > 0 then
            table.insert(allRewards, {type = tostring(RewardTypeConfig.R_STONE), value = tostring(_addStone)})
        end

        if #allRewards > 0 then
            GCMRewardController:call("getInstance"):call("retReward2", luaToArray(allRewards), true)
            _resInfo:call("setResourceData", params)
        end
    end

    if data.reward then
        createTableFlyReward(data.reward)
    end

    local _refreshTime = getWorldTime()
    for i,v in ipairs(string.split(self.uuids, ";") or {}) do
        local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", v)
        if buildInfo then
            buildInfo:setProperty("refreshTime", _refreshTime)
            FunBuildController:call("updateHavestPush", buildInfo:getProperty("itemId"))
        end
    end

    local _types = tostring(FUN_BUILD_FOOD)..";"..tostring(FUN_BUILD_WOOD)..";"..tostring(FUN_BUILD_IRON)..";"..tostring(FUN_BUILD_STONE)
    CCSafeNotificationCenter:postNotification("postRemoveGetParNode", CCString:create(_types))
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
	return true
end

-- 龙塔扫荡
local DragonTowerSweepCmd = class("DragonTowerSweepCmd", LuaCommandBase)
function DragonTowerSweepCmd.req()
    Dprint('CityAssistController-DragonTowerSweepCmd.req')
	local ret = DragonTowerSweepCmd.new()
    ret:initWithName("dragontower.quickbattle")
    ret:putParam("dealObject", CCString:create("auto"))
    ret:send()
end

function DragonTowerSweepCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
        return data
    end

    -- dump(data, 'CityAssistController-DragonTowerSweepCmd:handleReceive')
    local _params = dict:objectForKey("params")
    DragonTowerController:call("getInstance"):call("updateDragonTowerData", _params)
    CityAssistController:getInstance():showDragonTowerSweepResult(data)
	return true
end

------------------------------------------------- 
function CityAssistController:getInstance()
    if not instance then 
        instance = CityAssistController.new() 
    end
    return instance
end

function CityAssistController:ctor()
    local _playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.v_playerUid = _playerInfo:getProperty("uid")
end

-- 是否开启
function CityAssistController:isOpen()
    if isCrossServerNow() then
        return false
    end
    if CCCommonUtilsForLua:isFunOpenByKey("territory_assist") then
        local _limitLv = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "territory_assist", "k1"))
        local _mlv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
        return _mlv >= _limitLv
    end
    return false
end

-- 打开界面
function CityAssistController:openView()
    PreviewController:initInfo()
    local view = Drequire('game.city.CityAssistView').create()
	PopupViewController:addPopupInView(view)
end

-- 获取数据
function CityAssistController:getData()
    if self.v_xmlData == nil then
        self.v_xmlData = CCCommonUtilsForLua:getGroupByKey("territory_assist")
    end
    
    self.v_data = {}
    for k,v in pairs(self.v_xmlData or {}) do
        local _groupIndex = atoi(v.group_index)
        if self.v_data[_groupIndex] == nil then
            self.v_data[_groupIndex] = {}
            self.v_data[_groupIndex].title = v.group_name
            self.v_data[_groupIndex].index = v.index
            self.v_data[_groupIndex].items = {}
        end
        local _config = taskHandle[v.type] and taskHandle[v.type].config(v) or {}
        table.insert(self.v_data[_groupIndex].items, 
        {   
            title = v.item_name,        --标题
            isOpen = _config.open,      --是否开启 0:未开启    1:已开启    2:未解锁
            showType = v.show_type,     --显示类型  1:进度  2:CD
            exeOrder = _config.exeOrder,--任务执行顺序
            cur = _config.cur,          --进度当前值
            target = _config.target,    --进度最大值
            index = v.index,            --索引
            type = v.type,              --任务类型
            icon = v.icon,              --图标
            multiply = v.multiple,      --特权倍数
            cd = _config.cd,            --cd时间
            stamp = _config.stamp,      --CD结束时间戳
            go = v.go,
            gotype = v.gotype,
            extra = _config.extra       --扩展数据
        })
    end
    table.sort(self.v_data, function(a, b)
        return atoi(a.index) < atoi(b.index)
    end)
    for k,v in pairs(self.v_data or {}) do
        table.sort(v.items, function(a, b)
            return atoi(a.index) < atoi(b.index)
        end)
    end
    -- dump(self.v_data, 'CityAssistController:getData', 10)
    return self.v_data
end

-- 执行任务
function CityAssistController:doTask()
    -- 执行：可顺序执行的任务
    for i,v in ipairs(self.v_data or {}) do
        for _,vv in ipairs(v.items or {}) do
            if vv.exeOrder == nil and vv.isOpen == 1 and vv.pass == nil then
                if self.v_curType == vv.type and vv.waiting then
                    vv.waiting = false
                    if vv.showType == "1" and vv.cur and vv.target then
                        if vv.type ~= "2" then
                            vv.cur = vv.target
                        end
                    end
                    if vv.showType == "2" then
                        if vv.cd then
                            vv.stamp = getTimeStamp() + atoi(vv.cd)
                            CityAssistController:getInstance():setRecord(vv.type, vv.stamp)
                        elseif vv.type == "9" then  -- 装卸货物
                            vv.stamp = PortActController:call("getInstance"):getProperty("m_nextRewardTime")
                        end
                    end
                    self.v_curType = nil
                    CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))

                elseif (vv.showType == "1" and atoi(vv.cur) < atoi(vv.target))
                    or (vv.showType == "2" and getTimeStamp() > atoi(vv.stamp))
                    then
                    vv.waiting = true
                    self.v_curType = vv.type
                    CCSafeNotificationCenter:postNotification("CityAssistView:refreshWorkingDesc", CCString:create(vv.title))
                    CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))
                    if taskHandle[vv.type] then
                        taskHandle[vv.type].doTask(vv)
                    end
                    return i
                end
            end
        end
    end

    -- 执行：需要中断操作的任务
    for i,v in ipairs(self.v_data or {}) do
        for _,vv in ipairs(v.items or {}) do
            if vv.exeOrder == 2 and vv.isOpen == 1 and vv.pass == nil then
                if self.v_curType == vv.type and vv.waiting then
                    vv.waiting = false
                    if vv.showType == "1" and vv.cur and vv.target then
                        if vv.type ~= "1" then  -- 是否英雄试炼
                            vv.cur = vv.target
                        end
                    end
                    self.v_curType = nil
                    CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))

                elseif (vv.showType == "1" and atoi(vv.cur) < atoi(vv.target))
                    or (vv.showType == "2" and getTimeStamp() > atoi(vv.stamp))
                    then
                    if vv.type ~= "1" then  -- 是否英雄试炼
                        vv.waiting = true
                    end
                    self.v_curType = vv.type
                    CCSafeNotificationCenter:postNotification("CityAssistView:refreshWorkingDesc", CCString:create(vv.title))
                    CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))
                    if taskHandle[vv.type] then
                        taskHandle[vv.type].doTask(vv)
                    end
                    return i
                end
            end
        end
    end
    CCSafeNotificationCenter:postNotification("CityAssistView:endTask")
end

-- 设置任务完成
function CityAssistController:setFinish(type)
    for i,v in ipairs(self.v_data or {}) do
        for _,vv in ipairs(v.items or {}) do
            if vv.type == type then
                vv.cur = vv.target
                CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))
                return
            end
        end
    end
end

-- 显示龙塔扫荡结果
function CityAssistController:showDragonTowerSweepResult(data)
    -- dump(data, 'CityAssistController:showDragonTowerSweepResult', 10)
    if data then
        if data.tower then
            local _break = false
            for i,v in ipairs(self.v_data or {}) do
                for _,vv in ipairs(v.items or {}) do
                    if vv.type == "2" then
                        vv.cur = atoi(data.tower.currentlayer) - 1
                        vv.pass = true
                        vv.waiting = false
                        CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(vv.type))
                        _break = true
                        break
                    end
                end
                if _break then break end
            end
        end

        local view = Drequire("game.NewDragon.DragonTowerSweepResultNew").create2(data, true)
        PopupViewController:addPopupInView(view)
    end
end
-- 
function CityAssistController:setRecord(key, value)
    cc.UserDefault:getInstance():setIntegerForKey(self.v_playerUid..key, value);
    cc.UserDefault:sharedUserDefault():flush()
end

function CityAssistController:getRecord(key, default)
    return cc.UserDefault:getInstance():getIntegerForKey(self.v_playerUid..key, default or 0)
end

function CityAssistController:taskPass(data, hint)
    if hint then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(hint))
    end
    data.waiting = false
    data.pass = true
    CCSafeNotificationCenter:postNotification("CityAssistItemCell:setRefresh", CCString:create(data.type))
    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
end

function CityAssistController:curTaskPass()
    if self.v_curType then
        for i,v in ipairs(self.v_data or {}) do
            for _,vv in ipairs(v.items or {}) do
                if vv.type == self.v_curType then
                    self:taskPass(vv)
                    return
                end
            end
        end
    end
end
--[[ 
    1=英雄试炼   2=龙塔试炼  3=幸运转盘（废弃）  4=精铁转盘  5=水晶转盘  6=普通研习  7=高级研习  8=普通招募  9=装卸货物  10=联盟宝藏 
    11=献祭 12=文明结晶 13=科研工坊 14=收取资源 15=一键增产 16=宝石挖掘 17=阵法演练

    open: 1-已开启  2-未解锁  其他-即将开启
 ]]
-- 1=英雄试炼
taskHandle["1"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1
        local _extra = nil
        
        if _open > 0 then
            local _isUnlock = false
            local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HALLOFHERO)  --英雄殿堂
            if buildId > 0 then
                local _serverTbl = PreviewController.serverDataTbl
                if _serverTbl then
                    if FunBuildController:call("getMainCityLv") >= atoi(_serverTbl.levelLimit) then
                        _isUnlock = true
                        if atoi(_serverTbl.maxStagePass) > 0 then
                            _cur = _target
                        else
                            _cur = math.max(0, atoi(_serverTbl.stage) - 1) --当前进度
                        end
                        local _priceGold = 0
                        local HeroTowerCleanController = require("game.hero.NewHeroClean.HeroTowerCleanController").getInstance()
                        if HeroTowerCleanController then
                            _priceGold = atoi(HeroTowerCleanController.cleanPriceGold)
                        end
                        _extra = {
                            groupId = _serverTbl.groupId,   -- 当前难度
                            maxPassedGroupId = _serverTbl.maxPassedGroupId, -- 当前已通关的难度级别
                            maxStagePass = _serverTbl.maxStagePass,         -- 是否通关
                            priceItemId = "213575", -- 英雄试炼卷
                            priceItemCount = "1",   -- 每次消耗道具的数量
                            priceGold = _priceGold, -- 每次消耗金币的数量
                        }
                    end
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cur=_cur, target=_target, exeOrder=2, extra = _extra}
    end,

    doTask = function(data)
        local _maxPassedGroupId = atoi(data.extra.maxPassedGroupId)
        local _groupId = atoi(data.extra.groupId)
        if atoi(data.extra.maxStagePass) <= 0 and _maxPassedGroupId > 0 and _maxPassedGroupId >= _groupId then
            local PveDataController = require("game.Training.PveDataController").getInstance()
            -- 第一步获取数据
            if data.doStep == nil then
                Dprint('CityAssistController:taskHandel-heropve', 1)
                local cmd = Drequire("game.Training.command.PveGetAllLevelsCmd"):create(function(tbl)
                    tbl.noPopup = true
                    PveDataController:refreshAllLevelBase(tbl)
                    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
                    data.doStep = true
                end)
                cmd:sendAndRelease()
                return
            end

            -- 选择难度
            if atoi(PveDataController.groupId) < 1 then
                Dprint('CityAssistController:taskHandel-heropve', 2)
                local cmd = Drequire("game.Training.command.PveSelectTrainingLevelCmd"):create(_maxPassedGroupId, function(tbl)
                    PveDataController.groupId = tbl.groupId
                    PveDataController.stage = tbl.stage
                    PveDataController.maxStagePass = tbl.maxStagePass
        
                    local stage_ = tonumber(tbl.stage)
                    if stage_ > 0 then
                        stage_ = (stage_ - 1) * 2 + 1
                    else
                        stage_ = 1
                    end
                    CCSafeNotificationCenter:postNotification("PveMapNode_v2_updateView", CCInteger:create(atoi(stage_)))
                    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
                end)
                cmd:sendAndRelease()
                return
            end

            -- 选择英雄
            if not PveDataController.m_queueArray or #PveDataController.m_queueArray == 0 then
                Dprint('CityAssistController:taskHandel-heropve', 3)
                local data = PveDataController.heroDataList
                if not data or #data == 0 then
                    CityAssistController:getInstance():taskPass(data, "4502052")    -- 4502052=您当前没有英雄可以出征，无法进行试炼
                    return
                end

                -- 自动选择
                local heroTable = HeroManager.getHeroInfo()
                if heroTable == nil then
                    CityAssistController:getInstance():taskPass(data, "4502052")    -- 4502052=您当前没有英雄可以出征，无法进行试炼
                    return 
                end
                local i = 1
                local heroData = {}
                for k,v in pairs(heroTable) do
                    if v ~= nil and v.id ~= nil  then
                        local leadForce = PveDataController:getHeroLeadForce(v.id)
                        if atoi(leadForce)  > 0 then
                            heroData[i] = v
                            heroData[i].leadForce = leadForce
                            i = i + 1
                        end
                    end
                end
                table.sort(heroData,function (a,b)
                    return atoi(a.level) > atoi(b.level)
                end)

                local PveController = require("game.Training.PveController").getInstance()
                local heros = PveController:getSelectedHeroInOrder()
                if heros == nil or #heros == 0 then
                    for i = 1, 5 do 
                        if #heroData >= i then
                            PveController:setHeroSelect(heroData[i].id)
                        end
                    end
                end

                local heros = PveController:getSelectedHero()
                if heros == nil then
                    CityAssistController:getInstance():taskPass(data, "4502052")    -- 4502052=您当前没有英雄可以出征，无法进行试炼
                    return
                end
            
                local tmpheros = ""
                for k,v in pairs(heros) do 
                    if tmpheros ~= "" then 
                        tmpheros = string.format("%s;%s",tmpheros,k)
                    else
                        tmpheros = k
                    end
                end

                local cmd = Drequire("game.Training.command.PveSelectHeroCmd"):create(tmpheros, function(tbl)
                    PveDataController.m_queueArray = tbl.queueArray
                    PveController:clearSelectList()
                    CCSafeNotificationCenter:postNotification("PveHeroView_SelectHeroUpdate")
                    CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
                end)
                cmd:sendAndRelease()
                return
            end
            Dprint('CityAssistController:taskHandel-heropve', 4)

            -- 打开扫荡界面
            local view = Drequire("game.hero.NewHeroClean.HeroTowerCleanPopupView_v2"):create()
            PopupViewController:call("addPopupView", view)

            data.pass = true
        else
            CityAssistController:getInstance():taskPass(data, "4502097")    --4502097=该难度通关后可进行扫荡
        end
    end
}

-- 2=龙塔试炼
taskHandle["2"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1
        
        if _open > 0 then
            local _isUnlock = false

            -- 龙塔是否解锁
            local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_DRAGONTOWER)
            if buildId > 0 then
                local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", buildId)
                --该建筑已有，判断是否解锁
                if buildInfo then
                    if buildInfo:getProperty("open") <= FunBuildController:call("getMainCityLv") then
                        _isUnlock = true
                        local _serverTbl = PreviewController.serverDataTbl
                        if _serverTbl then
                            _cur = _serverTbl.currentLayer --当前进度
                        end
                    end
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end

        return {open=_open, cur=_cur, target=_target}
    end,

    doTask = function(data)
        local _serverTbl = PreviewController.serverDataTbl
        if _serverTbl then
            local _maxLayer = atoi(_serverTbl.quickBattleMaxLayer)
            local _curLayer = atoi(_serverTbl.quickBattleCurrentLayer)

            if _maxLayer > _curLayer then
                local _canCleanLayer = math.min(_maxLayer - _curLayer + 1, DragonTowerController:call("getInstance"):getProperty("cleanNeedMaxLayer"))
                if _canCleanLayer > 0 then
                    local _energy = DragonTowerController:call("getInstance"):getProperty("cleanNeedEnergy")
                    -- 是否可以扫荡
                    local _stamine = WorldController:call("getInstance"):getProperty("currentStamine")
                    if _stamine >= _energy then
                        data.pass = true
                        data.waiting = false
                        DragonTowerSweepCmd.req()
                        return
                    end
                end
            end
        end

        CityAssistController:getInstance():taskPass(data)
    end
}

-- 4=精铁转盘
taskHandle["4"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1

        if _open > 0 then
            local _isUnlock = false

            if CCCommonUtilsForLua:isFunOpenByKey("hero_roulette") then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SACRIFICE)  --许愿池
                if buildId > 0 then
                    local _limitLv = atoi(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", IRON_WHEEL_ID,"minlevel"))
                    local _mlv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
                    if _mlv >= _limitLv then    --已达到限制等级
                        _isUnlock = true
                        local _serverTbl = PreviewController.serverDataTbl
                        if _serverTbl then
                            _cur = _target - atoi(_serverTbl.heroTurnTableFreeTimes)
                        end
                    end
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cur=_cur, target=_target}
    end,

    doTask = function(data)
        OpenWheelCmd.req(IRON_WHEEL_ID, 1, IRON_WHEEL_TYPE)
    end
}

-- 5=水晶转盘
taskHandle["5"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1
        if _open > 0 then
            local _isUnlock = false

            if CCCommonUtilsForLua:isFunOpenByKey("dragonglass_charge") then
                _isUnlock = true
                local _serverTbl = PreviewController.serverDataTbl
                if _serverTbl then
                    _cur = _target - atoi(_serverTbl.crystalTurnTableFreeTimes)
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cur=_cur, target=_target}
    end,
    doTask = function(data)
        OpenWheelCmd.req(CRYSTAL_WHEEL_ID, 1, CRYSTAL_WHEEL_TYPE)
    end
}

-- 6=普通研习
taskHandle["6"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = MagicLuckDrawController.v_normalFreeCurCount --今日当前免费普通研习次数
        local _target = tonumber(param.target) or 1

        if _open > 0 then
            local _isUnlock = false

            if isMagicDrawOpen() then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SCIENE)
                if buildId > 0 then
                    _isUnlock = true
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        
        return {open=_open, cur=_cur, target=_target}
    end,
    doTask = function(data)
        MagicLuckDrawController:reqLuckDraw(
            MagicLuckDrawController.ITEMID_NORMAL, 
            atoi(data.target) - atoi(data.cur), 
            MagicLuckDrawController:getNormalMemory(), 
            true)
    end
}

-- 7=高级研习
taskHandle["7"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = MagicLuckDrawController.v_seniorFreeCurCount --今日当前免费高级研习次数
        local _target = tonumber(param.target) or 1

        if _open > 0 then
            local _isUnlock = false

            if isMagicDrawOpen() then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_SCIENE)
                if buildId > 0 then
                    _isUnlock = true
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        
        return {open=_open, cur=_cur, target=_target}
    end,
    doTask = function(data)
        MagicLuckDrawController:reqLuckDraw(
            MagicLuckDrawController.ITEMID_SENIOR, 
            atoi(data.target) - atoi(data.cur), 
            MagicLuckDrawController:getSeniorMemory(), 
            true)
    end
}

-- 8=普通招募
taskHandle["8"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = 1
        if isFunOpenByKey("general_draw_new") then  -- 英雄多卡池招募
            _target, _cur = require("game.hero.recruit.HeroRecruitController").getInstance():getFreeCount("40895001")
        else
            _cur = HeroLuckDrawController.v_normalFreeCurCount --今日当前免费普通研习次数
            _target = tonumber(param.target) or 1
        end
                
        if _open > 0 then
            local _isUnlock = false

            if CCCommonUtilsForLua:isFunOpenByKey("general_rank") then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HALLOFHERO)
                if buildId > 0 then
                    _isUnlock = true
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        
        return {open=_open, cur=_cur, target=_target}
    end,
    doTask = function(data)
        local count = math.max(0, atoi(data.target) - atoi(data.cur))
        -- 招募
        if isFunOpenByKey("general_draw_new") then  -- 英雄多卡池招募
            require("game.hero.recruit.HeroRecruitController").getInstance():reqRecruit({drawId = "40895001", count = count, isAssist = true})
        else
            HeroLuckDrawController:reqLuckDraw(HeroLuckDrawController.ITEMID_NORMAL, count, true)
        end
        -- 去掉英雄殿堂气泡
        local scene = ImperialScene:call("getInstance")
        if scene then
            scene:call("setNeedRefreshHeroBuildIco", 0);
        end
    end
}

-- 9=装卸货物
taskHandle["9"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _stamp = nil

        if _open > 0 then
            local _isUnlock = false

            if not FunBuildController:call("getInstance"):call("checkSpeBuildLock", SPE_BUILD_CARGO) then
                _stamp = PortActController:call("getInstance"):getProperty("m_nextRewardTime")
                _isUnlock = true
            end

            if _isUnlock == false then
                _open = 2
            end
        end

        return {open=_open, stamp=_stamp}
    end,

    doTask = function(data)
        PortActController:call("getInstance"):call("startTimeRwd")
    end
}

-- 11=献祭
taskHandle["11"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1

        if _open > 0 then
            local _isUnlock = false

            -- 是否有联盟
            if GlobalData:call("getPlayerInfo"):call("isInAlliance") then
                -- 联盟奇迹是否开启
                if CCCommonUtilsForLua:isFunOpenByKey("civilazation_wonders") then
                    local CiviMiracleManager = require("game.allianceTerritory.civiMiracle.CiviMiracleManager")
                    if CiviMiracleManager then
                        --联盟奇迹是否存在
                        if atoi(CiviMiracleManager.pointIndex) > 0 and atoi(CiviMiracleManager.civiType) > 0 then 
                            -- 献祭是否解锁
                            _isUnlock = (not CiviMiracleManager.isSacrificeLock())
                            if _isUnlock then
                                _cur = math.max(0, _target - atoi(CiviMiracleManager.freeTimes))
                            end
                        end
                    end
                end
            end

            if _isUnlock == false then
                _open = 2
            end

        end

        return {open=_open, cur=_cur, target=_target}
    end,

    doTask = function(data)
        local NormalSacrificeType = 1
        require("game.allianceTerritory.civiMiracle.CiviMiracleCmdHelper").sacrifice(NormalSacrificeType, data.target - data.cur)
    end
}

-- 12=文明结晶
taskHandle["12"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cd = atoi(param.cd)
        local _stamp = nil
        if _open > 0 then
            local _isUnlock = false

            local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORTRESS)
            if buildId > 0 then
                -- 判断文明堡垒是否放置
                if CivFortressController:getCivFortressStatus() > 0 then
                    _isUnlock = true
                    _stamp = CityAssistController:getInstance():getRecord(param.type)
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cd=_cd, stamp=_stamp}
    end,
    doTask = function(data)
        CivFortress2Controller:reqOneKeyGather()
    end
}

-- 13=科研工坊
taskHandle["13"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cd = nil
        local _stamp = nil

        if _open > 0 then
            _cd = atoi(param.cd)
            local _isUnlock = false

            local _biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
            for k, v in pairs(_biMap or {}) do
                local _itemId = v:getProperty("type")
                if v:getProperty("type") == FUN_BUILD_SCIENCESTONE then
                    -- 判断是否解锁
                    if v:getProperty("open") <= FunBuildController:call("getMainCityLv") then
                        _stamp = CityAssistController:getInstance():getRecord(param.type)
                        _isUnlock = true
                        break
                    end
                end
            end

            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cd=_cd, stamp=_stamp}
    end,

    doTask = function(data)
        local _uuids = nil
        local _biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
        for k, v in pairs(_biMap or {}) do
            if v:getProperty("type") == FUN_BUILD_SCIENCESTONE then
                if _uuids == nil then
                    _uuids = v:getProperty("uuid")
                else
                    _uuids = _uuids .. ";" .. v:getProperty("uuid")
                end
            end
        end
        if _uuids then
            BatchCollectScienceStoneCmd.req(_uuids)
        else
            CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
        end
    end
}

-- 14=收取资源
taskHandle["14"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cd = nil
        local _stamp = nil

        if _open > 0 then
            _cd = atoi(param.cd)
            _stamp = CityAssistController:getInstance():getRecord(param.type)
        end
        return {open=_open, cd=_cd, stamp=_stamp}
    end,
    
    doTask = function(data)
        local _uuids = nil
        local _biMap = FunBuildController:call("getInstance"):getProperty("curBuildsInfo")
        for k, v in pairs(_biMap or {}) do
            local _type = v:getProperty("type")
            if _type == FUN_BUILD_FOOD or _type == FUN_BUILD_WOOD or _type == FUN_BUILD_IRON or _type == FUN_BUILD_STONE then
                if _uuids == nil then
                    _uuids = v:getProperty("uuid")
                else
                    _uuids = _uuids .. ";" .. v:getProperty("uuid")
                end
            end
        end

        if _uuids then
            BatchCollectResCmd.req(_uuids)
        else
            CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
        end
    end
}

-- 16=宝石挖掘
taskHandle["16"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1
        if _open > 0 then
            local _isUnlock = false
            local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
            if EquipmentGemController:isOpen() then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_FORGE)  --铁匠铺
                if buildId > 0 then
                    local _serverTbl = PreviewController.serverDataTbl
                    if _serverTbl and _serverTbl.gemInfo then
                        _isUnlock = true
                        _target = atoi(_serverTbl.gemInfo.maxRcvdTimes)
                        _cur = math.max(0, _target - atoi(_serverTbl.gemInfo.leftFreeTimes))
                    end
                end
            end
            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cur=_cur, target=_target}
    end,

    doTask = function(data)
        require("game.equipment.gem.EquipmentGemCommand").reqDig(1, true)
    end
}

-- 17=阵法演练
taskHandle["17"] = {
    config = function(param)
        local _open = atoi(param.isOpen)
        local _cur = 0
        local _target = tonumber(param.target) or 1
        if _open > 0 then
            local _isUnlock = false
            if isFunOpenByKey('formation_train') then
                local ctrl = require('game.formationTrain.FormationTrainCtr'):getInstance()
                if ctrl:checkFTLevelOpen() then
                    local _serverTbl = PreviewController.serverDataTbl
                    if _serverTbl and table.isNilOrEmpty(_serverTbl.formationInfo) == false then
                        _isUnlock = true
                        local configModel = ctrl:getConfigModel()
                        local drawInfo = ctrl:getBagModel():getDrawInfor()
                        _target = configModel:getDrawFreeNum()
                        _cur = math.max(0, _target - atoi(_serverTbl.formationInfo[1].freeTimes))
                        FormationActivityId = _serverTbl.formationInfo[1].activityId
                        FormationDrawId = _serverTbl.formationInfo[1].drawId
                    end
                end
            end
            if _isUnlock == false then
                _open = 2
            end
        end
        return {open=_open, cur=_cur, target=_target}
    end,

    doTask = function(data)
        if isFunOpenByKey('formation_train_close_1') then
            CityAssistController:getInstance():taskPass(data, "380038")
            return
        end
        local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr'):getInstance()
        if FormationTrainCtr:getBagModel():checkBagMax() then
            LuaController:flyHint("", "", getLang('9711936'))--9711936=阵法仓库已满
            CCSafeNotificationCenter:postNotification("CityAssistView:doTask")
            return
        end

        local activityId = FormationActivityId
        if string.isNilOrEmpty(activityId) then
            activityId = "42740000"
        end
        local drawId = FormationDrawId
        if string.isNilOrEmpty(drawId) then
            drawId = "0"
        end
        FormationTrainCtr:getCmdManager():reqFormationTrainDraw(1, activityId, drawId, true)
    end
}

return CityAssistController