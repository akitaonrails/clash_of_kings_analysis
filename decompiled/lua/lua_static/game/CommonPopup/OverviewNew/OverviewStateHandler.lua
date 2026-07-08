local OverviewTypeDefine = require("game.CommonPopup.OverviewNew.OverviewTypeDefine")
local OverviewStateHandler = {}


local function getServerData(data)
    local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()
    local data = OverviewController:getServerData(data.type, data.subType)
    if data then
        return data
    end
    return nil
end

local function getQueueStateInfo(queueInfo, type)
    local t = {}
    if not queueInfo then
        return t
    end
    local curTime = getWorldTime()
    local totalTime = queueInfo:getProperty("totalTime")	
    local endTime = queueInfo:getProperty("endTime")
    local finishTime = queueInfo:getProperty("finishTime") --任务结束时间

    t.itemId = queueInfo:getProperty("itemId")

    if endTime ~= 0 and endTime <= curTime then
        t.state = OverviewTypeDefine.State.Lock -- 未解锁
    elseif endTime == 0 or endTime > curTime then			
        local leftTime = finishTime - curTime
        if leftTime <= 0 then
            t.showRed = true
            t.state = OverviewTypeDefine.State.Idle -- 空闲
            if not GlobalDataCtr.checkIsGreenServer() and 
                    ((endTime ~= 0 and type == OverviewTypeDefine.Type.Building) or 
                    (endTime ~= 0 and type == OverviewTypeDefine.Type.Science)) then
                t.endTime = endTime -- 建筑、 第二队列结束时间
            end
            if type == OverviewTypeDefine.Type.SoldierTrain 
                or type == OverviewTypeDefine.Type.Fort then
                t.state = OverviewTypeDefine.State.Complete -- 已完成
            end
        else				
            t.state = OverviewTypeDefine.State.Doing -- 进行中
            t.finishTime = finishTime
            t.totalTime = totalTime

            if queueInfo:call("isDefendMarch") then -- 驻防中
                t.finishTime = -1
            end
        end						
    end
    return t
end

local function handleCommonQueueId(data)
    local qid = data.subType -- subType 队列id
    local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}
    local queueInfo = allQueuesInfos[qid]
    if queueInfo then
        return getQueueStateInfo(queueInfo, data.type)
    end
    return {state = OverviewTypeDefine.State.Lock, finishTime = -1, totalTime = -1}
end

local function handleCommonQueueType(data)
    local qid = QueueController:call("getMinTimeQidByType", data.subType) -- subType 队列类型 
    if qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}
        local queueInfo = allQueuesInfos[qid]
        if queueInfo then
            return getQueueStateInfo(queueInfo, data.type)
        else 
            return {state = OverviewTypeDefine.State.Lock, finishTime = -1, totalTime = -1}
        end
    end

    local stateInfo = {}
    stateInfo.state = OverviewTypeDefine.State.Idle
    stateInfo.finishTime = 0
    stateInfo.showRed = true

    return stateInfo
end

local function handleScience(data)
    if not string.isNilOrEmpty(data.unlockLv) then
        local mainCityLv = FunBuildController:call("getMainCityLv")
        local needLv = tonumber(data.unlockLv)
        if needLv > mainCityLv then
            return {state = OverviewTypeDefine.State.Lock, finishTime = -1, totalTime = -1}
        end
    end

    if data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_1ST or data.subType == OverviewTypeDefine.ScienceQueue.SCIENCE_QUEUE_2ND then
        return handleCommonQueueId(data)
    end
    return handleCommonQueueType(data)    
end

local function canDonateToAnyScience()
    local scienceMap = ScienceController:call("getInstance"):getProperty("allianceScienceMap")
    local totalPoint = ScienceController:call("getInstance"):call("getTotalAllScPoints")
    for _, info in pairs(scienceMap) do
        local curLevel = info:getProperty("level")
        local maxLevel = info:getProperty("maxLv")
        local currentPro = info:getProperty("currentPro")
        local needPro = info:getProperty("needPro")
        local curStar = info:getProperty("curStar")
        local sumStars = info:getProperty("sumStars")
        local lockPoints = info:getProperty("lockPoints")
        if (curLevel < maxLevel or currentPro < needPro or curStar < sumStars) and totalPoint >= lockPoints then
            return true
        end
    end
    return false
end

local function handleNewAllianceDonate(data, t)
    local serverData = getServerData(data)
    if not serverData then return end

    local remainNum = serverData.params.remainNum
    local nextRecoverTime = serverData.params.nextRecoverTime
    local canStudy = canDonateToAnyScience()

    if canStudy and tonumber(remainNum) > 0 then
        t.state = OverviewTypeDefine.State.Idle
        t.showRed = true
    elseif canStudy and tonumber(remainNum) <= 0 then
        local now = getTimeStamp()
        if now > tonumber(nextRecoverTime) / 1000 then
            serverData.params.remainNum = "1"
            t.state = OverviewTypeDefine.State.Idle
        else
            local recoverConfigTime = tonumber(serverData.params.recoverConfigTime) / 1000
            t.state = OverviewTypeDefine.State.Doing
            t.totalTime = recoverConfigTime
            local disTime = getWorldTime() - getTimeStamp()
            t.finishTime = tonumber(nextRecoverTime) / 1000 + disTime
        end
    else
        t.state = OverviewTypeDefine.State.Complete
    end
end

local function handleOldAllianceDonate(allianceInfo, t)
    local donateAvailable = allianceInfo:getProperty("donateAvailable")
    if donateAvailable == 0 then
        t.state = OverviewTypeDefine.State.Doing
        t.finishTime = allianceInfo:getProperty("donateCDTime")
    elseif canDonateToAnyScience() then
        t.state = OverviewTypeDefine.State.Idle
        t.showRed = true
    else
        t.state = OverviewTypeDefine.State.Complete
    end
end

local function handleAlliance(data)
    local t = {}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local isInAlliance = playerInfo:call("isInAlliance")  
    local curWorldTime1 = getWorldTime() 
    local curWorldTime2 = WorldController:call("getInstance"):call("getTime")

    if isInAlliance then
        if data.subType == OverviewTypeDefine.AllianceType.AllianceTreasure then
            local serverData = getServerData(data)
            if serverData then 
                -- 离开联盟24小时内不能挖掘 
                local timeInterval = serverData.params.timeInterval
                local leftAllianceTime = serverData.params.leftAllianceTime
                local minJoinTime = serverData.params.minJoinTime
                local joinAllianceTime = serverData.params.joinAllianceTime
                if timeInterval and leftAllianceTime then
                    timeInterval = tonumber(timeInterval)
                    leftAllianceTime = tonumber(leftAllianceTime)
                    if leftAllianceTime / 1000 + timeInterval > curWorldTime2 / 1000 then
                        t.state = OverviewTypeDefine.State.Lock
                        return t
                    end
                end
                -- 怀旧服加入24小时内不能挖掘
                if minJoinTime and joinAllianceTime then
                    minJoinTime = tonumber(minJoinTime)
                    joinAllianceTime = tonumber(joinAllianceTime)
                    if joinAllianceTime / 1000 + minJoinTime > curWorldTime2 / 1000 then
                        t.state = OverviewTypeDefine.State.Lock
                        return t
                    end
                end
            end

            local allianceCtr = AllianceDailyController:call("getInstance")
            local m_sendCount = allianceCtr:getProperty("m_sendCount")
            local limit = allianceCtr:getProperty("conditionPublishLevel")
            local mainCityLv = FunBuildController:call("getMainCityLv")
            local freequeue = allianceCtr:getProperty("freequeue_c")
            local freeEndTime = allianceCtr:getProperty("freequeuetime_c")
            local totalTime =  allianceCtr:getProperty("freequeueTotalTime")

            if mainCityLv >= limit and limit ~= -1 then
                if m_sendCount > 0 then --可以挖掘
                    if freequeue ~= 0 then
                        t.showRed = true
                        t.state = OverviewTypeDefine.State.Idle
                    else -- 挖掘中
                        t.totalTime = totalTime / 1000
                        t.finishTime = freeEndTime / 1000 + curWorldTime1 - curWorldTime2 / 1000
                        t.state = OverviewTypeDefine.State.Doing 
                    end
                else
                    t.cancelJump = true
                    t.state = OverviewTypeDefine.State.Complete
                end
            else
                t.state = OverviewTypeDefine.State.Lock
                t.finishTime = -1
            end
        elseif data.subType == OverviewTypeDefine.AllianceType.AllianceDonate then
            local allianceInfo = playerInfo:getProperty("allianceInfo")
            local joinTime = allianceInfo:getProperty("joinTime")
            local isfirstJoin = playerInfo:getProperty("isfirstJoin")
            local k3 = GlobalData:call("shared"):getProperty("alliance_science_k3")
            if curWorldTime1 - joinTime < k3 and isfirstJoin == 0 then
                t.state = OverviewTypeDefine.State.Lock
            elseif CCCommonUtilsForLua:isFunOpenByKey("alliance_technology_donation_opt") and getServerData(data) ~= nil then
                handleNewAllianceDonate(data, t)
            else
                handleOldAllianceDonate(allianceInfo, t)
            end
        end
    else
        t.state = OverviewTypeDefine.State.Lock
    end
    return t
end

local function handleFort(data)
    local qid = QueueController:call("getMinTimeQidByType", data.subType) -- subType 队列类型 
    if qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}
        local queueInfo = allQueuesInfos[qid]
        if queueInfo then
            local stateInfo = getQueueStateInfo(queueInfo, data.type)
            return stateInfo
        else 
            return {state = OverviewTypeDefine.State.Lock, finishTime = -1, totalTime = -1}
        end
    end
    local stateInfo = {}
    stateInfo.state = OverviewTypeDefine.State.Idle
    stateInfo.finishTime = 0
    stateInfo.showRed = true
    return stateInfo
end

local function handleMonster(data)
    local t = {}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local isInAlliance = playerInfo:call("isInAlliance")  
    if isInAlliance then
        local finishTime = PortActController:call("getInstance"):getProperty("m_nextRewardTime")
        --每日攻击首领怪次数
        local remainAttackTime = CCCommonUtilsForLua:call("getBossMonsterAttackTimes")
        t.finishTime = remainAttackTime
        if remainAttackTime <= 0 then
            t.cancelJump = true
            t.state = OverviewTypeDefine.State.Complete
        else 
            t.cancelJump = false
            t.state = OverviewTypeDefine.State.Idle
            t.showRed = true
        end
    else 
        t.state =  OverviewTypeDefine.State.Lock
    end

    return t
end

local function handlePier(data)
    local t = {}
    local now = getTimeStamp()
    local finishTime = PortActController:call("getInstance"):getProperty("m_nextRewardTime")
    local curWorldTime = getWorldTime()
	local disTime = curWorldTime - now
    if finishTime <= now then
        --装卸货物完成
        t.state = OverviewTypeDefine.State.Complete
        t.showRed = true
    elseif finishTime > now then
        --装卸货物中
        finishTime = finishTime + disTime
        t.state = OverviewTypeDefine.State.Doing
        t.finishTime = finishTime
        t.totalTime = 5 * 60
    end
    return t
end

local function handleTroop(data)
    local OverviewController = require("game.CommonPopup.OverviewNew.OverviewController").getInstance()
    local curTime = WorldController:call("getInstance"):call("getTime")
    local march = WorldController:call("getInstance"):getProperty("m_marchInfo")
    local function getTroopStateInfo()
        local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}
        for qid, info in pairs(allQueuesInfos) do
            local uuid = info:getProperty("uuid")
            local marchInfo = march[uuid] 
            local fTime = info:getProperty("finishTime")
            local isMarch = info:call("isWorldMarch")
            if fTime >= curTime + 1000 and isMarch then
                if not WorldController:call("getInstance"):call("MarchIsHeiqishi", uuid) and not OverviewController:isInTroopList(uuid) then
                    OverviewController:addToTroopList(uuid)
                    local disTime = getWorldTime() - getTimeStamp()
                    local stateInfo = getQueueStateInfo(info, data.type)
                    local key = info:getProperty("key")
                    if stateInfo.finishTime > 0 then
                        stateInfo.finishTime = stateInfo.finishTime / 1000
                        local startTime = info:getProperty("startTime") / 1000
                        stateInfo.totalTime = stateInfo.finishTime - startTime
                        stateInfo.finishTime = stateInfo.finishTime + disTime    
                    end
                    stateInfo.marchUuid = uuid
                    stateInfo.key = key
                    stateInfo.qid = qid
                    if stateInfo.state == OverviewTypeDefine.State.Idle then
                        stateInfo.cancelJump = true
                    end
                    if marchInfo then
                        stateInfo.endPointIndex = marchInfo:getProperty("endPointIndex")
                        local heroInfo = marchInfo:call("getPlayerHeroInfo")
                        if heroInfo then
                            local heroId = heroInfo:getProperty("generalId")
                            local skinId = heroInfo:getProperty("marchSkinId")
                            local heroHead = CCCommonUtilsForLua:getPropById(heroId, "pic")
                            if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng") and not string.isNilOrEmpty(skinId) then
                                heroHead = heroHead.."_"..skinId
                            end
                            heroHead = heroHead..".png"
                            stateInfo.icon = heroHead
                        end
                    end

                    return stateInfo
                end
            end
        end
        return {state = OverviewTypeDefine.State.Idle, cancelJump = true}
    end

    local t = {}
    local param = data.param1 -- 解锁条件
    if param == nil then -- 没有解锁条件
        return getTroopStateInfo()
    end

    local arr = string.split(param, "|")
    -- 判断vip
    if arr[1] and arr[1] == "vip" then
        if arr[2] then
            local effect = tonumber(arr[2])
            local effectMap = GlobalData:call("shared"):getProperty("vipEffectMap") 
            local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
            local vipEndTime = playerInfo:getProperty("vipEndTime")

            local effectValue = CCCommonUtilsForLua:call("getVipEffectValueByNum", effect)
            if effectValue > 0 then
                return getTroopStateInfo()
            else 
                t.state = OverviewTypeDefine.State.Lock
            end 
        end
    end 
    
    -- 判断科技
    if arr[1] and arr[1] == "science" then
        if arr[2] then
            local scienceId = tonumber(arr[2])
            local scienceInfo = ScienceController:call("getInstance"):call("getScienceItemInfo", scienceId)
            if scienceInfo then
                local curLevel = scienceInfo:getProperty("scienceLv")
                local maxLevel = scienceInfo:getProperty("scienceMaxLv")
                if curLevel >= maxLevel then
                    return getTroopStateInfo()
                else 
                    t.state = OverviewTypeDefine.State.Lock
                end
            end 
        end
    end

    -- 判断礼包购买
    if arr[1] and arr[1] == "gift" then
        if arr[2] then
            local giftId = arr[2]
            local giftData = LiBaoController.getInstance():getGoldExchangeItemById(giftId)
            if table.isNilOrEmpty(giftData) then
                return getTroopStateInfo()
            else
                t.state = OverviewTypeDefine.State.Lock
            end
        end
    end
    return t
end

local function handleNewNavigation(data)
    local t = {}
    local now = getTimeStamp()
    local curWorldTime = getWorldTime()
	local disTime = curWorldTime - now
    if data.subType == 0 then 
        return handlePier(data)
    else 
        local NewNavigationCtl = require('game.NewNavigation.NewNavigationCtl'):getInstance()
        local data = NewNavigationCtl:getShipDataByType(data.subType)
        if data and data.ship then
            local endTime = tonumber(data.ship.endTime) / 1000
            if tonumber(data.ship.state) == 0 then
                t.state = OverviewTypeDefine.State.Lock
            elseif tonumber(data.ship.state) == 1 then
                t.showRed = true
                t.state = OverviewTypeDefine.State.Idle
            elseif tonumber(data.ship.state) == 2 then
                t.state = OverviewTypeDefine.State.Doing
                t.finishTime = endTime + disTime
                t.totalTime = tonumber(data.costTime)
            else
                t.showRed = true
                t.state = OverviewTypeDefine.State.Complete
            end
        end
    end
    return t
end

local function handleTheHeavens(data)
    local t = {}
    local now = getTimeStamp()
    local curWorldTime = getWorldTime()
	local disTime = curWorldTime - now
    local ctl = require("game.TheHeavens.TheHeavensController").getInstance()
    local data = ctl:getExploreSomeData()
    if next(data) ~= nil and data.endTime then
        if data.endTime == 0 or data.state == 0 then
            t.state = OverviewTypeDefine.State.Idle
            t.showRed = true
        elseif data.endTime ~= 0 and now < data.endTime / 1000 then
            t.state = OverviewTypeDefine.State.Doing
            t.finishTime = data.endTime / 1000 + disTime
            t.totalTime = data.totalTime * 60
        elseif data.endTime ~= 0 and now >= data.endTime / 1000 then
            t.state = OverviewTypeDefine.State.Complete
            t.showRed = true
        end
    end
    return t
end

local function handleHospital(data)
    local t = {}
    local treatList = GlobalData:call("shared"):getProperty("treatList")
    local treateMax = ArmyController:call("getInstance"):call("getMaxNumByType",2)
    local limit = ArmyController:call('getInstance'):call("getHospitalLimit")
    local total = treateMax + limit
    local currentNum = 0
    for k, treatInfo in pairs(treatList) do
        if treatInfo then
            local dead = treatInfo:getProperty("dead")
            currentNum = currentNum + dead
        end
    end

    local qid = QueueController:call("getMinTimeQidByType", data.subType) -- subType 队列类型 
    if qid ~= QID_MAX then
        local allQueuesInfos = GlobalData:call("shared"):getProperty("allQueuesInfo") or {}
        local queueInfo = allQueuesInfos[qid]
        if queueInfo then
            local stateInfo = getQueueStateInfo(queueInfo, data.type)
            if stateInfo.state == OverviewTypeDefine.State.Idle then
                if currentNum == 0 then
                    stateInfo.cancelJump = true
                    stateInfo.state = OverviewTypeDefine.State.Complete
                else 
                    stateInfo.showRed = true
                end
            end
            return stateInfo
        end
    else 
        if currentNum == 0 then
            t.state = OverviewTypeDefine.State.Complete
            t.cancelJump = true
            t.showRed = false
            t.cancelDuihao = true
        else 
            t.state = OverviewTypeDefine.State.Idle
            t.showRed = true
        end
    end
    return t
end 

local function handleArkhamFactory(data)
    local t = {}
    local serverData = getServerData(data)
    if not serverData then
        return t
    end

    local curResNum = serverData.curValue
    local maxResNum = serverData.maxValue
    if curResNum == nil or maxResNum == nil then
        return t
    end
    t.state = OverviewTypeDefine.State.Doing
    t.curValue = tonumber(curResNum)
    t.maxValue = tonumber(maxResNum)

    if t.curValue >= t.maxValue and t.curValue ~= 0 then
        t.showRed = true
    end

    return t
end

local function handleTournament(data)
    local t = {}
    local serverData = getServerData(data)
    if not serverData then
        return t
    end

    local curFight = serverData.curValue
    local maxFight = serverData.maxValue
    if curFight == nil or maxFight == nil then
        return t
    end
 
    local process = serverData.params.process -- 角斗场状态: 0休息 1匹配 2准备 3竞技 4结算
    if process ~= nil then
        process = tonumber(process)
        if process == 3 then
            t.curFight = maxFight - curFight
            t.maxFight = maxFight
            if curFight < maxFight then
                t.state = OverviewTypeDefine.State.Idle
                t.showRed = true
            else 
                t.state = OverviewTypeDefine.State.Doing
            end
        else 
            t.state = OverviewTypeDefine.State.Complete
            t.cancelJump = true
            t.cancelDuihao = true
        end
    end
    return t
end

local function handleAlchemyWorkShop(data)
    local t = {}
    local serverData = getServerData(data)
    if not serverData then
        t.state = OverviewTypeDefine.State.Lock
        return t
    end

    local finishTime = serverData.finishTime
    local startTime = serverData.startTime

    if finishTime == nil or startTime == nil then
        return t
    end

    local now = getTimeStamp()
    local disTime = getWorldTime() - now
    finishTime = tonumber(finishTime) / 1000
    startTime = tonumber(startTime) / 1000
    if now > startTime and now < finishTime then
        t.state = OverviewTypeDefine.State.Doing
        t.finishTime = finishTime + disTime
        t.totalTime = finishTime - startTime
    elseif startTime == 0 or finishTime == 0 then
        t.state = OverviewTypeDefine.State.Idle
        t.showRed = true
    elseif now >= finishTime then
        t.state = OverviewTypeDefine.State.Complete
        t.showRed = true
    end
    return t
end

local function handleNCPetConTract(data)
    local t = {}
    local serverData = getServerData(data)
    if not serverData then
        return {state = OverviewTypeDefine.State.Lock}
    end

    local finishTime = serverData.finishTime
    local startTime = serverData.startTime
    local isLock = nil
    if serverData.params and serverData.params.isLock then
        isLock = serverData.params.isLock
    end
    if isLock and tonumber(isLock) == 0 then
        return {state = OverviewTypeDefine.State.Lock}
    end

    if finishTime == nil or startTime == nil then
        return {state = OverviewTypeDefine.State.Lock}
    end

    local now = getTimeStamp()
    local disTime = getWorldTime() - now
    finishTime = tonumber(finishTime) / 1000
    startTime = tonumber(startTime) / 1000

    if now > startTime and now < finishTime then
        t.state = OverviewTypeDefine.State.Doing
        t.finishTime = finishTime + disTime
        t.totalTime = finishTime - startTime
    elseif startTime == 0 or finishTime == 0 then
        t.state = OverviewTypeDefine.State.Idle
        t.showRed = true
    elseif now >= finishTime then
        t.state = OverviewTypeDefine.State.Complete
        t.showRed = true
    end
    return t
end

OverviewStateHandler._stateHandler = {
    [OverviewTypeDefine.Type.Building] = handleCommonQueueId,
    [OverviewTypeDefine.Type.SoldierTrain] = handleCommonQueueType,
    [OverviewTypeDefine.Type.Science] = handleScience,
    [OverviewTypeDefine.Type.ArkhamFactory] = handleArkhamFactory,
    [OverviewTypeDefine.Type.Troop] = handleTroop,
    [OverviewTypeDefine.Type.NewNavigation] = handleNewNavigation,
    [OverviewTypeDefine.Type.TheHeavens] = handleTheHeavens,
    [OverviewTypeDefine.Type.Tournament] = handleTournament,
    [OverviewTypeDefine.Type.NCPetConTract] = handleNCPetConTract,
    [OverviewTypeDefine.Type.Alliance] = handleAlliance,
    [OverviewTypeDefine.Type.AlchemyWorkShop] = handleAlchemyWorkShop,
    [OverviewTypeDefine.Type.Pier] = handlePier,
    [OverviewTypeDefine.Type.Fort] = handleFort,
    [OverviewTypeDefine.Type.Monster] = handleMonster,
    [OverviewTypeDefine.Type.Hospital] = handleHospital,
}


return OverviewStateHandler