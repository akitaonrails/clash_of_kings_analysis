-- 新版总览 

local OverviewController = class("OverviewController")
local OverviewTypeDefine = require("game.CommonPopup.OverviewNew.OverviewTypeDefine")
local OverviewStateHandler = require("game.CommonPopup.OverviewNew.OverviewStateHandler")
local OverviewGotoHandler = require("game.CommonPopup.OverviewNew.OverviewGotoHandler")

local OverviewCommand = class("OverviewCommand", LuaCommandBase)

function OverviewCommand.create(type)
    local ret = OverviewCommand.new()
    ret:initWithName("overview_new.data")
    if type then
        ret:putParam("type", CCString:create(atoi(type)))
    end
    return ret
end

function OverviewCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
	end
	OverviewController.getInstance():updateServerData(tbl)
    OverviewController.getInstance():onCheckAllRed()
    CCSafeNotificationCenter:postNotification("overview.refresh")
    return true
end


local _overviewInstance = _overviewInstance or nil

function OverviewController.getInstance()
    if not _overviewInstance then
    	_overviewInstance = OverviewController.new()
        guiCommonGlobal.controllerAutoPurge(_overviewInstance)
    end

    return _overviewInstance
end

function OverviewController.purgeData()
    if self.m_redAllSchedule then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_redAllSchedule)
        self.m_redAllSchedule = nil
    end
    if self.m_redListSchedule then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_redListSchedule)
        self.m_redListSchedule = nil
    end

	if _overviewInstance then
		_overviewInstance = nil 
	end
end

function OverviewController:ctor()
    -- 服务器数据
    self.m_serverData = {}

    -- 配置数据
    local xmlData = luaXmlController:getGroupByKey("luaxml_overview_new")
    self.m_xmlData = luaXmlController:getCloneLuaXml(xmlData)

    -- 所有数据
    self.m_configData = {}

    -- 服务器下发不开的类型
    self.m_noOpenList = {}

    -- 行军uuid存储
    self.m_troopList = {}

    -- 红点展示存储
    self.m_showRedlist = {}

    -- subId xmlData 处理
    self.m_subIdData = {}

    self.m_isInit = false
end

function OverviewController:requestServerData(type)
    local cmd = OverviewCommand.create(type)
    cmd:send()
end

function OverviewController:updateServerData(dict)
    if not dict then return end

    self.m_noOpenList = {}
    self.m_serverData = {}

    if dict.queueList then
        for _, list in ipairs(dict.queueList) do
            for _, data in ipairs(list) do
                local type = tonumber(data.type)
                local subType = tonumber(data.qindex)
                if not self.m_serverData[type] then
                    self.m_serverData[type] = {}
                end
                self.m_serverData[type][subType] = data
            end
        end
    end

    if dict.noOpenList then
        for _, type in ipairs(dict.noOpenList) do
            self.m_noOpenList[tonumber(type)] = 1
        end
    end

    -- if self.m_isInit == false then
    --     self.m_isInit = true
    --     self:initData()
    -- end
end

function OverviewController:updatePushServerData(dict)
    if not dict then return end

    if dict.queueList then
        for _, list in ipairs(dict.queueList) do
            for _, data in ipairs(list) do
                local type = tonumber(data.type)
                local subType = tonumber(data.qindex)
                if not self.m_serverData[type] then
                    self.m_serverData[type] = {}
                end
                self.m_serverData[type][subType] = data
            end
        end
    end

    if dict.noOpenList then
        for _, type in ipairs(dict.noOpenList) do
            self.m_noOpenList[tonumber(type)] = 1
        end
    end
end

function OverviewController:getServerData(type, subType)
    if not self.m_serverData then
        return nil
    end
    if not self.m_serverData[tonumber(type)] then
        return nil
    end
    local data = self.m_serverData[tonumber(type)][tonumber(subType)]
    if data then
        return data
    end
    return nil
end

function OverviewController:initData()
    self.m_configData = {}
    self.m_tab1MaxOrder = 0
    self.m_tab2MaxOrder = 0
    
    for id, config in pairs(self.m_xmlData) do 
        if config.visible == "1" and self:checkServer(config.serverType) and self:checkUnlockLv(config.unlockLv) and self:checkServerOpen(config.type) 
        and self:checkUnlockDay(config.unlockDays) then
            config.type = tonumber(config.type)
            config.viewOrder = self:getTypeViewOrder(config.type, tonumber(config.viewOrder))
            config.localVisible = self:isTypeVisible(config.type)
            config.subList = self:getSubList(config.subId)
            if config.isWorld == "0" and self.m_tab1MaxOrder < config.viewOrder then
                self.m_tab1MaxOrder = config.viewOrder
            elseif config.isWorld == "1" and self.m_tab2MaxOrder < config.viewOrder then
                self.m_tab2MaxOrder = config.viewOrder              
            end
            self.m_configData[config.type] = config -- 编辑界面都添加
        end
    end
end

function OverviewController:checkUnlockDay(unlockDay)
    -- 检测开服时间
    if not unlockDay then
        return true
    end
    if unlockDay == "0" then
        return true
    end

    local curDay = utils.getCurrentOpenServerDay()
    return curDay >= tonumber(unlockDay)
end

function OverviewController:checkUnlockLv(unlockLv)
    local cityLv = FunBuildController:call("getMainCityLv")
    return cityLv >= tonumber(unlockLv)
end

function OverviewController:checkServer(serverType)
    -- serverType 0都用 1正式服 2怀旧服
    local isGreenSever = GlobalDataCtr.checkIsGreenServer()
    if serverType == "0" then
        return true
    end
    if isGreenSever and serverType == "2" then
        return true
    end
    if not isGreenSever and serverType == "1" then
        return true
    end
    return false
end

function OverviewController:checkServerOpen(type)
    if self.m_noOpenList[tonumber(type)] then
        return false
    end
    return true
end

-- 获取本地类型顺序
function OverviewController:getTypeViewOrder(type, configOrder)
    local uid = PlayerInfoController:getUid()
    local key = "Overview_"..tostring(type).."_order"..uid
	local order = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
    if order ~= 0 then
        return order
    end
	return configOrder
end

-- 设置本地类型顺序
function OverviewController:setTypeViewOrder(type, order)
    local uid = PlayerInfoController:getUid()
    local key = "Overview_"..tostring(type).."_order"..uid
	cc.UserDefault:getInstance():setIntegerForKey(key, order)
    cc.UserDefault:getInstance():flush()
end

-- 获取本地是否展示
function OverviewController:isTypeVisible(type)
    local uid = PlayerInfoController:getUid()
    local key = "Overview_"..tostring(type).."_visible"..uid
    return cc.UserDefault:getInstance():getBoolForKey(key, true)	
end

-- 设置本地是否展示
function OverviewController:setTypeVisible(type, visible)
    local uid = PlayerInfoController:getUid()
    local key = "Overview_"..tostring(type).."_visible"..uid
	cc.UserDefault:getInstance():setBoolForKey(key, visible)
	cc.UserDefault:getInstance():flush()
end

function OverviewController:getShowData()
    if not next(self.m_configData) then
        self:initData()
    end
    local t = {}
    for _, config in pairs(self.m_configData) do
        if config.localVisible then
            t[config.type] = config
        end
    end
    return t
end

function OverviewController:getAllData()
    self:initData()
    return self.m_configData
end

function OverviewController:getSubList(subId)
    local t = {}

    local arr = string.split(subId, "|")
    for _, id in ipairs(arr) do
        local config = self.m_subIdData[id]
        if not config then
            local temp = luaXmlController:getPropDictByIdGroup("luaxml_overview_sub_new", id)
            config = luaXmlController:getCloneLuaXml(temp)
            self.m_subIdData[id] = config
        end

        --local temp = luaXmlController:getPropDictByIdGroup("luaxml_overview_sub_new", id)
        
        if config and config.visible == "1" then
            config.subType = tonumber(config.subType)
            config.type = tonumber(config.type)
            config.order = tonumber(config.viewOrder)
            if not string.isNilOrEmpty(config.buildType) then
                config.buildType = tonumber(config.buildType)
            end
            if config.type == OverviewTypeDefine.Type.Troop and config.subType == 7 then
                -- 行军第7队列 只在最强王国远征阶段展示
                local obj = ActivityController:call("getActObj", "57155")
                if obj ~= nil then
                    local stage = require("game.fortress.FortressController").getInstance():getCurStage()
                    if stage == 8 then
                        table.insert(t, config)
                    end
                end
            elseif config.type == OverviewTypeDefine.Type.Troop and config.subType == 8 then
                if GlobalDataCtr.checkIsGreenServer() then
                    local state = CCCommonUtilsForLua:isFunOpenByKey("extra_queue_recharge")
                    if state then
                        table.insert(t, config)
                    end
                else
                    table.insert(t, config)
                end
            else
                table.insert(t, config)
            end 
        end
    end
    return t
end

function OverviewController:getConfigViewOrder(id)
    local configOrder = luaXmlController:getPropByIdGroup("luaxml_overview_new", id, "viewOrder")
    return tonumber(configOrder)
end

function OverviewController:getStateInfo(subData)
    if not subData then
        return {}
    end
    if subData.buildType ~= nil then
        if not self:checkIsBuildUnlock(subData.buildType) then
            return {state = OverviewTypeDefine.State.Lock} -- 建筑没解锁
        end
    end

    local handler = OverviewStateHandler._stateHandler[subData.type]
    if handler then
        return handler(subData)
    end
    return {}
end

function OverviewController:getStateDescInfo(subData, stateInfo)
    local state = stateInfo.state
    local itemId = tostring(stateInfo.itemId)

    local TheHeavensController = require("game.TheHeavens.TheHeavensController").getInstance()

    if state == OverviewTypeDefine.State.Lock then
        local arr = string.split(subData.desc_lock, "|")
        if subData.type == OverviewTypeDefine.Type.Alliance then
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local isInAlliance = playerInfo:call("isInAlliance") 
            if not isInAlliance then
                if arr[2] then arr[2] = "52666160" end -- 未加入 
            end
        end
        if arr[1] then arr[1] = getLang(arr[1]) end
        if arr[2] then arr[2] = getLang(arr[2]) end
        
        return arr
    end

    if state == OverviewTypeDefine.State.Idle then
        local arr = string.split(subData.desc_idle, "|")
        if arr[1] then arr[1] = getLang(arr[1]) end
        if arr[2] then
            local param1 = ""
            local param2 = ""
            if subData.type == OverviewTypeDefine.Type.Monster then
                param1 = CCCommonUtilsForLua:call("getBossMonsterAttackTimes")
            elseif subData.type == OverviewTypeDefine.Type.Tournament then
                local curFight = stateInfo.curFight
                local maxFight = stateInfo.maxFight
                if curFight and maxFight then
                    param1 = tostring(curFight).."/"..tostring(maxFight)
                end
            elseif subData.type == OverviewTypeDefine.Type.Hospital then
                local treatList = GlobalData:call("shared"):getProperty("treatList")
                local treateMax = ArmyController:call("getInstance"):call("getMaxNumByType",2)
                local limit = ArmyController:call('getInstance'):call("getHospitalLimit")
                local total = treateMax + limit
                local limit = ArmyController:call('getInstance'):call("getHospitalLimit")
                local currentNum = 0
                for k, treatInfo in pairs(treatList) do
                    if treatInfo then
                        local dead = treatInfo:getProperty("dead")
                        currentNum = currentNum + dead
                    end
                end
                param1 = tostring(currentNum).."/"..tostring(total)
            elseif subData.subType == OverviewTypeDefine.AllianceType.AllianceDonate then
                local serverData = self:getServerData(subData.type, subData.subType)
                if serverData then
                    param1 = serverData.params.remainNum.."/"..serverData.params.maxNum
                end
            end
            if param1 ~= "" then
                arr[2] = getLang(arr[2], tostring(param1))
            else 
                arr[2] = getLang(arr[2])
            end
        end
        return arr
    end

    if state == OverviewTypeDefine.State.Complete then
        local arr = string.split(subData.desc_done, "|")
        if arr[1] then
            if subData.type == OverviewTypeDefine.Type.SoldierTrain then
                if not string.isNilOrEmpty(itemId) then
                    local armyName = CCCommonUtilsForLua:getPropByIdGroup("arms", itemId, "name")
                    arr[1] = getLang(arr[1], getLang(armyName))
                end
            elseif subData.type == OverviewTypeDefine.Type.TheHeavens then
                local landName = TheHeavensController:getExploreLandName()
                arr[1] = getLang(arr[1], landName)
            else 
                arr[1] = getLang(arr[1]) 
            end
        end
        if arr[2] then arr[2] = getLang(arr[2]) end
        return arr
    end

    if state == OverviewTypeDefine.State.Doing then
        local arr = string.split(subData.desc_ing, "|")
        if arr[1] then
            if subData.type == OverviewTypeDefine.Type.Building 
                or subData.type == OverviewTypeDefine.Type.SoldierTrain
                or subData.type == OverviewTypeDefine.Type.Science
            then
                local nameStr = "name"
                if subData.subType == OverviewTypeDefine.ScienceQueue.HighTech or subData.subType == OverviewTypeDefine.ScienceQueue.ForeignTech then
                    nameStr = "science_name"
                end
                if not string.isNilOrEmpty(itemId) then
                    local name = CCCommonUtilsForLua:getPropById(itemId, nameStr)
                    arr[1] = getLang(arr[1], getLang(name))
                end
            elseif subData.type == OverviewTypeDefine.Type.TheHeavens then
                local landName = TheHeavensController:getExploreLandName()
                arr[1] = getLang(arr[1], landName)
            elseif subData.type == OverviewTypeDefine.Type.AlchemyWorkShop then
                local serverData = self:getServerData(subData.type, subData.subType)
                if serverData then
                    local itemId = serverData.params.itemId
                    if itemId ~= nil then
                        local itemStr = luaXmlController:getPropByIdGroup("luaxml_alchemy_workshop_formula", itemId, "itemIds")
                        if not string.isNilOrEmpty(itemStr) then
                            local strArr = string.split(itemStr, ";")
                            if strArr[1] then
                                local name = utils.getItemNameByItemId(strArr[1])
                                arr[1] = getLang(arr[1], name)
                            end
                        end  
                    end
                end
            else
                arr[1] = getLang(arr[1]) 
            end
        end
        if arr[2] then arr[2] = getLang(arr[2]) end

        if subData.type == OverviewTypeDefine.Type.Troop then
            arr[1] = stateInfo.key
            if stateInfo.finishTime == -1 then
                local point = WorldController:call("getPointByIndex", tonumber(stateInfo.endPointIndex))
                arr[2] = "<s18>"..tostring(point.x)..","..tostring(point.y)
            end
        end
        return arr
    end
    return {}
end

function OverviewController:checkIsBuildUnlock(buildType)
    local res = false
    local buildId = FunBuildController:call("getMaxLvBuildByType", buildType)
    local cityLv = FunBuildController:call("getMainCityLv")

	if buildId > 0 then
		local buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", buildId)
		--该建筑已有，判断是否解锁
		if buildInfo then
			local m_info_level = buildInfo:getProperty("level")
			local gloryUnlockType = buildInfo:getProperty("gloryUnlockType")
			local gloryUnlockValue = buildInfo:getProperty("gloryUnlockValue")
			local gloryUnlock = buildInfo:getProperty("gloryUnlock")
			local open = buildInfo:getProperty("open")
			--荣耀建筑解锁条件
			local gloryUnLock = gloryUnlock == false and gloryUnlockType ~= "" and gloryUnlockValue ~= ""
			--达到指定等级后开放条件（开放不一定解锁）
			local openUnLock = open > cityLv
			if gloryUnLock or openUnLock then	
				res = false
			else
				res = true
			end	
		end
	end
	return res
end

function OverviewController:onGoto(subData, stateInfo)
    if not subData or not stateInfo then
        return
    end
    local handler = OverviewGotoHandler._gotoHandler[subData.type]
    if handler then
        handler(subData, stateInfo)
    end
end 

function OverviewController:getMaxOrder(tab)
    if tab == 0 then 
        return self.m_tab1MaxOrder
    end
    return self.m_tab2MaxOrder
end

function OverviewController:setMaxOrder(order, tab)
    if tab == 0 then 
        self.m_tab1MaxOrder = order
    end
    self.m_tab2MaxOrder = order
end

function OverviewController:checkIsOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("overview_new")
end

function OverviewController:isInTroopList(uuid)
    if self.m_troopList[uuid] ~= nil then
        return true
    end
    return false
end 

function OverviewController:addToTroopList(uuid)
    self.m_troopList[uuid] = 1
end

function OverviewController:clearTroopList()
    self.m_troopList = {}
end

function OverviewController:removeFromTroopList(uuid)
    if self.m_troopList[uuid] ~= nil then
        self.m_troopList[uuid] = nil 
    end
end


function OverviewController:showRed()
    local bShow = next(self.m_showRedlist) ~= nil
    CCSafeNotificationCenter:postNotification("overview_red_show", CCBool:create(bShow))
end

function OverviewController:checkRedPointAll(dt)
    -- 所有都检测一遍
    self.m_showRedlist = {}
    local list = self:getShowData()
    for _, data in pairs(list) do
        if data.type ~= OverviewTypeDefine.Type.Troop then -- 行军不检测红点
            local subList = data.subList
            for _, subData in ipairs(data.subList) do
                local stateInfo = self:getStateInfo(subData)
                if stateInfo.showRed ~= nil and stateInfo.showRed == true then
                    -- 红点状态的加入list
                    self.m_showRedlist[subData.id] = subData
                end
            end
        end
    end
    if next(self.m_showRedlist) ~= nil then
        -- list不空 就只检测list里的就可以了
        self:stopCheckRedAllSchedule()
        self:startCheckRedListSchedule()
    end

    self:showRed()
end

function OverviewController:checkRedPointList(dt)
    for id, subData in pairs(self.m_showRedlist) do
        local stateInfo = self:getStateInfo(subData)
        if stateInfo.showRed == nil or stateInfo.showRed == false then
            -- 红点变化了 就移除
            self.m_showRedlist[id] = nil
        end
    end

    if next(self.m_showRedlist) == nil then
        -- list空了 再检测所有
        self:stopCheckRedListSchedule()
        self:startCheckRedAllSchedule()
    end 
    self:showRed()
end

function OverviewController:startCheckRedAllSchedule()
    self:checkRedPointAll(0)
    if not self.m_redAllSchedule then
        local function checkRedPointAll(dt) self:checkRedPointAll(dt) end 
        self.m_redAllSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkRedPointAll, 5, false)
    end
end

function OverviewController:stopCheckRedAllSchedule()
    if self.m_redAllSchedule then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_redAllSchedule)
        self.m_redAllSchedule = nil
    end
end

function OverviewController:startCheckRedListSchedule()
    self:checkRedPointList(0)
    if not self.m_redListSchedule then
        local function checkRedPointList(dt) self:checkRedPointList(dt) end 
        self.m_redListSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(checkRedPointList, 5, false)
    end
end

function OverviewController:stopCheckRedListSchedule()
    if self.m_redListSchedule then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_redListSchedule)
        self.m_redListSchedule = nil
    end
end

function OverviewController:onCheckAllRed()
    self:startCheckRedAllSchedule()
    self:stopCheckRedListSchedule()
end


return OverviewController