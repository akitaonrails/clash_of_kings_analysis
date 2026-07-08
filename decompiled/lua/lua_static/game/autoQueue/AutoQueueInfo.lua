local AutoQueueInfo = class("AutoQueueInfo")

local AutoQueueState = 
{
    --未定义
    Idle = 0,
    --空闲中
    Free = 1,
    --行军中
    March = 2,
    --战斗胜利
    Win = 3,
    --体力恢复中
    Recover = 4,
    --等待空闲队列
    WaitQueue = 5,
    --停止(包括战斗失败 没兵 没英雄 没阵法 龙出征 没有目标)
    FailStop = 6,
    ArmyStop = 7,
    HeroStop = 8,
    ArmaStop = 9,
    DragStop = 10, --出征
    RecaStop = 11,
    NoTarget = 12, 
    UnKnowStop = 13, --未处理错误 停止
}

function AutoQueueInfo:ctor(autoQueue)
    self.autoQueue = autoQueue
    self.uuid = ""
    self.state = AutoQueueState.Idle
    self.format = 0
    self.dst = {}
    self.maxCount = 0
end

function AutoQueueInfo:sync(state)
    self.state = state
end

function AutoQueueInfo:checkMarch()
    if self.state == AutoQueueState.Free and self.dst.stamina then
        local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
        if stamina < self.dst.stamina then
            self:recover()
        else
            local current = WorldController:call("getCurrentMarchCount")
            local max = WorldController:call("getMaxMarchCount")
            if current < max then
                self:autoMarch()
            else
                self:waitQueue()
            end
        end
    end
end

function AutoQueueInfo:autoMarch()
    if self.format > 0 and self.dst.index then
        local maxForceNum = 0
        if self.maxCount > 0 then
            maxForceNum = self.maxCount
        else 
            maxForceNum = TroopsController:call("getMaxSoilder", -1)
        end

        --严格执行
        local force = require("game.autoQueue.AutoQueueController").getInstance():isStrict()
        
        local numTotal = TroopsController:call("getFormatSumByIndex", self.format)
        local mode = TroopsController:call("getFormatModeByIndex", self.format)
        local method = ""
        if numTotal > maxForceNum or mode == 1 then
            method = TroopsController:call("resetFormatStrByIndex", self.format, maxForceNum)
        else
            method = TroopsController:call("getFormatStrByIndex", self.format)
        end
        local armys = {}
        local armyTotal = 0
        local solts1 = splitString(method, "|")
        for _, data in ipairs(solts1) do
            local solts2 = splitString(data, ",")
            if #solts2 == 2 then
                local armyId = solts2[1]
                local armyNum = atoi(solts2[2])
                local armyInfo = GlobalData:call("getArmyInfoById", armyId)
                if armyInfo then
                    local free = armyInfo:getProperty("free")
                    if armyNum > free then
                        armyNum = free
                    end
                    armyTotal = armyTotal + armyNum
                    armys[armyId] = armyNum
                end
            end
        end
        --没兵可派
        if armyTotal == 0 then
            self:stop(AutoQueueState.ArmyStop)
            return
        end

        --英雄
        local generalId = ""
        local heroId = TroopsController:call("getFormatHeroIdByIndex", self.format)
        if heroId ~= "" then
            local data = HeroManager.getHeroInfoById(heroId)
            if data then
                local battle = atoi(data.battle)
                local state = tonumber(data.state) or 1
                if state == 1 and battle == 1 then
                    generalId = heroId
                else
                    if force then
                        self:stop(AutoQueueState.HeroStop)
                        return
                    end
                end
            end
        end

        --龙
        local petDragonUid = ""
        local dragonUuid = TroopsController:call("getFormatDragonUUidByIndex", self.format)
        if dragonUuid ~= "" then
            local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(dragonUuid))
            if dragonInfo then
                if dragonInfo:call("getUseFlag") == 1 then
                    if force then
                        self:stop(AutoQueueState.DragStop)
                        return
                    end
                end

                if dragonInfo:call("getInMarch") == false 
                    and dragonInfo:call("getObtain") == true
                    and dragonInfo:call("getState") == 3 then
                    petDragonUid = dragonUuid
                else
                    if force then
                        self:stop(AutoQueueState.DragStop)
                        return
                    end
                end
            end
        end
        
        --阵法
        local finalAormationId = ""
        local aormationId = TroopsController:call("getFormatAormationIdByindex", self.format)
        if aormationId ~= "" then
            local data = TacticalDepController.getInstance():getAormationData(aormationId)
            if data then
                if data.state == 1 or data.state == 2 then
                    if force then
                        self:stop(AutoQueueState.ArmaStop)
                        return
                    end
                elseif data.state == 0 then
                    finalAormationId = aormationId
                else
                    finalAormationId = ""
                end
            end
        end

        --计算marchKey
        local finalArmy = {}
        --用table.concat拼接 ..在这里效率低到发指
        local md5Table = {}
        table.insert(md5Table, self.dst.index)
        table.insert(md5Table, "1021")
        table.insert(md5Table, (MarchMethodType.MethodFieldMonster + 1) * 1000)

        for armyId, armyNum in ipairs4ScatteredT(armys) do
            local armyInfo = GlobalData:call("getArmyInfoById", armyId)
            local load = armyInfo:getProperty("load")
            local speed = armyInfo:getProperty("speed")
            table.insert(md5Table, armyId)
            table.insert(md5Table, speed)
            table.insert(md5Table, load)
            table.insert(md5Table, armyNum)
            finalArmy[armyId] = atoi(armyNum)
        end
        table.insert(md5Table, "wNSc5Mm8YwiOhAab")
    
        marchKey = table.concat(md5Table, "")
        marchKey =  c_calculateMd5(marchKey)

        local marchData = {}
        marchData.index = self.dst.index
        marchData.marchType = MarchMethodType.MethodFieldMonster
        marchData.generalId = generalId
        marchData.petDragonUid = petDragonUid
        marchData.aormationId = finalAormationId
        marchData.autoQueue = self.autoQueue
        marchData.army = finalArmy
        marchData.marchKey = marchKey
        marchData.stamina = self.dst.stamina
        self:preSubStamina(self.dst.stamina)
        self:preSubArmy(finalArmy)
        require("game.autoQueue.AutoQueueController").getInstance():autoMarch(marchData)
    end
end

function AutoQueueInfo:preSubStamina(stamina)
    local currentStamine = WorldController:call("getInstance"):getProperty("currentStamine")
    currentStamine = currentStamine - stamina
    WorldController:call("getInstance"):setProperty("currentStamine", currentStamine)
    CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
end

function AutoQueueInfo:preSubArmy(finalArmy)
    for armyId, armyNum in pairs(finalArmy or {}) do
        local armyInfo = GlobalData:call("getArmyInfoById", armyId)
        if armyInfo then
            local free = armyInfo:getProperty("free")
            local march = armyInfo:getProperty("march")
            free = free - armyNum
            free = free > 0 and free or 0
            march = march + armyNum
            march = march > 0 and march or 0
            armyInfo:setProperty("free", free)
            armyInfo:setProperty("march", march)
        end
    end
end

function AutoQueueInfo:reqDst()
    require("game.autoQueue.AutoQueueController").getInstance():searchDst(self.autoQueue, self.parseData)
end

function AutoQueueInfo:parseData(data)
    if data.stamina and data.lastStaminaTime then
        WorldController:call("getInstance"):setProperty("currentStamine", atoi(data.stamina))
        WorldController:call("getInstance"):setProperty("lastStamineTime", atoi(data.lastStaminaTime))
        CCSafeNotificationCenter:call("postNotification", "msg_currentStamine")
    end

    if data.dst and data.dst.index then
        self.dst.index = atoi(data.dst.index)
        self.dst.stamina = atoi(data.dst.stamina)
    else
        self:stop(AutoQueueState.NoTarget)
        return
    end

    self:checkMarch()
end

function AutoQueueInfo:open()
    self.state = AutoQueueState.Free
end

function AutoQueueInfo:close(saveState)
    if not saveState then
        self:stop(AutoQueueState.Idle)
    end
    self.maxCount = 0
end

function AutoQueueInfo:march()
    self.state = AutoQueueState.March
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:marchWin()
    self.state = AutoQueueState.Win
end

function AutoQueueInfo:marchFail()
    self.state = AutoQueueState.FailStop
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:retreat()
    self.state = AutoQueueState.RecaStop
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:recover()
    self.state = AutoQueueState.Recover
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:waitQueue()
    self.state = AutoQueueState.WaitQueue
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:stop(state)
    self.state = state
    self:postLog()
    CCSafeNotificationCenter:postNotification("AUTO_QUEUE_STATE")
end

function AutoQueueInfo:postLog()
    if self.state ~= AutoQueueState.Idle then
        local isStrict = require("game.autoQueue.AutoQueueController").getInstance():isStrict()
        local errorCode = ""
        if self.state == AutoQueueState.UnKnowStop then
            errorCode = self.unkonwError
        end
    end
end

function AutoQueueInfo:stopByServer(errorCode)
    --英雄冲突
    if errorCode == "681312" then
        self:stop(AutoQueueState.HeroStop)
    --龙冲突
    elseif errorCode == "169058" 
        or errorCode == "139341" then
        self:stop(AutoQueueState.DragStop)
    --阵法冲突
    elseif errorCode == "9700221" then
        self:stop(AutoQueueState.ArmaStop)
    --体力不足
    elseif errorCode == "E100047" then
        self:stop(AutoQueueState.Recover)
    --队列不足
    elseif errorCode == "140165" then
        self:stop(AutoQueueState.WaitQueue)
    --士兵不足
    elseif errorCode == "5000106" then
        self:stop(AutoQueueState.ArmyStop)
    else
        self.unkonwError = errorCode
        self:stop(AutoQueueState.UnKnowStop)
    end
end

function AutoQueueInfo:marchBack()
    if self.state == AutoQueueState.March 
        or self.state == AutoQueueState.Win then
        self.state = AutoQueueState.Free
        self:reqDst()
    end 
end

function AutoQueueInfo:otherMarchBack()
    if self.state == AutoQueueState.WaitQueue then 
        self.state = AutoQueueState.Free
        self:reqDst()
        return true
    end
end

function AutoQueueInfo:staminaChange()
    if self.state == AutoQueueState.Recover and self.dst.stamina then
        local stamina = WorldController:call("getInstance"):getProperty("currentStamine")
        if stamina >= self.dst.stamina then 
            self.state = AutoQueueState.Free
            self:reqDst()
            return true
        end
    end
end

function AutoQueueInfo:isStop()
    return self.state == AutoQueueState.FailStop
        or self.state == AutoQueueState.ArmyStop
        or self.state == AutoQueueState.ArmaStop
        or self.state == AutoQueueState.DragStop
        or self.state == AutoQueueState.HeroStop
        or self.state == AutoQueueState.NoTarget
        or self.state == AutoQueueState.UnKnowStop 
end

function AutoQueueInfo:isWork(autoQueue)
    return self.state == AutoQueueState.Free 
        or self.state == AutoQueueState.March 
        or self.state == AutoQueueState.Win 
        or self.state == AutoQueueState.Recover
        or self.state == AutoQueueState.WaitQueue
end

function AutoQueueInfo:isFree()
    return self.state == AutoQueueState.Free
end

function AutoQueueInfo:isQueueRecover(autoQueue)
    return self.state == AutoQueueState.Recover 
end

function AutoQueueInfo:getStateText()
    if self.state == AutoQueueState.Free then
        return getLang("681320")
    elseif self.state == AutoQueueState.March 
        or self.state == AutoQueueState.Win  then
        return getLang("681298")
    elseif self.state == AutoQueueState.Recover  then
        return getLang("681299")
    elseif self.state == AutoQueueState.ArmyStop then
        return getLang("681300")
    elseif self.state == AutoQueueState.FailStop then
        return getLang("681301")
    elseif self.state == AutoQueueState.HeroStop then
        return getLang("681312")
    elseif self.state == AutoQueueState.DragStop then
        return getLang("681313")
    elseif self.state == AutoQueueState.ArmaStop then
        return getLang("681314")
    elseif self.state == AutoQueueState.NoTarget then
        return getLang("681302")
    elseif self.state == AutoQueueState.WaitQueue then
        return getLang("681317")
    elseif self.state == AutoQueueState.RecaStop then
        return getLang("681316")
    elseif self.state == AutoQueueState.UnKnowStop then
        return getLang(self.unkonwError)
    else 
        return ""
    end
end

function AutoQueueInfo:purge()
    
end

return AutoQueueInfo