--[[ 
    14级天使兵控制器
    @author: Awen
    @date: 2020-08-07
 ]]
local AngelArmyController = class("AngelArmyController")
local instance = instance or nil

--大天使幸运日 造兵打折
local AngelActId = "57610"

-- 14兵的类型
SpecialArmyGroup = {
    NOT_SPECIAL = 0, -- 不属于14兵
    ANGEL_ARMY = 1,  -- 天使兵
    NIGHT_ARMY = 2,  -- 永夜兵
}

SpecialArmyGroupArr = {
    SpecialArmyGroup.ANGEL_ARMY,
    SpecialArmyGroup.NIGHT_ARMY,
}

-------------------------------------------
-- 解锁14级兵：天使兵
local AngelArmyUnlockCmd = class("AngelArmyUnlockCmd", LuaCommandBase)
function AngelArmyUnlockCmd.req()
	local ret = AngelArmyUnlockCmd.new()
    ret:initWithName("angelArmy.unlock")
    ret:send()
end

function AngelArmyUnlockCmd:handleReceive(dict)
    local data, _ = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

    AngelArmyController.getInstance():ackUnlock(data)
	return true
end

-- 出征中设置天使兵
local AngelArmyMarchCmd = class("AngelArmyMarchCmd", LuaCommandBase)
function AngelArmyMarchCmd.req(armyId)
	local ret = AngelArmyMarchCmd.new()
    ret:initWithName("angelArmy.setMarchArmy")
    ret:putParam("armyId", CCString:create(armyId))
    ret:send()
end

function AngelArmyMarchCmd:handleReceive(dict)
    local data, _ = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

	return true
end

-- 守城设置天使兵
local AngelArmyDefCityCmd = class("AngelArmyDefCityCmd", LuaCommandBase)
function AngelArmyDefCityCmd.req(armyId)
	local ret = AngelArmyDefCityCmd.new()
    ret:initWithName("angelArmy.setDefCityArmy")
    ret:putParam("armyId", CCString:create(armyId))
    ret:send()
end

function AngelArmyDefCityCmd:handleReceive(dict)
    local data, _ = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

	return true
end

-- 编队中设置天使兵
local AngelArmyFormatCmd = class("AngelArmyFormatCmd", LuaCommandBase)
function AngelArmyFormatCmd.req(index, armyId)
	local ret = AngelArmyFormatCmd.new()
    ret:initWithName("angelArmy.setFormationArmy")
    ret:putParam("id", CCInteger:create(atoi(index)))
    ret:putParam("armyId", CCString:create(armyId))
    ret:send()
end

function AngelArmyFormatCmd:handleReceive(dict)
    local data, _ = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

	return true
end

-- 重置天使兵设置，type：0-出征，1-守城
local AngelArmyResetCmd = class("AngelArmyResetCmd", LuaCommandBase)
function AngelArmyResetCmd.req(type)
	local ret = AngelArmyResetCmd.new()
    ret:initWithName("angelArmy.resetSet")
    ret:putParam("type", CCInteger:create(atoi(type)))
    ret:send()
end

function AngelArmyResetCmd:handleReceive(dict)
    local data, _ = self:parseMsg(dict)
    if (type(data) == "boolean") then
        return data
    end

	return true
end

-------------------------------------------
function AngelArmyController.getInstance()
    if not instance then 
        instance = AngelArmyController.new() 
    end
    return instance
end

function AngelArmyController:ctor()
    self.luckyAngelMap = {}
    self:initArmyGroup()
end

function AngelArmyController:updateLuckyAngelMap(data)
    for _, army in ipairs(data) do
        self.luckyAngelMap[army.id] = atoi(army.num)
    end

    CCSafeNotificationCenter:postNotification("msg.lucky.angel")
end

function AngelArmyController:initConfig(dataConfig)
    if dataConfig then
        local item = dataConfig:objectForKey("angel_army")
        if item then
            item = dictToLuaTable(item)
            self.k1_unlockLevel = item.k1   --解锁等级
            self.k2_unlockItems = item.k2   --解锁道具列表：36005606;10000|200065;10000
        end
    end
end

function AngelArmyController:fireEventRef(key, dict)
    if key == "init" then
        if dict:objectForKey("angelArmy") then
            local data = dictToLuaTable(dict:objectForKey("angelArmy"))

            self.unlocked = data.unlocked
            -- self.marchArmy = data.marchSet
            if isFunOpenByKey("14army_attack_anyway") then
                self.defArmy = {}
                local tempVec = string.split(data.defSet, ";")
                for _, armyId in ipairs(tempVec) do
                    self.defArmy[armyId] = true
                end
            else
                self.marchArmy = {}
                local tempVec = string.split(data.marchSet, ";")
                for _, armyId in ipairs(tempVec) do
                    local group = self:getSpecialArmyGroup(armyId)
                    if group ~= SpecialArmyGroup.NOT_SPECIAL then
                        self.marchArmy[group] = armyId
                    end
                end
                
                -- self.defArmy = data.defSet
                self.defArmy = {}
                tempVec = string.split(data.defSet, ";")
                for _, armyId in ipairs(tempVec) do
                    local group = self:getSpecialArmyGroup(armyId)
                    if group ~= SpecialArmyGroup.NOT_SPECIAL then
                        self.defArmy[group] = armyId
                    end
                end
            end

            if data.luckyAngel then
                self:updateLuckyAngelMap(data.luckyAngel)
            end
            if self:isUnlock() then
                local buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
                CCSafeNotificationCenter:postNotification("MSG_REFRESH_BUILD", CCString:create(buildId))
            end
        end
    elseif key == "isUnlock" then
        if self:isUnlock() then
            local raceType = CCCommonUtilsForLua:call("RACETYPE")
            if raceType == RACE_TYPE_LONG_YI then
                raceType = 2
            end
            local sfName = string.format("pic439000_%d_6.png", raceType)
            local sf = CCLoadSprite:call("getSF", sfName)
            if sf then
                dict:setObject(CCString:create("1"), "unlock")
                return
            end
        end

        dict:setObject(CCString:create("0"), "unlock")
    elseif key == "openSettingView" then
        local type = dict:valueForKey("type"):intValue()
        local index = dict:valueForKey("index"):intValue()
        self:openSettingView(type, index)
    end
end

function AngelArmyController:isUnlock()
    return (isFunOpenByKey("angel_army") or isFunOpenByKey("night_army")) and atoi(self.unlocked) > 0
end

function AngelArmyController:getUnlockLevel()
    return tonumber(self.k1_unlockLevel) or 30
end

function AngelArmyController:getUnlockItems()
    return self.k2_unlockItems or "36005606;10000|200065;10000"
end

-- type：1-出征 2-守城 3-编队 4-巅峰竞技场
function AngelArmyController:getSettingArmy(type)
    return self:getSettingArmyByGroup(type, SpecialArmyGroup.ANGEL_ARMY)
    -- if type == 1 then
    --     return self.marchArmy
    -- elseif type == 2 then
    --     return self.defArmy
    -- elseif type == 3 then
    --     return self.formatArmy
    -- elseif type == 4 then
    --     return self.pinnacleArmy
    -- end
end

function AngelArmyController:getSettingArmyByGroup(type, group)
    if type == 1 then
        return self.marchArmy and self.marchArmy[group] or nil
    elseif type == 2 then
        return self.defArmy and self.defArmy[group] or nil
    elseif type == 3 then
        return self.formatArmy and self.formatArmy[group] or nil
    elseif type == 4 then
        return self.pinnacleArmy and self.pinnacleArmy[group] or nil
    end
end

function AngelArmyController:isArmySelected(type, armyId)
    if type == 2 then
        return self.defArmy and self.defArmy[armyId]
    end
    return false
end

function AngelArmyController:initArmyGroup()
    -- 根据 group字段 区分14级兵的类型，对应 SpecialArmyGroup
    self.m_armyGroupMap = {}
    local angel_army = CCCommonUtilsForLua:call("getPropByIdGroup", "building", tostring(FUN_BUILD_NEWARMY), "angel_army")
    for _,v in ipairs(string.split(angel_army, "|") or {}) do
        local list = string.split(v, ";")
        if #list >= 2 then
            self.m_armyGroupMap[list[2]] = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", list[2], "group"))
        end
    end

    local night_army = CCCommonUtilsForLua:call("getPropByIdGroup","building", tostring(FUN_BUILD_NEWARMY), "night_army")
    for _,v in ipairs(string.split(night_army, "|") or {}) do
        local list = string.split(v, ";")
        if #list >= 2 then
            self.m_armyGroupMap[list[2]] = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", list[2], "group"))
        end
    end
end

function AngelArmyController:getSpecialArmyGroup(armyId)
    -- 根据 group字段 区分14级兵的类型，对应 SpecialArmyGroup
    return self.m_armyGroupMap[armyId] or SpecialArmyGroup.NOT_SPECIAL
end

function AngelArmyController:setMarchArmyByGroup(group, armyId)
    if not self.marchArmy then
        self.marchArmy = {}
    end

    if group then
        if self.marchArmy[group] == armyId then
            self.marchArmy[group] = nil
            -- 如果全空，调用 Reset
            if table.isNilOrEmpty(self.marchArmy) then
                AngelArmyResetCmd.req(0)
                return
            end
        else
            self.marchArmy[group] = armyId
        end
        
        local armyData = {}
        for _, groupIdx in ipairs(SpecialArmyGroupArr) do
            if self.marchArmy[groupIdx] and self.marchArmy[groupIdx] ~= "" then
                table.insert(armyData, self.marchArmy[groupIdx])
            end
        end
        AngelArmyMarchCmd.req(table.concat(armyData, ";"))
    end
end

function AngelArmyController:setDefArmyByGroup(group, armyId)
    if not self.defArmy then
        self.defArmy = {}
    end

    if isFunOpenByKey("14army_attack_anyway") then
        if self.defArmy[armyId] then
            self.defArmy[armyId] = false
        else
            self.defArmy[armyId] = true
        end

        local armyData = {}
        for k,v in pairs(self.defArmy or {}) do
            if v and not string.isNilOrEmpty(k) then
                table.insert(armyData, k)
            end
        end
        if table.isNilOrEmpty(armyData) then
            LuaController:flyHint("", "", getLang("370014"))
            return
        end
        AngelArmyDefCityCmd.req(table.concat(armyData, ";"))
    else
        if group then
            if self.defArmy[group] == armyId then
                self.defArmy[group] = nil
                -- 如果全空，调用 Reset
                if table.isNilOrEmpty(self.defArmy) then
                    AngelArmyResetCmd.req(0)
                    return
                end
            else
                self.defArmy[group] = armyId
            end
            
            local armyData = {}
            for _, groupIdx in ipairs(SpecialArmyGroupArr) do
                if self.defArmy[groupIdx] and self.defArmy[groupIdx] ~= "" then
                    table.insert(armyData, self.defArmy[groupIdx])
                end
            end
            if table.isNilOrEmpty(armyData) then
                LuaController:flyHint("", "", getLang("370014"))
                return
            end
            AngelArmyDefCityCmd.req(table.concat(armyData, ";"))
        end
    end
end

function AngelArmyController:setFormatArmyByGroup(group, index, armyId)
    if not self.formatArmy then
        self.formatArmy = {}
    end

    if group then
        if self.formatArmy[group] == armyId then
            return
        end
        
        self.formatArmy[group] = armyId
        TroopsController:call("setFormatSpecialArmyId", index, armyId, group)

        local armyData = {}
        for _, groupIdx in ipairs(SpecialArmyGroupArr) do
            local armyId = TroopsController:call("getFormatSpecialArmyIdByIndex", index, groupIdx)
            if armyId and armyId ~= "" then
                table.insert(armyData, armyId)
            end
        end
        AngelArmyFormatCmd.req(index, table.concat(armyData, ";"))
    end
end

function AngelArmyController:setSettingArmy(type, armyId, index)
    -- type：1-出征 2-守城 3-编队 4-巅峰竞技场
    local group = self:getSpecialArmyGroup(armyId)
    if type == 1 then
        self:setMarchArmyByGroup(group, armyId)
    elseif type == 2 then
        self:setDefArmyByGroup(group, armyId)
    elseif type == 3 then
        self:setFormatArmyByGroup(group, index, armyId)
    elseif type == 4 then
        self:setPinnacleArmyByGroup(group, armyId)
    end
    CCSafeNotificationCenter:postNotification("AngelArmySettingView:refreshView")
end

function AngelArmyController:setPinnacleArmyByGroup(group, armyId)
    -- 巅峰竞技场专用
    if not self.pinnacleArmy then
        self.pinnacleArmy = {}
    end

    if string.isNilOrEmpty(armyId) then
        self.pinnacleArmy[group] = nil
    else
        self.pinnacleArmy[group] = armyId
    end
end

function AngelArmyController:setFormatArmy(group, armyId)
    if not self.formatArmy then
        self.formatArmy = {}
    end

    self.formatArmy[group] = armyId
end

function AngelArmyController:resetFormatArmy()
    self.formatArmy = {}
end

function AngelArmyController:openSettingView(type, index)
    local view = nil
    if isFunOpenByKey("night_army") then
        view = Drequire("game.army.angel.AngelArmySettingView_v2").create(type, index)
    else
        view = Drequire("game.army.angel.AngelArmySettingView").create(type, index)
    end
    PopupViewController:addPopupView(view)
end

function AngelArmyController:openUnlockView(data)
    local view = Drequire("game.army.angel.AngelArmyUnlockView").create(data)
    PopupViewController:addPopupInView(view)
end

function AngelArmyController:reqUnlock(buildingKey)
    self.buildingKey = buildingKey
    AngelArmyUnlockCmd.req()
end

function AngelArmyController:ackUnlock(data)
    self.unlocked = 1

    -- 同步道具
    for _,v in ipairs(data.itemArray or {}) do
        local info = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
        if info then
            info:call("setCNT", atoi(v.count))
        end
    end

    CCSafeNotificationCenter:postNotification("MSG_REFRESH_BUILD", CCString:create(self.buildingKey))
    local scene = ImperialScene:call("getInstance")
    if scene then 
        scene:call("onResetBuild", atoi(self.buildingKey), true);
    end
    PopupViewController:call("removeAllPopupView")
end

function AngelArmyController:openView(buildingKey)

    if not isFunOpenByKey("changeTarnAngel") then
        local view = Drequire("game.Glory6.Glory6NewArmyTrainView"):create(buildingKey, true)
        PopupViewController:addPopupInView(view)
    end 
end

function AngelArmyController:jumpView()
    -- 跳转到召唤天使兵
    local buildKey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
    if buildKey == 0 then
        LuaController:flyHint("", "", getLang("138666"))  --138666=等级不足
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", buildKey)
    if not buildInfo then
        LuaController:flyHint("", "", getLang("138666"))  --138666=等级不足
        return
    end
    PopupViewController:call("removeAllPopupView")
   
    if isFunOpenByKey("angel_army") or isFunOpenByKey("night_army") then
        if self:isUnlock() then
           -- local buildKey = FunBuildController:call("getMaxLvBuildByType", )
            --self:openView(buildKey)
             FunBuildController:call("moveToBuildByBuildType", FUN_BUILD_BARRACK1)
        else 
             FunBuildController:call("moveToBuildByBuildType", FUN_BUILD_NEWARMY)

            if buildInfo:getProperty("level") >= self:getUnlockLevel() then
                self:openUnlockView({key = buildKey, items = self:getUnlockItems()})
            else
                LuaController:flyHint("", "", getLang("138666"))  --138666=等级不足
            end
        end
    end
end

function AngelArmyController:isLuckyAngelOpen()
    local actObj = ActivityController:call("getActObj", AngelActId)
    if actObj then
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        local now = getWorldTime()
        return startTime <= now and now <= endTime, endTime - now
    end

    return false
end

function AngelArmyController:getLuckyActLimit()
    return atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", AngelActId, "para1"))
end

function AngelArmyController:getLuckyActRate(armyId)
    local open, left = self:isLuckyAngelOpen()
    if open and left > 0 then
        local limit = self:getLuckyActLimit()
        local now = atoi(self.luckyAngelMap[armyId])
        if now < limit then
            local rate = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", AngelActId, "para2"))
            return rate / 100
        end
    end

    return 1
end

function AngelArmyController:getLuckyAngelCnt(armyId)
    local produced = atoi(self.luckyAngelMap[armyId])
    local limit = self:getLuckyActLimit()
    if produced > limit then
        return limit
    else
        return produced
    end
end

function AngelArmyController:purge()
    self.k1_unlockLevel = nil
    self.k2_unlockItems = nil
    self.unlocked = nil
    self.luckyAngelMap = {}
end

return AngelArmyController
