-- 集结打怪
local GatherMonsterActController = class("GatherMonsterActController")

local _instance = nil
function GatherMonsterActController.getInstance()
	if _instance == nil then
		_instance = GatherMonsterActController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
	end
	return _instance
end

function GatherMonsterActController:ctor()
    self.m_activityId = "57770"

    self.m_summonItemCount = 0
    self.m_killCount = 0
    self.m_monsterId = ""
    self.m_monsterPointId = 0
    self.m_costSummon = 0
    self.m_startTime = 0
    self.m_preTime = 0
    self.m_endTime = 0
    self.m_receiveRewardMap = {}
    self.m_exchangeMap = {}
    self.m_killRewardMap = {}
    self.m_maxKillCount = -1
    self.m_leaderCount = 0
    self.m_memberCount = 0

    self.m_isRequest = false
end

-- 必须实现的函数，按钮显示
function GatherMonsterActController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("monster_hunting_activity") then 
        return false
    end
    if isCrossServerNow() then
        return false
    end

    if not self.m_isRequest then
        self.m_isRequest = true
        self:reqUIData()
    end

    local now = getTimeStamp()
    local open = now > self.m_preTime and now < self.m_endTime and self.m_preTime > 0 and self.m_endTime > 0
    return open
end

function GatherMonsterActController:chechStart()
    local now = getTimeStamp()
    return self:checkOpen() and now > self.m_startTime and now < self.m_endTime
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function GatherMonsterActController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function GatherMonsterActController:createView(viewSize)
    local view = Drequire("game.GatherMonsterAct.GatherMonsterActView"):create(self.m_activityId, viewSize)
    return view
end

-- 必须实现的函数：名字
function GatherMonsterActController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

function GatherMonsterActController:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "desc_info"))
    return desc
end

-- 必须实现的函数:图片
function GatherMonsterActController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GatherMonsterAct")
    local icon = "jijie_tab.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

function GatherMonsterActController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    local count = 0
    count = count + self:getClaimableRewardCount() -- 能领奖的数量
    if self.m_monsterPointId == 0 and self.m_summonItemCount > 0 then -- 可以召唤
        count = count + 1
    end
    if count == 0 then
        count = self:checkRedPoint() and 1 or 0
    end
    return count
end

function GatherMonsterActController:reqUIData()
    if isCrossServerNow() == false then -- 跨服不展示
        local cmd = Drequire("game.GatherMonsterAct.GatherMonsterActCommand").create()
        cmd:send()
    end
end

function GatherMonsterActController:reqSummon()
    local cmd = Drequire("game.GatherMonsterAct.GatherMonsterActCommand").createSummon()
    cmd:send()
end

function GatherMonsterActController:updateServerData(tbl)
    if not tbl then
        return
    end

    -- 已领奖的进度
    local claimProgress = tbl.claimProgress or ""
    local claimProgressArr = string.split(claimProgress, ";")
    if not string.isNilOrEmpty(claimProgress) then
        for _, str in ipairs(claimProgressArr) do
            self.m_receiveRewardMap[tonumber(str)] = true
        end
    end

    -- 召唤物品数量
    self.m_summonItemCount = tonumber(tbl.summonItemCount)

    -- 兑换
    local redemptionSummon = tbl.redemptionSummon or ""
    local redemptionSummonArr = string.split(redemptionSummon, ";")
    if not string.isNilOrEmpty(redemptionSummon) then
        for _, str in ipairs(redemptionSummonArr) do
            local vec = string.split(str, ":")
            if #vec == 2 then
                local itemId = tonumber(vec[1])
                local num = tonumber(vec[2])
                self.m_exchangeMap[itemId] = num
            end
        end
    end

    -- 击杀数量
    self.m_killCount = tonumber(tbl.killCount) or 0

    -- 击杀进度奖励
    local killProgressReward = tbl.killProgressReward or ""
    local killProgressRewardArr = string.split(killProgressReward, ",")
    local rewardList = {}
    self.m_maxKillCount = -1
    if not string.isNilOrEmpty(killProgressReward) then
        for _, str in ipairs(killProgressRewardArr) do
            local vec = string.split(str, ":")
            if #vec == 2 then
                local killCount = tonumber(vec[1])
                local rewardId = vec[2]
                self.m_killRewardMap[killCount] = rewardId
                if killCount > self.m_maxKillCount then
                    self.m_maxKillCount = killCount
                end

                local reward = GlobalData:call("getCachedRewardData", rewardId)
                if not reward then
                    table.insert(rewardList, rewardId)
                end
            end
        end
    end

    -- 怪物Id
    self.m_monsterId = tostring(tbl.monsterId) or ""

    local monsterRewardStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_show")
    local monsterArr = string.split(monsterRewardStr, "|")
    for _, str in ipairs(monsterArr) do
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        if not reward then
            table.insert(rewardList, rewardId)
        end
    end

    if #rewardList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardList)
    end

    -- 怪物位置
    self.m_monsterPointId = tonumber(tbl.monsterPointId) or 0

    -- 召唤消耗
    self.m_costSummon = tonumber(tbl.costSummon) or 0

    -- 开始时间
    self.m_startTime = tonumber(tbl.startTime or tbl.realStartTime) / 1000 or 0

    -- 预告开始时间
    self.m_preTime = tonumber(tbl.preTime or tbl.loopStartTime) / 1000 or 0

    -- 结束时间
    self.m_endTime = tonumber(tbl.loopEndTime) / 1000 or 0

    -- 发起者奖励次数
    self.m_leaderCount = tonumber(tbl.leaderCount) or 0

    -- 参与者每日奖励次数
    self.m_memberCount = tonumber(tbl.memberCount) or 0

    self:pushUpdateTipCountMsg(true)
end

function GatherMonsterActController:updateMonsterSummon(tbl)
    if tbl and tbl.pointId then
        self.m_monsterPointId = tonumber(tbl.pointId)
    end
    if tbl and tbl.summonItemCount then
        self.m_summonItemCount = tonumber(tbl.summonItemCount)
    end

    PopupViewController:call("forceClearAll", true)
    WorldController:call("getInstance"):setProperty("openTargetIndex", self.m_monsterPointId)
    local point = WorldController:call("getPointByIndex", self.m_monsterPointId)
    local sceneid = SceneController:call("getCurrentSceneId")
    local scene = WorldMapView:call("instance")
    if sceneid == SCENE_ID_WORLD and scene ~= nil then
        scene:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.m_monsterPointId)
    end
end

function GatherMonsterActController:updateExchange(tbl)
    if tbl and tbl.summonItemCount then
        self.m_summonItemCount = tonumber(tbl.summonItemCount)
    end
end

function GatherMonsterActController:updateProgress(tbl)
    if tbl and tbl.claimProgress then
        local claimProgressArr = string.split(tbl.claimProgress, ";")
        if not string.isNilOrEmpty(tbl.claimProgress) then
            for _, str in ipairs(claimProgressArr) do
                self.m_receiveRewardMap[tonumber(str)] = true
            end
        end
    end
    self:pushUpdateTipCountMsg(true)
end

function GatherMonsterActController:getClaimableRewardCount()
    local count = 0
    for killCount, _ in pairs(self.m_killRewardMap) do
        if killCount <= self.m_killCount and not self.m_receiveRewardMap[killCount] then
            count = count + 1
        end
    end
    return count
end

function GatherMonsterActController:checkRedPoint()
    return false
end

function GatherMonsterActController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GatherMonsterActController"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function GatherMonsterActController:getAllRewardList()
    local t = {}
    for _, rewardId in pairs(self.m_killRewardMap) do
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardData = arrayToLuaTable(reward)

        for _, itemData in ipairs(rewardData) do
            local id = itemData.value.id
            local num = tonumber(itemData.value.num)
            if not t[id] then
                t[id] = itemData
            else
                t[id].value.num = tostring(tonumber(t[id].value.num) + num)
            end
        end
    end

    local monsterRewardStr = CCCommonUtilsForLua:call("getPropById", self.m_monsterId, "reward_show")
    local monsterArr = string.split(monsterRewardStr, "|")

    for _, rewardId in ipairs(monsterArr) do
        local reward = GlobalData:call("getCachedRewardData", rewardId)
        local rewardData = arrayToLuaTable(reward)

        for _, itemData in ipairs(rewardData) do
            local id = itemData.value.id
            local num = tonumber(itemData.value.num)
            if id and num then
                if not t[id] then
                    t[id] = itemData
                else
                    t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                end
            else
                local data = {type = 0, itemId = itemData.type}
                if not t[itemData.type] then
                    t[itemData.type] = data -- 资源
                end
            end
        end
    end


    local arr = {}
    for _, v in pairs(t) do
        local itemId = v.value and v.value.id or nil
        local rewardType = tonumber(v.type) or 0
        v.color = self:getItemColor(itemId, rewardType)
        table.insert(arr, v)
    end

    table.sort(arr, function(a, b)
        local color1 = a.color or 0
        local color2 = b.color or 0
        if color1 ~= color2 then
            return color1 > color2
        else
            local id1 = a.value and atoi(a.value.id) or 0
            local id2 = b.value and atoi(b.value.id) or 0
            return id1 > id2
        end
    end)

    return arr
end

function GatherMonsterActController:purge()
    _instance = nil
end

function GatherMonsterActController:getActivityId()
    return self.m_activityId
end

function GatherMonsterActController:getMonsterId()
    return self.m_monsterId or ""
end

function GatherMonsterActController:getExchangeMap()
    return self.m_exchangeMap
end

function GatherMonsterActController:getKillRewardMap()
    return self.m_killRewardMap
end

function GatherMonsterActController:getKillCount()
    return self.m_killCount or 0
end

function GatherMonsterActController:getMonsterPointId()
    return self.m_monsterPointId or 0
end

function GatherMonsterActController:getCostSummon()
    return self.m_costSummon or 0
end

function GatherMonsterActController:getStartTime()
    return self.m_startTime or 0
end

function GatherMonsterActController:getPreTime()
    return self.m_preTime or 0
end

function GatherMonsterActController:getEndTime()
    return self.m_endTime or 0
end

function GatherMonsterActController:getMaxKillCount()
    return self.m_maxKillCount or 0
end

function GatherMonsterActController:getReveiveRewardMap()
    return self.m_receiveRewardMap
end

function GatherMonsterActController:getSummonItemCount()
    return self.m_summonItemCount or 0
end

function GatherMonsterActController:getLeaderCount()
    return self.m_leaderCount or 0
end

function GatherMonsterActController:getMemberCount()
    return self.m_memberCount or 0
end

function GatherMonsterActController:getItemColor(itemId, rewardType)
    local color = 0
    if rewardType == RewardTypeConfig.R_WOOD or rewardType == RewardTypeConfig.R_STONE or rewardType == RewardTypeConfig.R_IRON or rewardType == RewardTypeConfig.R_FOOD or rewardType == RewardTypeConfig.R_SILVER or rewardType == RewardTypeConfig.R_YINBI or rewardType == RewardTypeConfig.R_SANDSTONE or rewardType == RewardTypeConfig.R_CARBITE or rewardType == RewardTypeConfig.R_MARBLE or rewardType == RewardTypeConfig.R_GRANITE or rewardType == RewardTypeConfig.R_LIMESTONE then
        color = 2
    elseif rewardType == RewardTypeConfig.R_EQUIP then
        local tinfo = EquipmentController:call("getInstance"):call("getEquipInfoById", atoi(itemId))
        if tinfo then
            color = atoi(tinfo:call("getColor"))
        end
    else
        local tinfo = ToolController:call("getToolInfoByIdForLua", atoi(itemId))
        if tinfo then
            color = atoi(tinfo:getProperty("color"))
        end
    end
    return color
end

function GatherMonsterActController:getItemId()
    return 36014027
end

return GatherMonsterActController
