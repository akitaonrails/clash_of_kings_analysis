--[[ 
    死斗控制类
    2019.12.16   Awen
 ]]
local FightDeathController = class("FightDeathController")
local instance = instance or nil
local LOG = false

-------------------------------------------
-- 发起死斗
local FightDeathStartCmd = class("FightDeathStartCmd", LuaCommandBase)
function FightDeathStartCmd.req(playerName, scope, armyLevel)
	local ret = FightDeathStartCmd.new()
    ret:initWithName("deathMatch.initiate")
    ret:putParam("name", CCString:create(playerName))
    ret:putParam("armyNum", CCInteger:create(scope))
    ret:putParam("armyGrade", CCInteger:create(armyLevel))
    ret:send()
end

function FightDeathStartCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackStartFight(data)
	return true
end

----------------------------
-- 获取对决信息
local FightDeathInfoCmd = class("FightDeathInfoCmd", LuaCommandBase)
function FightDeathInfoCmd.req()
    local ret = FightDeathInfoCmd.new()
    ret:initWithName("deathMatch.data")
    ret:send()
end

function FightDeathInfoCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightInfo(data)
    return true
end

----------------------------
-- 根据uuid获取对决信息
local FightDeathGetDataCmd = class("FightDeathGetDataCmd", LuaCommandBase)
function FightDeathGetDataCmd.req(uuid)
    local ret = FightDeathGetDataCmd.new()
    ret:initWithName("deathMatch.getData")
    ret:putParam("uuid", CCString:create(uuid))
    ret:send()
end

function FightDeathGetDataCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackGetData(data)
    return true
end

----------------------------
-- 发起方：取消死斗
local FightDeathCancelCmd = class("FightDeathCancelCmd", LuaCommandBase)
function FightDeathCancelCmd.req()
    local ret = FightDeathCancelCmd.new()
    ret:initWithName("deathMatch.cancel")
    ret:send()
end

function FightDeathCancelCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightCancel(data)
    return true
end

----------------------------
-- 防守方：接受死斗
local FightDeathAcceptCmd = class("FightDeathAcceptCmd", LuaCommandBase)
function FightDeathAcceptCmd.req()
	local ret = FightDeathAcceptCmd.new()
    ret:initWithName("deathMatch.accept")
    ret:send()
end

function FightDeathAcceptCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

     FightDeathController.getInstance():ackFightAccept(data)
	return true
end

----------------------------
-- 防守方：拒绝死斗
local FightDeathRejectCmd = class("FightDeathRejectCmd", LuaCommandBase)
function FightDeathRejectCmd.req()
	local ret = FightDeathRejectCmd.new()
    ret:initWithName("deathMatch.refuse")
    ret:send()
end

function FightDeathRejectCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

     FightDeathController.getInstance():ackFightReject(data)
	return true
end

----------------------------
-- 完成准备
local FightDeathReadyCmd = class("FightDeathReadyCmd", LuaCommandBase)
function FightDeathReadyCmd.req()
    local ret = FightDeathReadyCmd.new()
    ret:initWithName("deathMatch.ready")
    ret:send()
end

function FightDeathReadyCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightReadyFinish(data)
    return true
end

----------------------------
-- 取消准备
local FightDeathCancelReadyCmd = class("FightDeathCancelReadyCmd", LuaCommandBase)
function FightDeathCancelReadyCmd.req()
    local ret = FightDeathCancelReadyCmd.new()
    ret:initWithName("deathMatch.noReady")
    ret:send()
end

function FightDeathCancelReadyCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightCancelReady(data)
    return true
end

----------------------------
-- 编辑阵容
local FightDeathEditArmyCmd = class("FightDeathEditArmyCmd", LuaCommandBase)
function FightDeathEditArmyCmd.req(data)
	local ret = FightDeathEditArmyCmd.new()
    ret:initWithName("deathMatch.edit")
    if not string.isNilOrEmpty(data.generalId) then
        ret:putParam("generalId", CCString:create(data.generalId))
    end
    if not string.isNilOrEmpty(data.petDragonUid) then
        ret:putParam("petDragonUid", CCString:create(data.petDragonUid))
    end
    if not string.isNilOrEmpty(data.aormationId) then
        ret:putParam("aormationId", CCString:create(data.aormationId))
        if isFunOpenByKey('formation_train') then
            local formationTrain = tonumber(data.aormationId)
            if formationTrain then
                ret:putParam("formationTrain",CCInteger:create(formationTrain))
            end
        end 
    end
    if not string.isNilOrEmpty(data.battleBookUuid) then
        ret:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    ret:putParam("soldiers", data.soldiers)
    ret:send()
end

function FightDeathEditArmyCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightEditArmy(data)
	return true
end

----------------------------
-- 支持
local FightDeathSupportCmd = class("FightDeathSupportCmd", LuaCommandBase)
function FightDeathSupportCmd.req(fightUuid, playerUuid)
    local ret = FightDeathSupportCmd.new()
    ret:initWithName("deathMatch.support")
    ret:putParam("uuid", CCString:create(fightUuid))
    ret:putParam("uid", CCString:create(playerUuid))
    ret:send()
end

function FightDeathSupportCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

     FightDeathController.getInstance():ackFightSupport(data, true)
    return true
end

----------------------------
-- 支持列表
local FightDeathSupportListCmd = class("FightDeathSupportListCmd", LuaCommandBase)
function FightDeathSupportListCmd.req(fightUuid)
    local ret = FightDeathSupportListCmd.new()
    ret:initWithName("deathMatch.supportList")
    ret:putParam("uuid", CCString:create(fightUuid))
    ret:send()
end

function FightDeathSupportListCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    CCSafeNotificationCenter:postNotification("FightDeathVoteListView:refresh", params)
    return true
end

----------------------------
-- 死斗列表
local FightDeathListCmd = class("FightDeathListCmd", LuaCommandBase)
function FightDeathListCmd.req(tab, page)
	local ret = FightDeathListCmd.new()
    ret:initWithName("deathMatch.dataList")
    ret:putParam("tab", CCInteger:create(atoi(tab)))
    ret:putParam("page", CCInteger:create(atoi(page)))
    ret:send()
end

function FightDeathListCmd:handleReceive(dict)
    local data, params = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    FightDeathController.getInstance():ackFightList(data)
	return true
end


---====================================================
function FightDeathController.getInstance()
    if not instance then 
        instance = FightDeathController.new() 
    end
    return instance
end

function FightDeathController:fireEventRef(key, dict)
    if key == "openStartView" then
        self:openStartView(dict:valueForKey("name"):getCString())
    elseif key == "openView" then
        if self.CurFight and self.CurFight.Time > getTimeStamp() then
            local _state = atoi(self.CurFight.State)
            if _state == 1 then     --1: 发起阶段
                self:openAcceptView()
            elseif _state == 2 or _state == 3 then --2: 准备阶段 3: 准备完成阶段
                self:openReadyView()
            end
        end
    elseif key == "setLoginInfo" then
        local data = dictToLuaTable(dict:objectForKey("deathMathLogin"))
        self:setFightInfo(data)
    end
end

function FightDeathController:initConfig(dataConfig)
    if dataConfig then
        local _item = dataConfig:objectForKey("player_battle")
        if _item then
            _item = dictToLuaTable(_item)
            if LOG then
                dump(_item, 'FightDeathController:initConfig', 10)
            end
            if not table_is_empty(_item) then
                self.k1_ArrayScope = string.split(_item.k1 or "", "|")     --k1=对决规模
                self.k2_ArrayLevel = string.split(_item.k2 or "", "|")     --k2=最高等级|最低等级|默认等级
                self.k3_ArrayCost = string.split(_item.k3 or "", "|")      --k3=支持花费金币|增加人气值
                self.k4_ArrayTransform = string.split(_item.k4 or "", "|") --k4=人气值|转换伤兵百分比|转换上限
            end
        end
    end
end

function FightDeathController:handleClickMessage(data)
    if data.key == "openFightDeathList" then
        self:openListView()
    elseif data.key == "openFightDeathReady" then
        FightDeathGetDataCmd.req(data.fuuid)
    end
end

function FightDeathController:getArrScope()
    return self.k1_ArrayScope or {100000, 200000, 500000, 1000000}
end

function FightDeathController:getArrLevel()
    return self.k2_ArrayLevel or {13, 5, 10}
end

function FightDeathController:getArrCost()
    return self.k3_ArrayCost or {100, 100}
end

function FightDeathController:getArrTransform()
    return self.k4_ArrayTransform or {1000, 1, 30}
end

function FightDeathController:isHasFightInfo()
    if self.CurFight == nil then
        self:reqFightInfo()
        return false
    end
    if #self.CurFight.Players < 2 or (table.isNilOrEmpty(self.CurFight.Players[1]) and table.isNilOrEmpty(self.CurFight.Players[2]))
        or (self.CurFight.Players[1].uid == nil and self.CurFight.Players[2].uid == nil) then
        self:reqFightInfo()
        return false
    end

    return true
end
-- ----------------------------------------------
function FightDeathController:openStartView(name)
    local view = Drequire("game.fightDeath.FightDeathStartView").create(name)
    PopupViewController:addPopupView(view)
end

function FightDeathController:openAcceptView()
    local view = Drequire("game.fightDeath.FightDeathAcceptView").create()
    PopupViewController:addPopupView(view)
end

function FightDeathController:openReadyView()
    local view = Drequire("game.fightDeath.FightDeathReadyView").create()
    PopupViewController:addPopupView(view)
end

function FightDeathController:openListView()
    if FunOpenController:isUnlock("fun_lordDuel", true) then
        local view = Drequire("game.fightDeath.FightDeathListView").create()
        PopupViewController:addPopupView(view)
    end
end

----------------------------
---发起方：请求发起对决
function FightDeathController:reqStartBattle(playerName, scope, armyLevel)
    FightDeathStartCmd.req(playerName, scope, armyLevel)
end

function FightDeathController:ackStartFight(data)
    if LOG then
        dump(data, "FightDeathController:ackStartFight", 10)
    end

    if self:setFightInfo(data) then
        self:openAcceptView()
    end
end

----------------------------
---请求对决信息
function FightDeathController:reqFightInfo()
    FightDeathInfoCmd.req()
end

function FightDeathController:ackFightInfo(data)
    if LOG then
        dump(data, "FightDeathController:ackFightInfo", 10)
    end
    if self:setFightInfo(data) then
        CCSafeNotificationCenter:postNotification("FightDeathAcceptView:refreshView")
        CCSafeNotificationCenter:postNotification("FightDeathReadyView:refreshData")
    end
end

function FightDeathController:setFightInfo(data)
    if not table_is_empty(data) then
        self.CurFight = {}
        self.CurFight.ArmyScope = data.armyNum
        self.CurFight.ArmyLevel = data.armyGrade
        self.CurFight.Time = (tonumber(data.time) or 0) / 1000
        self.CurFight.State = data.state    --(0:未发起 1: 发起阶段 2: 准备阶段 3: 准备完成阶段 4: 战斗结束阶段 5: 取消 6: 拒绝)
        self.CurFight.Uuid = data.uuid
        self.CurFight.Players = {data.attacker or {}, data.defender or {}}

        local _armyDeath = nil
        if data.defender and data.defender.uid == PlayerInfoController:getUid() then
            _armyDeath = data.defender.army
        elseif data.attacker and data.attacker.uid == PlayerInfoController:getUid() then
            _armyDeath = data.attacker.army
        elseif data.army then
            _armyDeath = data.army
        end
        if _armyDeath then
            --设置部队为死斗状态
            local armylist = GlobalData:call("shared"):getProperty("armyList")
            for _, v in pairs(armylist or {}) do
                if v then
                    v:setProperty("deadMarch", 0)
                end
            end

            for _, v in pairs(_armyDeath.soldiers or {}) do
                if armylist[v.armyId] then
                    armylist[v.armyId]:setProperty("deadMarch",  atoi(v.count))
                end
            end

            --设置英雄为死斗状态
            if _armyDeath.generalId then
                self.v_heroInfo = HeroManager.getHeroInfoById(_armyDeath.generalId)
                if self.v_heroInfo then
                    self.v_heroInfo.deadMarch = true
                end
            end

            --设置龙为死斗状态
            if _armyDeath.petDragonUid then
                self.v_dragonUuid = _armyDeath.petDragonUid
                local dragonInfo = DragonController:call("getDragonInfoByUuid", self.v_dragonUuid)
                if dragonInfo then
                    dragonInfo:call("setDeadMarch", true)
                end
            end

            --设置阵法为死斗状态
            if _armyDeath.aormationId then
                self.v_aoromationInfo = TacticalDepController.getInstance().TacticalActData[_armyDeath.aormationId]
                if self.v_aoromationInfo then
                    self.v_aoromationInfo.deadMarch = true
                end
                if isFunOpenByKey('formation_train') then
                    local bagModel = FormationTrainCtr:getInstance():getBagModel()
                    self.v_aoromationInfo = bagModel:getPageByIdx(_armyDeath.aormationId)
                    if self.v_aoromationInfo then
                        self.v_aoromationInfo.deadMarch = true
                    end
                end
            end
        end

        local st = atoi(data.state)
        if st > 0 and st < 4 then
            local enemyInfo = {
                ["uuid"] = "FightDeathController:setFightInfo",
                ["uid"] = tostring(ThroneId),
                ["arrivalTime"] = data.time,
                ["createTime"] = data.createTime,
                ["marchTime"] = atoi(data.time) - atoi(data.createTime),
                ["name"] = getLang("9900202"),--9900202=领主对决
                ["xy"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
                ["defXy"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
                ["super"] = "0",
                ["defType"] = "1",
                ["type"] = "48",
                ["pic"] = "Icon_deadfight",
            }
            local enemyDict = luaToDict(enemyInfo)
            EnemyInfoController:call("pushEnemyData", enemyDict)

            CCSafeNotificationCenter:postNotification("msg_watch_tower")
        end

        if LOG then
            dump(self.CurFight, "FightDeathController:setFightInfo", 10)
        end
        return true
    end

    return false
end

-- 
function FightDeathController:ackGetData(data)
    self.fightData = {}
    self.fightData.ArmyScope = data.armyNum
    self.fightData.ArmyLevel = data.armyGrade
    self.fightData.Time = atoi(data.time) / 1000
    self.fightData.State = data.state    --(0:未发起 1: 发起阶段 2: 准备阶段 3: 准备完成阶段 4: 战斗结束阶段 5: 取消 6: 拒绝)
    self.fightData.Uuid = data.uuid
    self.fightData.Players = {data.attacker or {}, data.defender or {}}
    self.fightData.IsSupporter = data.isSupporter

    local view = Drequire("game.fightDeath.FightDeathReadyView").create(self.fightData)
    PopupViewController:addPopupView(view)
end
----------------------------
---发起方：请求放弃邀请
function FightDeathController:reqFightCancel()
    FightDeathCancelCmd.req()
end

function FightDeathController:ackFightCancel(data)
    if LOG then
        dump(data, "FightDeathController:ackFightCancel", 10)
    end

    self:setFightCancel(data)
end

function FightDeathController:setFightCancel(data)
    if not table_is_empty(data) then
        self.CurFight = nil

        --恢复部队
        local armylist = GlobalData:call("shared"):getProperty("armyList")
        for _, v in pairs(armylist or {}) do
            if v then
                v:setProperty("deadMarch", 0)
            end
        end
        --恢复英雄
        if self.v_heroInfo then
            self.v_heroInfo.deadMarch = nil
        end
        --恢复龙
        if self.v_dragonUuid then
            local dragonInfo = DragonController:call("getDragonInfoByUuid", self.v_dragonUuid)
            if dragonInfo then
                dragonInfo:call("setDeadMarch", false)
            end
        end
        --恢复阵法
        if self.v_aoromationInfo then
            self.v_aoromationInfo.deadMarch = nil
        end

        local time = tostring(getWorldTime())
        local enemyInfo = {
            ["uuid"] = "FightDeathController:setFightInfo",
            ["uid"] = tostring(ThroneId),
            ["arrivalTime"] = time,
            ["createTime"] = time,
            ["name"] = getLang("9900202"),--9900202=领主对决
            ["xy"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
            ["defXy"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
            ["super"] = "0",
            ["defType"] = "1",
            ["type"] = "48",
            ["pic"] = "Icon_deadfight",
        }
        local enemyDict = luaToDict(enemyInfo)
        EnemyInfoController:call("pushEnemyData", enemyDict)

        CCSafeNotificationCenter:postNotification("msg_watch_tower")
    end
    if LOG then
        dump(self.CurFight, "FightDeathController:ackFightCancel", 10)
    end
end

----------------------------
---防守方：请求拒绝对决
function FightDeathController:reqFightReject()
    if self.CurFight.state == "5" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900252"))     --9900252=对方已经放弃了对决邀请！
        return
    end
    FightDeathRejectCmd.req()
end

function FightDeathController:ackFightReject(data)
    if LOG then
        dump(data, "FightDeathController:ackFightReject", 10)
    end

    self:setFightCancel(data)
end

----------------------------
---防守方：请求接受对决
function FightDeathController:reqFightAccept()
    if self.CurFight.state == "5" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900252"))     --9900252=对方已经放弃了对决邀请！
        return
    end
    FightDeathAcceptCmd.req()
end

function FightDeathController:ackFightAccept(data)
    if LOG then
        dump(data, "FightDeathController:ackFightAccept", 10)
    end

    if self:setFightInfo(data) then
        self:openReadyView()
    end
end

----------------------------
---请求准备完成
function FightDeathController:reqReadyFinish()
    FightDeathReadyCmd.req()
end

function FightDeathController:ackFightReadyFinish(data)
    if LOG then
        dump(data, "FightDeathController:ackFightReadyFinish", 10)
    end

    self.CurFight.State = data.state
    for _, v in pairs(self.CurFight.Players or {}) do
        if v.uid == PlayerInfoController:getUid() then
            v.isReady = data.isReady
            break
        end
    end
    CCSafeNotificationCenter:postNotification("FightDeathReadyView:refreshData")
end

----------------------------
---请求取消准备
function FightDeathController:reqCancelReady()
    FightDeathCancelReadyCmd.req()
end

function FightDeathController:ackFightCancelReady(data)

    self.CurFight.State = data.state
    for _, v in pairs(self.CurFight.Players or {}) do
        if v.uid == PlayerInfoController:getUid() then
            v.isReady = data.isReady
            break
        end
    end
    CCSafeNotificationCenter:postNotification("FightDeathReadyView:refreshData")
end

----------------------------
---请求编辑阵容
function FightDeathController:reqEditArmy(data)
    if LOG then
        dump(data, "FightDeathController:reqEditArmy", 10)
    end
    FightDeathEditArmyCmd.req(data)
end

function FightDeathController:ackFightEditArmy(data)
    if LOG then
        dump(data, "FightDeathController:ackFightEditArmy", 10)
    end

    --设置部队为死斗状态
    local armyList = GlobalData:call("shared"):getProperty("armyList")
    for k, v in pairs(armyList) do
        v:setProperty("deadMarch",  atoi(data.infoDic.soldiers[k]))
    end

    --设置英雄为死斗状态
    if self.v_heroInfo then
        self.v_heroInfo.deadMarch = nil
    end
    if data.infoDic.generalId then
        self.v_heroInfo = HeroManager.getHeroInfoById(data.infoDic.generalId)
        if self.v_heroInfo then
            self.v_heroInfo.deadMarch = true
        end
    end

    --设置龙为死斗状态
    if self.v_dragonUuid then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.v_dragonUuid)
        if dragonInfo then
            dragonInfo:call("setDeadMarch", false)
        end
    end
    if data.infoDic.petDragonUid then
        self.v_dragonUuid = data.infoDic.petDragonUid
        local dragonInfo = DragonController:call("getDragonInfoByUuid", self.v_dragonUuid)
        if dragonInfo then
            dragonInfo:call("setDeadMarch", true)
        end
    end

    --设置阵法为死斗状态
    if self.v_aoromationInfo then
        self.v_aoromationInfo.deadMarch = nil
    end
    if data.infoDic.aormationId then
        self.v_aoromationInfo = TacticalDepController.getInstance().TacticalActData[data.infoDic.aormationId]
        if self.v_aoromationInfo then
            self.v_aoromationInfo.deadMarch = true
        end
        if isFunOpenByKey('formation_train') then
            local bagModel = FormationTrainCtr:getInstance():getBagModel()
            self.v_aoromationInfo = bagModel:getPageByIdx(data.infoDic.aormationId)
            if self.v_aoromationInfo then
                self.v_aoromationInfo.deadMarch = true
            end
        end
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("115894")) --115894=保存成功

    PopupViewController:call("goBackPopupView")
    self:openReadyView()
end

----------------------------
---请求支持
function FightDeathController:reqSupport(fightUuid, playerUuid)
    FightDeathSupportCmd.req(fightUuid, playerUuid)
end

function FightDeathController:ackFightSupport(data, isHint)
    if LOG then
        dump(data, "FightDeathController:ackFightSupport", 10)
    end

    if self.CurFight and self.CurFight.Uuid == data.uuid then
        self.CurFight.state = data.state
        self.CurFight.IsSupporter = data.isSupporter
        self.CurFight.Players[1].popularity = data.attPopular
        self.CurFight.Players[2].popularity = data.defPopular
    end

    local _isFind = false
    for _, v in pairs(self.FightList or {}) do
        for _, vv in ipairs(v or {}) do
            if vv.Uuid == data.uuid then
                vv.state = data.state
                vv.IsSupporter = data.isSupporter
                vv.Players[1].popularity = data.attPopular
                vv.Players[2].popularity = data.defPopular
                _isFind = true
                break
            end
        end
        if _isFind then
            break
        end
    end
    if self.fightData and self.fightData.Uuid == data.uuid then
        self.fightData.state = data.state
        self.fightData.IsSupporter = data.isSupporter
        self.fightData.Players[1].popularity = data.attPopular
        self.fightData.Players[2].popularity = data.defPopular
    end

    if isHint then
        -- 3200138=投票成功，感谢您的参与
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("3200138"))
    end
    CCSafeNotificationCenter:postNotification("FightDeathReadyView:refreshView")
end

----------------------------
---请求支持列表
function FightDeathController:reqSupportList(fightUuid)
    FightDeathSupportListCmd.req(fightUuid)
end
----------------------------
---获取对决列表
function FightDeathController:reqFightList(tab, isReset)
    if isReset then
        self.FightList = {}
        self.FightTabIndex = {0, 0, 0}
    end
    local _tab = tab + 1
    FightDeathListCmd.req(tab, self.FightTabIndex[_tab])
    self.FightTabIndex[_tab] = self.FightTabIndex[_tab] + 1
end

function FightDeathController:ackFightList(data)
    if LOG then
        dump(data, "FightDeathController:ackFightList", 10)
    end

    local _data = nil
    if data.currentBattle then
        _data = data.currentBattle
    elseif data.personalBattle then
        _data = data.personalBattle
    elseif data.historyBattle then
        _data = data.historyBattle
    end

    if _data then
        local _index = atoi(data.infoDic.tab) + 1
        self.FightList[_index] = self.FightList[_index] or {}
        if table.isNilOrEmpty(_data) then
            if #self.FightList[_index] == 0 then
                table.insert(self.FightList[_index], "empty")
            end
        else
            local _size = #_data
            for i, v in ipairs(_data or {}) do
                local _data = {}
                _data.ArmyScope = v.armyNum
                _data.ArmyLevel = v.armyGrade
                _data.Time = atoi(v.time) / 1000
                _data.State = v.state    --(0:未发起 1: 发起阶段 2: 准备阶段 3: 准备完成阶段 4: 战斗结束阶段 5: 取消 6: 拒绝)
                _data.Uuid = v.uuid
                _data.Result = v.result
                _data.EndTime = v.endTime
                _data.IsSupporter = v.isSupporter   --0: 未投票  1: 支持攻击方   2: 表示支持防守方
                _data.Players = {v.attacker or {}, v.defender or {}}
                if i == _size then
                    _data.Last = true
                end
                table.insert(self.FightList[_index], _data)
            end
        end
        CCSafeNotificationCenter:postNotification("FightDeathListView:refreshView")
    end
end

----------------------------
---[Push]发起对决后向防守方方推送
function FightDeathController:pushFightReceive(data)
    if LOG then
        dump(data, "FightDeathController:pushFightReceive", 10)
    end

    if self:setFightInfo(data) then
        self:openAcceptView()
    end
end

---[Push]取消对决后向防守方方推送
function FightDeathController:pushFightCancel(data)
    if LOG then
        dump(data, "FightDeathController:pushFightCancel", 10)
    end

    CCCommonUtilsForLua:call("flyHint", "", "", getLang("9900252"))     --9900252=对方已经放弃了对决邀请！
    self.CurFight.state = data.state

    self:setFightCancel(data)
end

---[Push]防守方接受向攻击方推送
function FightDeathController:pushFightAccept(data)
    if LOG then
        dump(data, "FightDeathController:pushFightAccept", 10)
    end

    CCSafeNotificationCenter:postNotification("FightDeathAcceptView:onClickBtnClose")
    if self:setFightInfo(data) then
        self:openReadyView()
    end
end

---[Push]玩家准备完成
function FightDeathController:pushFightReady(data)
    if LOG then
        dump(data, "FightDeathController:pushFightReady", 10)
    end

    if self.CurFight and self.CurFight.Uuid == data.uuid then
        self.CurFight.state = data.state
        self.CurFight.Players[1].isReady = data.attReady
        self.CurFight.Players[2].isReady = data.defReady
        self.CurFight.Time = atoi(data.time) / 1000

        if atoi(data.state) == 3 then
            local enemyInfo = {
                ["uuid"] = "FightDeathController:setFightInfo",
                ["uid"] = tostring(ThroneId),
                ["arrivalTime"] = data.time,
                ["createTime"] = data.createTime,
                ["marchTime"] = atoi(data.time) - atoi(data.createTime),
                ["name"] = getLang("9900202"),--9900202=领主对决
                ["xy"] = tostring(WorldController:call("getIndexByPoint", ccp(600, 600))),
                ["defXy"] = tostring(WorldController:call("getInstance"):call("getSelfCityIndex")),
                ["super"] = "0",
                ["defType"] = "1",
                ["type"] = "48",
                ["pic"] = "Icon_deadfight",
            }
            local enemyDict = luaToDict(enemyInfo)
            EnemyInfoController:call("pushEnemyData", enemyDict)

            CCSafeNotificationCenter:postNotification("msg_watch_tower")
        end
    end

    local _isFind = false
    for _, v in pairs(self.FightList or {}) do
        for _, vv in ipairs(v or {}) do
            if vv.Uuid == data.uuid then
                vv.Players[1].isReady = data.attReady
                vv.Players[2].isReady = data.defReady
                vv.Time = atoi(data.time) / 1000
                _isFind = true
                break
            end
        end
        if _isFind then
            break
        end
    end
    CCSafeNotificationCenter:postNotification("FightDeathReadyView:refreshView")
end

---[Push]支持人气值
function FightDeathController:pushFightSupport(data)
    if LOG then
        dump(data, "FightDeathController:pushFightSupport", 10)
    end

    self:ackFightSupport(data)
end

---[Push]发起死斗后，超时接受
function FightDeathController:pushFightOvertime(data)
    if LOG then
        dump(data, "FightDeathController:pushFightOvertime", 10)
    end

    self:setFightCancel(data)
end

---[Push]对决结束后
function FightDeathController:pushFightEnd(data)
    if LOG then
        dump(data, "FightDeathController:pushFightEnd", 10)
    end
    if data then   
        local result = atoi(data.result) --result:[0是没有战斗   1是攻击方胜  2是防守方胜]
        if result > 0 then
            local win = 0
            local attUid = data.attackUid
            local defUid = data.defenderUid
            if attUid == nil or defUid == nil then
                if self.CurFight and self.CurFight.Uuid == data.uuid and #self.CurFight.Players >= 2 then
                    attUid = self.CurFight.Players[1].uid
                    defUid = self.CurFight.Players[2].uid
                end
            end
            local isAtt, isDef = self:battlePlayer(attUid, defUid)
            if result == 1 then
                if isAtt then
                    win = 1
                elseif isDef then
                    win = 2
                end
            elseif result == 2 then
                if isAtt then
                    win = 2
                elseif isDef then
                    win = 1
                end
            end

            if win > 0 then
                local view = Drequire("game.fightDeath.FightDeathResultView").create(win)
                PopupViewController:addPopupView(view)
            end
        end
    end

    self:setFightCancel(data)
end

function FightDeathController:battlePlayer(attUid, defUid)
    local uuid = PlayerInfoController:getUid()
    local isAtt = uuid == attUid
    local isDef = uuid == defUid
    return isAtt, isDef
end

return FightDeathController