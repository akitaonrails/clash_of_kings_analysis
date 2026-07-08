
local CivilizationController = class("CivilizationController")

---------------------------信息 Start ---------------------------
PrestigeDonateInfoCmd = class("PrestigeDonateInfoCmd", LuaCommandBase)
function PrestigeDonateInfoCmd.create(callBack)
    local ret = PrestigeDonateInfoCmd.new()
    ret:initWithName("civilization.prestige.info")
    ret._callBack = callBack
    return ret
end

function PrestigeDonateInfoCmd:handleReceive(tbl)
    local flag, params = self:parseMsg(tbl)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    if self._callBack then
        self._callBack(params)
    end
    CCSafeNotificationCenter:postNotification("Civilization_Donate_Info_Refresh",params)
    return true
end

-- 选文明
local RaceSettingCmd = class("RaceSettingCmd", LuaCommandBase)
function RaceSettingCmd.create(raceType, showType)
    local ret = RaceSettingCmd.new()
    ret:initWithName("civilization.change")
    ret:putParam("civilization_type", CCInteger:create(raceType))
    if showType ~= 0 then
        ret:putParam("free", CCInteger:create(1))
    end
    return ret
end

function RaceSettingCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Race_Setting_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function CivilizationController:fireCommonEvent(newKey, data)
    if newKey == "openPrestigeMainView" then
        if GlobalDataCtr.checkIsGreenServer() and not CCCommonUtilsForLua:isFunOpenByKey('popularity_civilization_open') then
            return 
        end
        if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_skin") then
            local view = Drequire("game.civilization.prestige.NewCivilizationView").create()
            PopupViewController:addPopupInView(view)
        else
            local view = Drequire("game.civilization.prestige.CivilizationView").create()
            PopupViewController:addPopupInView(view)
        end
    elseif newKey == "msg_reload_game_for_race" then
        if not data then
            return 
        end
        local curType = self:getCivilizationType()
        if curType == 0 then
            return -- 尚未选择文明不处理
        end
        -- local newType = data:getValue()
        -- if not newType or newType + 1 ~= curType then
        --     return -- 资源类型不服，不处理
        -- end
        local RACE_TYPE = CCCommonUtilsForLua:call("RACETYPE")
        if RACE_TYPE + 1 == curType then
            return
        end

        local text = getLang("5530020")
        local guideId = ""
        local function fun()
            PopupViewController:call("removeAllPopupView")
            DynamicUpdateController:call("GetSingle"):call("ReloadGame")
        end

        local function noFun()
            if guideId ~= "" then
                
            end
        end

        PopupViewController:call("removeAllPopupView")
        local dia = YesNoDialog:call("show", text, cc.CallFunc:create(fun), nil, nil, cc.CallFunc:create(noFun))
        dia:call("showCancelButton")
    elseif newKey == "openPrestigeDonateView" then
        local view = Drequire("game.civilization.prestige.CivilizationDonateView").create()
        PopupViewController:addPopupInView(view)
    elseif newKey == "openRaceSettingView" then
        local showType = nil
        if data then
            showType = data:getValue()
        end
        --【Awen】是否使用新选文明界面
        if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
            local view = Drequire("game.civilization.race2.RaceSettingView2"):create(showType)
            PopupViewController:call("addPopupView", view)
        else
            myRequire("game.civilization.raceSetting.RaceSettingView_new")
            local view = RaceSettingView_new:create(showType)
            PopupViewController:call("addPopupView", view)
        end
    elseif newKey == "synCivPrestige" then
        -- 同步文明声望系统
        self:setAllCivPrestige(data)
    elseif newKey == "openCivilizationIntroduceView" then
        local view = Drequire("game.civilization.prestige.CivilizationIntroductionView").create()
        PopupViewController:addPopupView(view)
    elseif newKey == "openCivilizationShopView" then
        local view = Drequire("game.civilization.prestige.CivilizationShopView").create()
        PopupViewController:addPopupInView(view)
    elseif newKey == "openCivilizationUpgradeView" then
        local view = Drequire("game.civilization.prestige.CivilizationUpgradeView").create()
        PopupViewController:addPopupView(view)
    elseif newKey == "checkCanDonateItem" then
        if data == nil then
            return
        end
        local result = self:checkCanDonateItem()
        if result then
            data:setObject(CCString:create(1), "result")
        else
            data:setObject(CCString:create(0), "result")
        end
    elseif newKey == "getPrestigeBuildingHeight" then
        if data == nil then
            return
        end
        local height = self:getPrestigeBuildingHeight()
        if height then
            data:setObject(CCString:create(height), "height")
        end
    elseif newKey == "getScoreLimit" then
        if data == nil then
            return
        end
        local curScore = self:getCivilizationValueLimit()
        local totalLimit = self.m_civilizationScoreLimit * (1  + CCCommonUtilsForLua:call("getEffectValueByNum",2283) / 100) + CCCommonUtilsForLua:call("getEffectValueByNum",2282)
        data:setObject(CCString:create(CC_ITOA(totalLimit-curScore)), "limitScore")
        local curTotalScore = self:getCivilizationScore()
        data:setObject(CCString:create(CC_ITOA(curTotalScore)), "curScore")
    elseif newKey == "openRaceSettingViewForLua" then
        if data == nil then
            return 
        end
        local needType = data
        --【Awen】是否使用新选文明界面
        if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
            local view = Drequire("game.civilization.race2.RaceSettingView2"):create(0,needType)
            PopupViewController:call("addPopupView", view)
        else
            myRequire("game.civilization.raceSetting.RaceSettingView_new")
            local view = RaceSettingView_new:create(0,needType)
            PopupViewController:call("addPopupView", view)
        end
    elseif newKey == "addCivilizationValueLimit" then
        if data == nil then
            return
        end
        local value = self:getCivilizationValueLimit() + data:getValue()
        self:setCivilizationValueLimit(value)
    end
end

function CivilizationController:initConfigData(dict)
    local params = dict:objectForKey("civilization")
    if params then
        local data = dictToLuaTable(params)
        self.m_changePercent = tonumber(data.k1)
        local tbl = string.split(data.k2, ";")
        self.m_changeNeedItemId = tonumber(tbl[1])
        self.m_changeNeedItemNum = tonumber(tbl[2])
        self.m_prestigeDonateTipsTime = 0
        if data.k5 then
            self.m_prestigeDonateTipsTime = math.max(0, tonumber(data.k5))
        end
        self.m_civilizationScoreLimit = 0
        if data.k6 then
            self.m_civilizationScoreLimit = tonumber(data.k6)
        end
    end

    local itemData = dict:objectForKey("reputation_donate_lv_maxLv")--获取等级上限
    if itemData then
        itemData = itemData:intValue()
    end
    if itemData then
        self.donate_max_lv = tonumber(itemData)
        dump(self.donate_max_lv,"initConfigData :self.donate_max_lv is")
    end

    self.m_funOpenKey = nil

    self.allCivPrestige = {}
    self.allBehaviorPrestigeLimit = {}
    self:getPrestigeDonateInfo()
    self.m_civBuffList = nil
    self.m_civBuffLevel = nil
    self.m_curLevel = nil
end

function CivilizationController:getPrestigeDonateTime(  )
    return self.m_prestigeDonateTipsTime
end

function CivilizationController:getFunOpen()
    return true
end

function CivilizationController:ctor()
    self.m_funOpenKey = nil
end

function CivilizationController:getCivilizationNum(  )
    local xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    local num = 0
    if xmlData then
        for k,v in pairs(xmlData) do
            num = num + 1
        end
    end
    return num
end

function CivilizationController:getCivilizationColorByType( civilizationType )
    local color = cc.c3b(57, 135, 190)
    if civilizationType == 1 then
        color = cc.c3b(57, 135, 190)
    elseif civilizationType == 2 then
        color = cc.c3b(213, 144, 18)
    elseif civilizationType == 3 then
        color = cc.c3b(200, 69, 48)
    elseif civilizationType == 4 then
        color = cc.c3b(191,19,19)    
    end
    return color
end

function CivilizationController:getTitleColorByLevel( prestigeLevel )
    local titleLevel = 0
    local xmlData = self:getReputationLevelDatabyLevel(prestigeLevel)
    titleLevel = tonumber(xmlData.reputation_group)
    local color = cc.c3b(172, 48, 42)
    if titleLevel == 1 then--白
        color = cc.c3b(255, 255, 255)
    elseif titleLevel == 2 then--绿
        color = cc.c3b(132, 233, 170)
    elseif titleLevel == 3 then--蓝
        color = cc.c3b(61, 164, 198)
    elseif titleLevel == 4 then--紫
        color = cc.c3b(156, 100, 174)
    elseif titleLevel == 5 then--橙
        color = cc.c3b(208, 124, 68)
    elseif titleLevel >= 6 then--金
        color = cc.c3b(255, 226, 65)    
    elseif titleLevel == -1 then
        color = cc.c3b(172, 48, 42)
    end

    return color
end

function CivilizationController:getCivilizationNameByType( civilizationType )
    local xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    local name = ""
    if xmlData then
        for k,v in pairs(xmlData) do
            if tonumber(v.type) == tonumber(civilizationType) then
                name = getLang(v.name)
                break
            end
        end
    end
    return name
end
-- 取文明类型 1、黑暗纪元 2、维京文明 3、幕府时代 
function CivilizationController:getCivilizationType()
    -- local playerInfo = GlobalData:call("getPlayerInfo")
    -- return playerInfo:call("getCivilizationType")
    return self.m_curCivilizationType or GlobalData:call("getPlayerInfo"):call("getCivilizationType")
end

-- 取声望建筑冒泡高度
function CivilizationController:getPrestigeBuildingLevel()
    local buildingCCBName = self:getBuildingCCBName()
    for i=1,5 do
        local pos = string.find(buildingCCBName, tostring(i))
        if pos ~= nil then
            return i
        end
    end
    return 1
end

function CivilizationController:getPrestigeBuildingHeight(  )
    return 390
end

-- 设置文明类型
function CivilizationController:setCivilizationType(type)
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:call("setCivilizationType", type)
    self.m_curCivilizationType = type
end

-- 取文明声望
function CivilizationController:getCivilizationPrestige()
    -- local playerInfo = GlobalData:call("getPlayerInfo")
    -- return playerInfo:call("getCivilizationPrestige")
    return self.m_curCivilizationPrestige or GlobalData:call("getPlayerInfo"):call("getCivilizationPrestige")
end

-- 设置文明声望
function CivilizationController:setCivilizationPrestige(prestige)
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:call("setCivilizationPrestige", prestige)
    self.m_curCivilizationPrestige = prestige
    self.m_curLevel = nil
end

-- 取文明积分
function CivilizationController:getCivilizationScore()
    local playerInfo = GlobalData:call("getPlayerInfo")
    return playerInfo:call("getCivilizationScore")
end

-- 设置文明积分
function CivilizationController:setCivilizationScore(score)
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:call("setCivilizationScore", score)
end

-- 获取文明等级数据
function CivilizationController:getReputationGroup()
    if self.m_reputationData == nil then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("reputation_level")
        --dump(xmlData, " CivilizationController:getReputationGroup is: ")
        local tbl = {}
        for _, data in pairs(xmlData) do
            data.reputation_level = tonumber(data.reputation_level)
            local char = ";"
            local pos = string.find(data.reputation_point, ";")
            if pos == nil then
                -- 没有;且判定没有
                pos = string.find(data.reputation_point, "-")
                if pos and pos ~= 1 then
                    char = "-"
                end
            end
            local tmp = string.split(data.reputation_point, char)
            if #tmp > 1 and tmp[2] ~= "" then
                data.min_point = tonumber(tmp[1])
                data.max_point = tonumber(tmp[2])
            else
                data.max_point = tonumber(tmp[1]) or 0
                data.min_point = data.max_point
            end

            tbl[#tbl + 1] = data
        end

        table.sort(tbl, function(a, b)
                return a.reputation_level < b.reputation_level
            end)
        -- dump(tbl, " CivilizationController:getReputationGroup is: ")
        self.m_reputationData = tbl
    end

    return self.m_reputationData
end

function CivilizationController:getReputationLevelDatabyLevel(level)
    local data = self:getReputationGroup()
    local curData = nil
    for i, info in pairs(data) do
        if info.reputation_level == level then
            curData = info
        end
    end

    return curData
end

function CivilizationController:getReputationMaxData()
    local data = self:getReputationGroup()
    local maxData = data[#data]
    return maxData
end

function CivilizationController:getReputationLevelDatabyPoint(point)
    local data = self:getReputationGroup()
    local curData = data[1]
    if point > data[#data].min_point then
        curData = data[#data]
    else
        for i = 1, #data do
            if point < data[i].max_point then
                curData = data[i]
                break
            end
        end
    end

    return curData
end

function CivilizationController:getReputaTionLevelByPoint(point)
    local data = self:getReputationLevelDatabyPoint(point)
    if data then
        return tonumber(data.reputation_level) or 0
    end
    -- local data = self:getReputationGroup()
    -- if point > data[#data].max_point then
    --     return data[#data].reputation_level
    -- end

    -- for i = 1, #data do
    --     if point < data[i].max_point then
    --         return data[i].reputation_level
    --     end
    -- end
    return 0
end

function CivilizationController:getCivilizationXMLData()
    if self.m_xmlData == nil then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
        -- dump(xmlData, " CivilizationController:getCivilizationXMLData xmlData is: ")
        -- feature格式： type;id;unlock_level    1;heroid;1|2;dargon;1   type 1英雄，2龙 3显示专用buff
        -- effect格式：unlock_level;effectid;dialog;value;icon    1-5;effect;dialog;value;icon|6-10;effect;dialog;value;icon
        self.m_xmlData = {}
        for i, data in pairs(xmlData) do
            local curType = tonumber(data.type)
            self.m_xmlData[curType] = data
            local unlockList = string.split(data.feature, "|")
            local tbl = {}
            for _, unlockStr in pairs(unlockList) do
                if unlockStr ~= "" then
                    local tmp = string.split(unlockStr, ";")
                    if #tmp == 3 then
                        tbl[#tbl+1] = {
                            type = tonumber(tmp[1]),
                            id = tmp[2],
                            unlock_level = tonumber(tmp[3])
                        }
                    end
                end
            end
            data.feature = tbl
        end
    end

    return self.m_xmlData
end
-----------新增功能--------------
function CivilizationController:getReputationDanateOnXMLData()
    if self.donate_xmlData_cache == nil then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("reputation_donate_lv") --获取配表数据信息

        self.donate_xmlData_cache={} --保存数据表，并排序

        for i,data in pairs (xmlData or {}) do
            self.donate_xmlData_cache[#self.donate_xmlData_cache+1]=data
        end

        table.sort(self.donate_xmlData_cache,function (a,b)
            return tonumber(a.lv) < tonumber(b.lv)
        end)

    end 
    return self.donate_xmlData_cache
end

--返回升级所要求的经验值
function CivilizationController:getNextLevelNeedExp()
    if self.playerInfo_level == nil then
        self:showPlayerDonateLevel()
    end

    if self.donate_xmlData_cache == nil then
        self:getReputationDanateOnXMLData()
    end
    local xmlData = self.donate_xmlData_cache
    local level = self.playerInfo_level
    if level == self.donate_max_lv then  --已达最大级
        return 0
    end
    return tonumber(xmlData[level+2].exp)
end
--获取玩家当前捐献加成值
function CivilizationController:getPlayerNowAddition()

    if self.playerInfo_level == nil then
        self:showPlayerDonateLevel()
    end
    
    if self.donate_xmlData_cache==nil then
        self:getReputationDanateOnXMLData()
    end
    return tonumber(self.donate_xmlData_cache[self.playerInfo_level+1].Addition)
end

--获取捐献最大等级  
function CivilizationController:getPlayerDonateMaxLv()
    return self.donate_max_lv
end


--返回玩家下一级的捐献加成值
function CivilizationController:getPlayerNextAddition()
    if self.donate_xmlData_cache==nil then
        self:getReputationDanateOnXMLData()
    end
    if self.playerInfo_level == nil then
        self:showPlayerDonateLevel()
    end
    if self.playerInfo_level == tonumber(self.donate_max_lv) then
        return 0
    else
        return tonumber(self.donate_xmlData_cache[self.playerInfo_level+2].Addition)
    end
end

--设置玩家当前的经验值
function CivilizationController:setPlayerDonateExp(num)
    if self.playerInfo_donateExp == nil or self.playerInfo_donateExp ~= num then
        self.playerInfo_donateExp = num
    end
end

function CivilizationController:showPlayerDonateExp()
    if self.playerInfo_donateExp == nil then
        self:getPrestigeDonateInfo()
    end
    return self.playerInfo_donateExp
end


--设置玩家声望捐献等级
function CivilizationController:setPlayerDonateLevel(num)
    if self.playerInfo_level == nil or self.playerInfo_level ~= num then
        self.playerInfo_level = num
    end
end

function CivilizationController:showPlayerDonateLevel()
    if self.playerInfo_level == nil then
        self:getPrestigeDonateInfo()
    end 
    return self.playerInfo_level   
end

-- 捐献声望之书转化为等级经验（目前策划没有要求，默认值为1：1）
-- function CivilizationController:setDonateBookToExp(num)
--     if self.rate == nil then
--         self.rate = num
--     end
-- end

-- function CivilizationController:getDonateBookToExp()
--     if self.rate == nil then
--     end
--     return self.rate
-- end
------------end------------------

function CivilizationController:getCivilizationBuffByLevel(type, level)
    local data = self:getCivilizationFeatureData()
    if not data[type] then
        return nil
    end

    -- 返回的是一个buff的table表
    return data[type][level]
end

function CivilizationController:getCivilizationFeatureIdTbl()
    if self.m_featureIdTbl == nil then
        self.m_featureData = nil
        self:getCivilizationFeatureData()
    end

    return self.m_featureIdTbl
end

function CivilizationController:getCivilizationFeatureData()
    if self.m_featureData == nil then
        local xmlData = CCCommonUtilsForLua:getGroupByKey("civilization_feature")
        local tbl = {}
        -- 再次同时建立id索引表
        self.m_featureIdTbl = {}
        for i, data in pairs(xmlData) do
            local civType = tonumber(data.type)
            tbl[civType] = tbl[civType] or {}
            data.reputation_level = tonumber(data.reputation_level)
            local effect = string.split(data.effect, ";")
            data.effectId = tonumber(effect[1])
            data.effectValue = tonumber(effect[2])
            local tmp = tbl[civType][data.reputation_level] or {}
            tmp[#tmp + 1] = data
            tbl[civType][data.reputation_level] = tmp
            self.m_featureIdTbl[data.id] = data
        end
        self.m_featureData = tbl
        -- dump(self.m_featureData, "CivilizationController:getCivilizationFeatureData is: ")

    end

    return self.m_featureData
end

local isFunOpenByKey = isFunOpenByKey
function CivilizationController:getEffectValueByNum(num)
    if isFunOpenByKey("civilization") == false then
        return 0
    end
    if self.m_civBuffList == nil or self.m_civBuffLevel ~= self.m_curLevel then
        local curType = self:getCivilizationType()
        if curType == 0 then
            return 0
        end
        -- local curPrestige = self:getCivilizationPrestige()
        local level = self:getCurCivilizationPrestigeLevel()
        self.m_civBuffLevel = level
        local buffTbl = self:getCivilizationBuffByLevel(curType, level)
        -- dump(buffTbl, "buffTbl is: ")
        local tbl = {}
        for _, buff in pairs(buffTbl or {}) do
            tbl[buff.effectId] = (tbl[buff.effectId] or 0) + buff.effectValue
        end
        -- dump(tbl, " CivilizationController:getEffectValueByNum is: ")
        self.m_civBuffList = tbl
    end

    return self.m_civBuffList[num] or 0
end

function CivilizationController:setNowDonate( score )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    playerInfo:setProperty("periodicLimit" , tonumber(score))
end

function CivilizationController:getNowDonate(  )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    return tonumber(playerInfo:getProperty("periodicLimit")) or 0
end

function CivilizationController:getDonateLimit(  )
    -- if self.donateLimit == nil then
    --     self:setDonateLimit(self:getCivilizationPrestige())
    -- end
    self:setDonateLimit(self:getCivilizationPrestige())
    return self.donateLimit
end

function CivilizationController:setDonateLimit( score )
    self.donateLimit = 0
    local levelData = self:getReputationLevelDatabyPoint(score)
    if levelData then
        self.donateLimit = tonumber(levelData.limit) * (1 + CCCommonUtilsForLua:call("getEffectValueByNum", 2285) / 100)
    end
end

function CivilizationController:getCurCivilizationPrestigeLevel()
    if self:getCivilizationType() == 0 then
        return 0
    end
    if self.m_curLevel == nil then
        local curPrestige = self:getCivilizationPrestige()
        self.m_curLevel = self:getReputaTionLevelByPoint(curPrestige)
    end
    return self.m_curLevel
end

function CivilizationController:getPrestigeDonateInfo()
    local function callBack(data)
        self:setAllCivPrestige(data, true)
    end
    local cmd = PrestigeDonateInfoCmd.create(callBack)
    cmd:send()
end

function CivilizationController:getCivilizationBehaviorLimit()
    return self.allBehaviorPrestigeLimit
end

function CivilizationController:setAllCivPrestige(dict, beInit)
    if dict:objectForKey("civilization_score") then
        local value = dict:valueForKey("civilization_score"):intValue()
        self:setCivilizationScore(tonumber(value))
    end

    if dict:objectForKey("civilizationValueLimit") then
        local value = dict:valueForKey("civilizationValueLimit"):intValue()
        self:setCivilizationValueLimit(tonumber(value))
    end

    if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_skin") then
        if dict:objectForKey("prestigeExp") then
            local value = dict:valueForKey("prestigeExp"):intValue()
            self:setPlayerDonateExp(tonumber(value)) --设置玩家捐献经验
        end

        if dict:objectForKey("prestigeLev") then
            local value = dict:valueForKey("prestigeLev"):intValue()
            self:setPlayerDonateLevel(tonumber(value)) --设置显示玩家捐献等级
        end
    end

    local params = dict:objectForKey("prestiges")
    if not params then
        return
    end
    local tbl = arrayToLuaTable(params)
    -- dump(tbl, " CivilizationController:setAllCivPrestige is: ")
    
    local add = {}

    local curType = self:getCivilizationType()
    for i, info in pairs(tbl) do
        local type = tonumber(info.civilization_type)
        self.allBehaviorPrestigeLimit[type] = tonumber(info.periodic_limit)
        if self.allCivPrestige[type] then
            curPrestige = tonumber(info.civilization_prestige)
            local offset = curPrestige - self.allCivPrestige[type]
            if offset ~= 0 then
                add[type] = offset
            end
            self.allCivPrestige[type] = curPrestige
        else
            self.allCivPrestige[type] = tonumber(info.civilization_prestige)
        end

        if type == curType then
            self:setCivilizationPrestige(self.allCivPrestige[type])

            -- 如果是当前文明的积分，获取一下保存的文明等级信息
            local saveGroupKey = GlobalDataCtr.getUuid().."_updateCivLevel_"..curType
            local saveLevel = cc.UserDefault:getInstance():getStringForKey(saveGroupKey, "")
            local data = self:getReputationLevelDatabyPoint(self.allCivPrestige[type])
            local curLevel = tonumber(data.reputation_level)
            if saveLevel ~= "" then
                if tonumber(saveLevel) < curLevel then
                    local value = CCInteger:create(tonumber(data.reputation_level) or 0)
                    CCSafeNotificationCenter:postNotification("Civilization_group_level_up", value)
                    -- 保存已弹出的等级数据
                    cc.UserDefault:getInstance():setStringForKey(saveGroupKey, data.reputation_level)
                end
            else
                -- 保存已弹出的等级数据
                cc.UserDefault:getInstance():setStringForKey(saveGroupKey, data.reputation_level)
            end

            --设置捐献上限
            self:setDonateLimit(self:getCivilizationPrestige())
        end
    end

    if not beInit and not table_is_empty(add) then
        -- 弹出界面逻辑
        local text = ""
        local data = self:getCivilizationXMLData()
        for type, num in pairs(add) do
            if data[type] then
                local numText = num > 0 and "+"..num or num
                local name = getLang(data[type].name)..getLang("190405") ..":" ..numText
                if text == "" then
                    text = name
                else
                    text = text.."\n"..name
                end
            end
        end
        -- dump(text, "flyHint text is: ")
        LuaController:flyHint("", "", text)
    end
end

function CivilizationController:checkCanDonateItem()
    local result = false
    if self:getCivilizationType() == 0 then
        return false
    end
    local donateLimit = self:getDonateLimit()
    local nowDonate = self:getNowDonate()
    if donateLimit <= nowDonate then
        return false
    end

    if self.donateItemData == nil then
        local xmlDataDonate = CCCommonUtilsForLua:getGroupByKey("reputation_donate")
        if xmlDataDonate == nil then
            MyPrint("CivilizationDetailView xmlData error! ")
            return false
        end
        --cell
        self.donateItemData = {}
        for k,v in pairs(xmlDataDonate) do
            self.donateItemData[tonumber(v.itemid)] = v
        end
    end

    for itemId, v in pairs(self.donateItemData) do
        local toolInfo = ToolController:call("getToolInfoForLua", itemId)
        if toolInfo then
            if toolInfo:call("getCNT") > 0 then
                return true
            end
        end
    end

    return false
end

 function CivilizationController:getBuildingCCBName()
     local ccbName = ""
     local curPrestige = self:getCivilizationPrestige()
     local level = self:getReputaTionLevelByPoint(curPrestige)
     local xmlData = CCCommonUtilsForLua:getGroupByKey("reputation_level")
     for k,v in pairs(xmlData) do
         if tonumber(v.reputation_level) == level then
             ccbName = v.building_ccb
             break
         end
     end
     return ccbName
end

function CivilizationController:getIsTopLevel(point)
    local isTopLevel = false
    local data = self:getReputationLevelDatabyPoint(tonumber(point))
    local allData = self:getReputationGroup()
    if data and allData and allData[#allData] then
        if data.id and allData[#allData].id and tonumber(data.id) == tonumber(allData[#allData].id) then
            isTopLevel = true
        end
    end
    return isTopLevel
end

-- 根据声望等级获取声望名称
function CivilizationController:getCivPrestigeNameByLevel(level)
    local name = ""
    local curData = self:getReputationLevelDatabyLevel(level)
    if curData then
        if curData.value then
            name = getLang(curData.dialog) ..getLang(curData.value)
        else
            name = getLang(curData.dialog)
        end
    end
    MyPrint("CivilizationController:getCivPrestigeNameByLevel",level, name)
    return name
end
-- 根据声望值获取声望名称
function CivilizationController:getCivPrestigeNameByPoint( score )
    local curData = self:getReputationLevelDatabyPoint(score)

    local title = ""
    if curData then
        if curData.value then
            title = getLang(curData.dialog) .. getLang(curData.value)
        else
            title = getLang(curData.dialog)
        end
    end
    return title
end

--根据声望类型获得声望等级（type==0时取所有文明中最大值）
function CivilizationController:getCivPresigeLevelByType(type)
    local level = 0
    if type == 0 then 
        for i = 1, #self.allCivPrestige, 1 do 
            level = math.max(self:getReputaTionLevelByPoint(self.allCivPrestige[i]),level)
        end
    else
        level = self:getReputaTionLevelByPoint(self.allCivPrestige[type])
    end
    return level
    
    -- local m_type = tonumber(type)
    -- MyPrint("CivilizationController:getCivPresigeLevelByType",m_type)
    -- local level = self:getReputaTionLevelByPoint(self.allCivPrestige[m_type])
    -- MyPrint("CivilizationController:getCivPresigeLevelByType",m_type,level)
    -- return level
end

--根据声望等级获取图标
function CivilizationController:getIconNameByLevel( level )
    -- body
    local icon = ""
    local curData = self:getReputationLevelDatabyLevel(level)
    if curData then 
        icon = curData.icon
    end
    return icon
end

--今日已获得文明积分
function CivilizationController:setCivilizationValueLimit( civilizationValueLimit )
    self.m_civilizationValueLimit = tonumber(civilizationValueLimit)
end
function CivilizationController:getCivilizationValueLimit( )
    return self.m_civilizationValueLimit or 0
end

-- 设置文明
function CivilizationController:setRace(type, showType)
    Dprint('CivilizationController:setRace', type, showType)
    local cmd = RaceSettingCmd.create(type, showType)
    cmd:send()
end

function CivilizationController:isSpeicalDonateItem(itemId)
    local speItemArr = {36012490}
    local isSpe = table.find(speItemArr,function(cur)
        return cur == itemId
    end)
    return isSpe
end

return CivilizationController