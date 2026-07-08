local KnightActLevelController = class("KnightActLevelController")
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
local __instance

function KnightActLevelController:getInstance( )
    if __instance == nil then
        __instance = KnightActLevelController.new()
    end
    return __instance
end

function KnightActLevelController:purge( )
    __instance = nil
end

function KnightActLevelController:ctor()
    CC_SYNTHESIZE(self,"m_achievementData","AchievementData",{}) --当前成就数据
    CC_SYNTHESIZE(self,"m_level","RankLevel",-1) --当前骑士段位阶段，白银-黄金...
    CC_SYNTHESIZE(self,"m_subLevel","RankSubLevel",-1) --当前骑士段位等级白银1，2，3...
    CC_SYNTHESIZE(self,"m_currentAchNum","CurrentAchNum",-1) --当前已达成的成就
    CC_SYNTHESIZE(self,"m_totalAchNum","TotalAchNum",0) --骑士成就总数
    CC_SYNTHESIZE(self,"m_currentRankId","RankId","") --段位对应xml表id
    CC_SYNTHESIZE(self,"m_rankProps","RankProps",{}) --段位配置信息
    CC_SYNTHESIZE(self,"m_currentScore","CurrentScore",0) --本期骑士荣誉分数
    CC_SYNTHESIZE(self,"m_upgradeNeedScore","UpgradeNeedScore",0) --晋升需要的分数
    CC_SYNTHESIZE(self,"m_upgradeTwoLevelNeedScore","UpgradeTwoLevelNeedScore",0) --晋升两级需要的分数

    self:initXMLData()
end

--成就数据
function KnightActLevelController:initXMLData( )
    local xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level_achie)
    local t = {}
    for k,v in pairs(xml) do
        v.order = tonumber(v.order)
        v.state = false --false未达成 true已达成
        v.isReward = false --是否已领奖
        table.insert(t,v)
    end
    table.sort(t,function(a,b)
        return a.order < b.order
    end)
    if not table.isNilOrEmpty(t) then
        self.achievementTbl = table.mergeToGroup(t, 8)
    end
    self:setAchievementData(self.achievementTbl)
    local level_xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level)
    local xmlLevel = {}
    for k,v in pairs(level_xml or {}) do
        local key = self:getLevelXMLKeyByLevel(v.knight_level)
        local subLv = atoi(v.knight_sub_level)
        if nil == xmlLevel[key] then
            xmlLevel[key] = {}
        end
        xmlLevel[key][subLv] = v
    end
    self.knigheLevelXML = xmlLevel
end

function KnightActLevelController:getLevelXMLKeyByLevel(level)
    return atoi(level)*1000+1 --knight_level是从0开始的,key+1
end

--请求骑士等级界面基本信息
function KnightActLevelController:reqBaseData()
    if isCrossServerNow() then
		return
	end
    utils.requestServer(KnightActConstData.COMMAND.reqLevelBase, {}, nil, function(data)
        self:parseBaseData(data)      
    end)
end

function KnightActLevelController:parseBaseData(data)
    -- dump(data,"hxq KnightActLevelController:parseBaseData data is ")
    if data.medals then
        self:setAchievementState(data.medals)
    end
    if data.level and data.subLevel then
        self:setRankLevel(atoi(data.level))
        self:setRankSubLevel(atoi(data.subLevel))
        local prop = self:getXMLRankInfoByLevel(atoi(data.level),atoi(data.subLevel))
        if prop and prop.id then
            self:setRankId(prop.id)
            self:setRankProps(prop)
        end

    end
    if data.score then
        self:setCurrentScore(atoi(data.score))
    end
    --0级的时候，未定级时需要的信息
    if data.firstUpgradeArray then
        self.m_firstUpgradeArray = data.firstUpgradeArray
    end
    if data.upgradeNeedScore then
        self:setUpgradeNeedScore(atoi(data.upgradeNeedScore))
    end
    if data.upgradeTwoLevelNeedScore then
        self:setUpgradeTwoLevelNeedScore(atoi(data.upgradeTwoLevelNeedScore))
    end

    CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateLevelView)
end

function KnightActLevelController:setAchievementState(medals)
    local hasCount = 0
    local totalCount = 0
    local function getMedalInfo(id)
        for key,value in pairs(medals) do
            if value.id == id then
                return value
            end
        end
    end
    for _, group in pairs(self.achievementTbl) do
        for index,data in pairs(group) do
            local id = data.id
            local t = getMedalInfo(id)
            if t then
                if t.has == "1" then
                    hasCount  = hasCount + 1
                end
                data.state = t.has == "1"
                data.isReward = t.isReward == "1" 
                data.rewardId = t.rewardId
                data.effect = t.effect          
                totalCount  = totalCount + 1
            else
                dump(id,"hxq error KnightActLevelController:setAchievementState id is ")
            end
        end
    end
    self:setCurrentAchNum(hasCount)
    self:setTotalAchNum(totalCount)
end

function KnightActLevelController:getXMLRankInfoByLevel(level,subLevel)
    local key = self:getLevelXMLKeyByLevel(level)
    if self.knigheLevelXML[key] and self.knigheLevelXML[key][subLevel] then
        return self.knigheLevelXML[key][subLevel]
    end
    --缓存里找不到再遍历表
    local xml = CCCommonUtilsForLua:getGroupByKey(KnightActConstData.XMLConfig.level)
    for _,v in pairs(xml) do
        if tonumber(v.knight_level) == level and tonumber(v.knight_sub_level) == subLevel then
            return v
        end
    end
end

--获取某段位的最大子级
function KnightActLevelController:getCurMaxSubLevel(level)
    local res = -1
    local key = self:getLevelXMLKeyByLevel(level)
    if self.knigheLevelXML[key] then
        for k,v in pairs(self.knigheLevelXML[key]) do
            res = math.max(res, k)
        end
    end
    return res
end

function KnightActLevelController:getAchievementRwd(id)
    if string.isNilOrEmpty(id) then
        return
    end
    utils.requestServer(KnightActConstData.COMMAND.getAchieRewward, {{"id",CCString:create(id)}}, nil, 
    function(data)
        -- dump(data,"hxq KnightActLevelController:getAchievementRwd data is")
        local rewardArr = data.reward
        if rewardArr then
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(rewardArr), true)
        end
        for _, group in pairs(self.achievementTbl) do
            for index,data in pairs(group) do
                if data.id == id then
                    data.isReward = true                    
                    break
                end
            end
        end
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateLevelView)
        CCSafeNotificationCenter:postNotification(KnightActConstData.NOTIFI.updateRedDotNum)
    end)
end

--打开商城
function KnightActLevelController:openStoreView( )
    if CCCommonUtilsForLua:isFunOpenByKey("knight_arena_mall") then
        local view = Drequire("game.knightActivity.mall.KnightActDelegateView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164560"))        
    end
end

--获取当前等级icon,name
function KnightActLevelController:getRankIconAndName()
    local icon,name = "knight_lit_0","682130"
    --数据尚未获取到
    if self:getRankLevel() < 0 then
        return icon,name
    end
    icon = self:getRankProps().pic_small
    name = self:getRankProps().name
    return icon,name
end

--@desc:小红点，统计可领取奖励的数量
function KnightActLevelController:getRedDotNum()
    local count = 0
    for _, group in pairs(self.achievementTbl or {}) do
        for index,data in pairs(group) do
            if data.state and not data.isReward then
                count = count + 1
            end
        end
    end
    return count
end
return KnightActLevelController