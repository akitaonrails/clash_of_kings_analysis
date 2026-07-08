-- @Author: yanwei
-- @Date: 2022-02-21 11:26:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:26:08
-- pve model
local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local DungeonModel = class('DungeonModel', BaseModel)
local TheHeavensController = require("game.TheHeavens.TheHeavensController")
local json = require("CommonLib.dkjson")
local DUNGEON_KEY_SOLDIER = 'dungeon_key_soldier'
local DUNGEON_KEY_GUIDE = 'dungeon_key_guide'
local DUNGEON_KEY_FAILNUM = 'dungeon_key_failnum'
local PveEventEffect = {
    EffectAddValue = '6731', --加定值
    EffectAddPercent = '6732', --加百分比
}

function DungeonModel:init(  )
	self.control = DungeonController:getInstance()
    self._data.group = self._data.group or {} -- 章节进度
    self.m_fightData = {} --战斗数据
	-- self._data 数据
    self.m_guideData = {} --引导数据
    -- event data
    self.m_infoEvent = {}
    self.m_failNum = 0
    self:initGuide()
end

function DungeonModel:parse( tbl )
    -- 基础信息
	self.super.parse(self, tbl)
    self._data.group = self._data.group or {} -- 章节进度
end

function DungeonModel:parseFight(tbl)
    -- 战斗结果
    local success = tbl.success
    local groupId = tbl.groupId
    local mainId = tbl.mainId
    if success == '1' then
        -- check 是否是新关卡
        local lastMainId = self._data.group[groupId]
        if not lastMainId then
            self._data.group[groupId] = mainId
            tbl.isNew = true
        else
            local isNew = self:checkNewDot(groupId, mainId)
            tbl.isNew = isNew
            if isNew then
                self._data.group[groupId] = mainId
            end
        end
    end
    local rewards = tbl.rewards
    if not table.isNilOrEmpty(rewards) then
        local rwdArr = luaToArray(rewards)  
	    local rwdInfo = RewardController:call("retReward", rwdArr)
    end
    self:mergeFightData(tbl)
end

function DungeonModel:parseInfoEvent(tbl)
    -- 触发事件
    self.m_infoEvent = tbl
end

function DungeonModel:getDungeonInfo()
    -- 获取基础信息
    return self._data
end

function DungeonModel:getChapterList(groupType)
    groupType = groupType or '1'
    -- 章节列表
    local configModel = self.control:getConfigModel()
    local ret = {}
    local groupCfg = configModel:getDungeonGroupByType(groupType)
    --check visible
    local function checkChapter(cfg)
        -- 检查章节是否显示
        -- 0：不显示
        -- 1：常驻显示
        -- 2：完成指定章节
        local visible = true
        local showtype = cfg.showtype
        local showpara = cfg.showpara
        if showtype then
            if showtype == '0' then
                visible = false
            elseif showtype == '1' then
                visible = true
            elseif showtype == '2' then
                local group = self._data.group
                local dotList = self:getDotList(showpara)
                local lastMainId = dotList[#dotList].config.id
                visible = group[showpara] == lastMainId
            end
        end
        return visible
    end
    for k,v in pairs(groupCfg) do
        local info = {config = v}
        local check = checkChapter(v)
        if check then
            table.insert(ret, info)
        end
    end
    table.sort(ret, function (a,b)
        return a.config.id < b.config.id
    end)
    -- check open
    local group = self._data.group
    local max_task = 2
    local function dealTask(unlocktype, para, groupId)
        -- 处理任务
        -- 1.完成指定章节
        -- 2.天空之境等级到达指定等级
        -- 3.指定建筑物到达指定等级
        local data = {unlocktype = unlocktype, para = para}
        data.done = false --是否完成
        if unlocktype == '1' then
            --para 章节id
            local dotList = self:getDotList(para)
            local lastMainId = dotList[#dotList].config.id
            local cfg = configModel:getDungeonGroupById(para)
            data.dialog = getLang('52441225', getLang(cfg.name))--52441225=完成{0}章开启
            data.done = group[para] == lastMainId
        elseif unlocktype == '2' then
            --para 等级
            local heavenInfo = TheHeavensController:getInstance():getInfo()
            data.level = tonumber(heavenInfo.exploreLv or 0)
            data.dialog = getLang('52441227', para)--52441227=天空之境达到{0}
            data.done = data.level >= tonumber(data.para)
        elseif unlocktype == '3' then
            -- para 建筑物id,等级
            local params = string.split(para, ';')
            if #params>=2 then
                data.buildingId = tonumber(params[1])
                data.needLevel = tonumber(params[2])
                local buildType = FunBuildController:call("getMaxLvBuildByType", data.buildingId)
                if buildType > 0 then
                    local buildInfo = FunBuildController:call("getFunbuildForLua", buildType)
                    local buildLv = buildInfo:getProperty("level")
                    data.level = buildLv
                    data.dialog = getLang('52441226', getLang(buildInfo:getProperty("name")), data.needLevel)--52441226={0}建筑达到{1}级开启
                    data.done = data.level>=data.needLevel
                end
            end
        end
        return data
    end
    for i,v in ipairs(ret) do
        local config = v.config
        v.task = {}
        v.open = true
        for j = 1, max_task do
            local unlocktype = config['unlock'..j]
            local para = config['para'..j]
            if unlocktype then
                local task = dealTask(unlocktype, para, v.config.id)
                table.insert(v.task, task)
                v.open = v.open and task.done
            end
        end
    end
    return ret
end

function DungeonModel:getChapterProgress(groupId)
    -- 获取章节进度
    local dotList = self:getDotList(groupId)
    local info = {}
    info.total = #dotList
    local now = 0
    for i = 1, #dotList do
        if(dotList[i].open == 2) then
            now = now+1
        end
    end
    info.now = now
    return info
end

function DungeonModel:getDotList(groupId)
    -- 点信息
    local configModel = self.control:getConfigModel()
    local include = configModel:getDungeonGroupCfg()[groupId].include or ''
    include = string.split(include, ';')
    local ret = {}
    local group = self._data.group
    local mainId = group[groupId]
    local idx = -1
    for i,v in ipairs(include) do
        if not string.isNilOrEmpty(v) then
            local info = {config = configModel:getDungeonMainById(v)}
            local monster_config = configModel:getDungeonMonsterById(info.config.monster)
            info.monster_config = monster_config
            info.open = 0
            if mainId == info.config.id then
                idx = i
            end
            table.insert(ret, info)
        end
    end
    -- check open
    if idx == -1 then
        ret[1].open = 1  -- 0未通过  1当前关  2已通过
    else
        local info = ret[idx+1]
        for i = 1, idx do
            ret[i].open = 2
        end
        if info then
            info.open = 1
        end
    end
    return ret
end

function DungeonModel:getDotInfo(groupId, mainId)
    -- 获取点信息
    local dotList = self:getDotList(groupId)
    for i,v in ipairs(dotList) do
        if v.config.id == mainId then
            return v
        end
    end
    return nil
end

function DungeonModel:getNextDot(groupId, mainId)
    -- 下一关
    local configModel = self.control:getConfigModel()
    local include = configModel:getDungeonGroupCfg()[groupId].include or ''
    include = string.split(include, ';')
    local idx = -1
    for i,v in ipairs(include) do
        if v == mainId then
            idx = i
            break
        end
    end
    return include[idx+1]
end

function DungeonModel:checkNewDot(groupId, mainId)
    -- 检查是否是未通关的点 通关点的下一个点
    local group = self._data.group
    local lastMainId = group[groupId]
    if not lastMainId then
        return true
    end
    local configModel = self.control:getConfigModel()
    local include = configModel:getDungeonGroupCfg()[groupId].include or ''
    include = string.split(include, ';')
    local idx = -1
    for i,v in ipairs(include) do
        if v == lastMainId then
            idx = i
        end
    end
    return include[idx+1] == mainId
end

function DungeonModel:getResultEventInfo()
    -- 最终eventInfo 可能为空
    local event_type = self.m_infoEvent.event_type
    local eventInfo = self.m_infoEvent
    if event_type == PveEventType.EventSelect then
        eventInfo = self.m_infoEvent.event_result
    end
    return eventInfo
end

function DungeonModel:getCurPower()
    -- 天空之境的战斗力
    local curPower = TheHeavensController:getInstance():getInfo().curPower or 0
    curPower = tonumber(curPower)
    return curPower
end

function DungeonModel:getThemePower()
    -- 主题活动的战力
    local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl")
    return ThemeGuideCtl:getInstance():getThemePVEPower()
end

function DungeonModel:getInfoEvent()
    return self.m_infoEvent
end

function DungeonModel:dealSelectGuideIds(guideIds, mainId)
    --处理选择的guideId  数组
    if table.isNilOrEmpty(guideIds) then
        return
    end
    local event_type = self.m_infoEvent.event_type
    if event_type ~= PveEventType.EventSelect then
        return
    end

    local configModel = self.control:getConfigModel()
    local mainCfg = configModel:getDungeonMainById(mainId)
    -- check
    local event_choice_guide = mainCfg.event_choice_guide
    event_choice_guide = string.split(event_choice_guide, '|')
    local selectTab = {}
    for i,v in ipairs(guideIds) do
        selectTab[v] = true
    end
    local choiceIdx = nil --最终生效的guideId下标
    for i,v in ipairs(event_choice_guide) do
        if selectTab[v] then
            choiceIdx = i
            break
        end
    end
    if string.isNilOrEmpty(choiceIdx) then
        return
    end
    local eventid = mainCfg.eventid
    local evtCfg = configModel:getDungeonEventById(eventid)
    if table.isNilOrEmpty(evtCfg) then
        return
    end
    local subevent = evtCfg.subevent
    if string.isNilOrEmpty(subevent) then
        return
    end
    subevent = string.split(subevent, '|')
    local evtId = subevent[choiceIdx]--最终生效的eventId
    if string.isNilOrEmpty(evtId) then
        return
    end
    evtId = string.split(evtId, ';')[1]
    self.m_infoEvent.choiceEventId = evtId --选择的eventId
    --从后端返回数据中查找
    local event_sub = self.m_infoEvent.event_sub or {}
    local eventTab = {}
    for i,v in ipairs(event_sub) do
        if v.eventid == evtId then
            self.m_infoEvent.event_result = v -- 结果
        end
    end
end

function DungeonModel:dealEventPower(power, evtInfo, subEvtId)
    --经过事件处理后的power
    local eventid = evtInfo.eventid
    if eventid == nil or eventid == '-1' then
        -- 没有触发事件
        return power
    end
    local event_type = evtInfo.event_type
    if event_type == PveEventType.EventAddPower then
        local event_effect = evtInfo.event_effect or ''
        event_effect = string.split(event_effect, ';')
        if #event_effect<2 then
            return power
        end
        local effect = event_effect[1]
        local value = tonumber(event_effect[2])
        if effect == PveEventEffect.EffectAddValue then
            power = power+value
        elseif effect == PveEventEffect.EffectAddPercent then
            power = power+power*value/100
            power = math.floor(power)
        end
    elseif event_type == PveEventType.EventSelect then
        -- 可选
        local event_sub = evtInfo.event_sub or {}
        for i,v in ipairs(event_sub) do
            if v.eventid == subEvtId then
                return self:dealEventPower(power, v, subEvtId)
            end
        end
    end
    return power
end

function DungeonModel:getThemeEventPower()
    -- 主题活动遇到事件的战力
    local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl")
    local basePower = ThemeGuideCtl:getInstance():getThemePower()
    local addPower = ThemeGuideCtl:getInstance():getThemeAddPower()
    local eventInfo = self:getResultEventInfo()
    local subEvtId = eventInfo and eventInfo.eventid or nil

    basePower = self:dealEventPower(basePower, self.m_infoEvent, subEvtId)

    return basePower+addPower
end

function DungeonModel:getDisplayPower(myType, otherType)
    -- 玩家展示战斗力
    local configModel = self.control:getConfigModel()
    local k1 = configModel:getDataConfigByKey('k1')
    local curPower = self:getCurPower()
    local cfg1 = configModel:getSoldierCfgByType(myType)
    local cfg2 = configModel:getSoldierCfgByType(otherType)
    local factor = k1[3]
    if cfg1.restraint == otherType then
        factor = k1[1]
    elseif cfg2.restraint == myType then
        factor = k1[2]
    end
    factor = tonumber(factor)
    return curPower*factor, factor
end

function DungeonModel:getSoldierList()
    -- 兵种列表
    local configModel = self.control:getConfigModel()
    local cfg = configModel:getSoldierCfg()
    local ret = {}
    for i,v in pairs(cfg) do
        table.insert(ret, v)
    end
    table.sort(ret, function (a,b)
        return a.type<b.type
    end)
    return ret
end

function DungeonModel:getCurSoldier()
    -- 当前的兵种
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = DUNGEON_KEY_SOLDIER..'_'..myUid
    local tpe = cc.UserDefault:getInstance():getStringForKey(key, "1")
    return tpe
end

function DungeonModel:setCurSoldier(tpe)
    -- 设置兵种
    tpe = tpe or '1'
    tpe = tostring((tpe))
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    local key = DUNGEON_KEY_SOLDIER..'_'..myUid
    cc.UserDefault:getInstance():setStringForKey(key, tpe)
end

function DungeonModel:calFightData(groupId, mainId)
    -- 计算战斗数据
    local configModel = self.control:getConfigModel()
    local data = {}
    self.m_fightData = data
    data.groupId = groupId
    data.mainId = mainId
    local mainCfg = configModel:getDungeonMainById(mainId)
    local monsterCfg = configModel:getDungeonMonsterById(mainCfg.monster)
    --展示战力
    local displayPower = self:getDisplayPower(self:getCurSoldier(), monsterCfg.armtype)
    -- 战力系数
    local k2 = configModel:getDataConfigByKey('k2')
    local k2_min = tonumber(k2[1])
    local k2_max = tonumber(k2[2])
    local randomK2 = math.random()*(k2_max-k2_min)+k2_min
    --最终战力
    local finalPower = displayPower*randomK2
    -- 敌方战力
    local monsterPower = tonumber(mainCfg.power or 1)
    local success = 0
    if finalPower>=monsterPower then
        success = 1
    end
    data.success = success

    local winPower = finalPower
    local failPower = monsterPower
    if success == 0 then
        winPower = monsterPower
        failPower = finalPower
    end
    --3种情况的回合数量
    local k3 = configModel:getDataConfigByKey('k3')
    local round = winPower/failPower
    if round>=2 then
        round = k3[1]
    elseif round>=1.5 and round<2 then
        round = k3[2]
    else
        round = k3[3]
    end
    round = tonumber(round)
    local hp_init = {1, 1}
    --血条系数
    local k4 = configModel:getDataConfigByKey('k4')
    k4 = tonumber(k4)
    local hp_end = {1-failPower/(winPower*k4), 0}
    if success == 0 then
        hp_end = {0, 1-failPower/(winPower*k4)}
    end
    local rounds = {}
    --掉血系数
    local k5 = configModel:getDataConfigByKey('k5')
    local k5_min = tonumber(k5[1])
    local k5_max = tonumber(k5[2])
    for i = 1, round do
        local data_round = {}
        --player
        for j = 1, 2 do
            data_round[j] = {}
            if(i == round) then
                --最终回合
                data_round[j].hp = hp_end[j]
                local lastHp = hp_init[j]
                if i>1 then
                    lastHp = rounds[i-1][j].hp
                end
                data_round[j].from = lastHp
                data_round[j].delta = lastHp-data_round[j].hp
            else
                local mult = k5_min+(k5_max-k5_min)*math.random()
                local delta = (hp_init[j]-hp_end[j])/round*(1+mult)/hp_init[j]
                local lastHp = hp_init[j]
                if i>1 then
                    lastHp = rounds[i-1][j].hp
                end
                data_round[j].from = lastHp --上一次的血量
                data_round[j].hp = lastHp-delta --剩余血量
                data_round[j].delta = delta --减少血量
            end
        end
        -- 回合胜负
        if i == round then
            data_round[1].success = success
            data_round[2].success = (success+1)%2
        elseif data_round[1].delta>data_round[2].delta then
            data_round[1].success = 0
            data_round[2].success = 1
        else
            data_round[1].success = 1
            data_round[2].success = 0
        end
        table.insert(rounds, data_round)
    end
    data.hp_init = hp_init --初始血量
    data.hp_end = hp_end --最终血量
    data.rounds = rounds --每回合的剩余值
    data.round = round -- 回合数

    return self.m_fightData
end

function DungeonModel:calThemeFightData(groupId, mainId)
    -- 计算战斗数据
    local configModel = self.control:getConfigModel()
    local data = {}
    self.m_fightData = data
    data.groupId = groupId
    data.mainId = mainId
    local mainCfg = configModel:getDungeonMainById(mainId)
    local monsterCfg = configModel:getDungeonMonsterById(mainCfg.monster)
    --展示战力
    local displayPower = self:getThemeEventPower()
    -- 战力系数
    local k2 = configModel:getDataConfigByKey('k2')
    local k2_min = tonumber(k2[1])
    local k2_max = tonumber(k2[2])
    local randomK2 = math.random()*(k2_max-k2_min)+k2_min
    --最终战力
    local finalPower = displayPower*randomK2
    -- 敌方战力
    local monsterPower = tonumber(mainCfg.power or 1)
    local success = 0
    if finalPower>=monsterPower then
        success = 1
    end
    -- check jump 必胜
    local resultEvent = self:getResultEventInfo()
    if resultEvent and resultEvent.event_type==PveEventType.EventJump then
        success = 1
    end
    data.success = success

    local winPower = finalPower
    local failPower = monsterPower
    if success == 0 then
        winPower = monsterPower
        failPower = finalPower
    end
    --3种情况的回合数量
    local k3 = configModel:getDataConfigByKey('k3')
    local round = winPower/failPower
    if round>=2 then
        round = k3[1]
    elseif round>=1.5 and round<2 then
        round = k3[2]
    else
        round = k3[3]
    end
    round = tonumber(round)
    local hp_init = {1, 1}
    --血条系数
    local k4 = configModel:getDataConfigByKey('k4')
    k4 = tonumber(k4)
    -- 最终剩余血量
    local hp_end = {1-failPower/(winPower*k4), 0}
    if success == 0 then
        hp_end = {0, 1-failPower/(winPower*k4)}
    end
    local rounds = {}
    --掉血系数
    local k5 = configModel:getDataConfigByKey('k5')
    local k5_min = tonumber(k5[1])
    local k5_max = tonumber(k5[2])
    for i = 1, round do
        local data_round = {}
        --player
        for j = 1, 2 do
            data_round[j] = {} -- 1己方 2地方
            if(i == round) then
                --最终回合
                data_round[j].hp = hp_end[j]
                local lastHp = hp_init[j]
                if i>1 then
                    lastHp = rounds[i-1][j].hp
                end
                data_round[j].from = lastHp
                data_round[j].delta = lastHp-data_round[j].hp
            else
                local mult = k5_min+(k5_max-k5_min)*math.random()
                local delta = (hp_init[j]-hp_end[j])/round*(1+mult)/hp_init[j]
                local lastHp = hp_init[j]
                if i>1 then
                    lastHp = rounds[i-1][j].hp
                end
                data_round[j].from = lastHp --上一次的血量
                data_round[j].hp = lastHp-delta --剩余血量
                data_round[j].delta = delta --减少血量
            end
        end
        -- 回合胜负
        if i == round then
            data_round[1].success = success
            data_round[2].success = (success+1)%2
        elseif data_round[1].delta>data_round[2].delta then
            data_round[1].success = 0
            data_round[2].success = 1
        else
            data_round[1].success = 1
            data_round[2].success = 0
        end
        table.insert(rounds, data_round)
    end
    data.hp_init = hp_init --初始血量
    data.hp_end = hp_end --最终血量
    data.rounds = rounds --每回合的剩余值
    data.round = round -- 回合数

    return self.m_fightData
end

function DungeonModel:getFightData()
    -- 战斗数据
    return self.m_fightData
end

function DungeonModel:mergeFightData(tbl)
    -- 校验服务端战斗结果
    if self.m_fightData then
        self.m_fightData.success = tonumber(tbl.success)
        self.m_fightData.result = tbl
    end
end

function DungeonModel:initGuide()
    -- 初始化引导
    local str = cc.UserDefault:getInstance():getStringForKey(DUNGEON_KEY_GUIDE, "{}")
    local tbl = json.decode(str) or {}
    self.m_guideData = tbl
    
    local num = cc.UserDefault:getInstance():getStringForKey(DUNGEON_KEY_FAILNUM, "0")
    self.m_failNum = tonumber(num)
end

function DungeonModel:addFailNum()
    self.m_failNum = self.m_failNum+1
    cc.UserDefault:getInstance():setStringForKey(DUNGEON_KEY_FAILNUM, tostring(self.m_failNum))
end

function DungeonModel:canShowJuqingFail(strGuideIds)
    local guideIds = string.split(strGuideIds, '|')
    local guideId = guideIds[self.m_failNum]
    if string.isNilOrEmpty(guideId) then
        return
    end
    return guideId
end

function DungeonModel:canGuide(guideid)
    -- 是否能引导
    if string.isNilOrEmpty(guideid) then
        return false
    end
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    guideid = guideid..'_'..myUid
    local ret = not self.m_guideData[guideid]
    return ret
end

function DungeonModel:showGuide(guideid)
    -- 展示引导
    local ret = self:canGuide(guideid)
    if ret then
        self:setGuide(guideid)
    end
    return ret
end

function DungeonModel:setGuide(guideid)
    -- 设置引导
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("uid")
    guideid = guideid..'_'..myUid
    self.m_guideData[guideid] = '1'
    self:saveGuide()
end

function DungeonModel:saveGuide()
    -- 保存引导
    local str = json.encode(self.m_guideData)
    cc.UserDefault:getInstance():setStringForKey(DUNGEON_KEY_GUIDE, str)
end

return DungeonModel