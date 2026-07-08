local HeroSkinManager = class("HeroSkinManager")
local HeroManager = require("game.hero.HeroManager")

HeroSkinState = {
    Free = 0,  --未穿戴
    EquipOn = 1, --穿戴
    UnActive = 2, --未激活
}

local _instance = nil

function HeroSkinManager.getInstance()
    if not _instance then
        _instance = HeroSkinManager.new()
    end
    return _instance
end

function HeroSkinManager:ctor()
    self.heroSkinMap = {}
    self.heroSkinList = {}
    self.m_skinData = {}
end

function HeroSkinManager:initData(data)
    -- dump(data, "HeroSkinManager:initData")
    for i, v in ipairs(data or {}) do
        local skinMap = {}
        if not self.m_skinData then
            self.m_skinData = {}
        end
        for _, skin in ipairs(v.skins or {}) do
            skinMap[skin.skinId] = skin
            self.m_skinData[skin.skinId] = skin
        end
        self.heroSkinMap[v.id] = skinMap 
    end

    self.heroSkinList = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("hero_avatar_chuzheng")
    for k, v in ipairs4ScatteredT(xmlData) do
        if v.avatar_on == "1" then
            self.heroSkinList[v.hero_id] = self.heroSkinList[v.hero_id] or {}
            table.insert(self.heroSkinList[v.hero_id], v)

            if not self.heroSkinMap[v.hero_id] then
                self.heroSkinMap[v.hero_id] = {}
            end

            if not self.heroSkinMap[v.hero_id][v.id] then
                self.heroSkinMap[v.hero_id][v.id] = {
                    skinId = v.id,
                    endTime = 0,
                    state = HeroSkinState.UnActive,
                }
            end
        end
    end
end

--
function HeroSkinManager:fireCommonEvent( key, data )
    Dprint("HeroSkinManager:fireCommonEvent", key)
    if key == "isShowHint" then
        if self:isShowHint() then
            data:setObject(CCString:create('1'), "isHint")
        else
            data:setObject(CCString:create('0'), "isHint")
        end
    elseif key == "isHeroEquipSkin" then
        local _heroId = data:valueForKey("heroId"):getCString()
        if self:hasEquipSkin(_heroId) then
            data:setObject(CCString:create('1'), "isEquip")
            data:setObject(CCString:create("_"..self:getEquipSkin(_heroId)), "skinId")
        else
            data:setObject(CCString:create('0'), "isEquip")
        end
    end
end 

--【Awen】是否显示提示 
function HeroSkinManager:isShowHint( heroId )
    if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng") then
        -- dump(self.heroSkinMap, "HeroSkinManager:fireCommonEvent isShowHint")
        if heroId then
            local heroInfo = HeroManager.getHeroInfoById(heroId)
            if heroInfo and heroInfo.obtain then
                local _skinMap = self.heroSkinMap[heroId]
                if _skinMap then
                    for k, v in ipairs4ScatteredT(_skinMap) do
                        if atoi(v.state) == HeroSkinState.UnActive then
                            if cc.UserDefault:getInstance():getBoolForKey("heroSkinHint"..heroId, true) then
                                return true
                            end
                        end
                    end
                end
            end
        else
            for k,v in pairs(self.heroSkinMap) do
                local heroInfo = HeroManager.getHeroInfoById(k)
                if heroInfo and heroInfo.obtain then
                    for kk, vv in ipairs4ScatteredT(v) do
                        if atoi(vv.state) == HeroSkinState.UnActive then
                            if cc.UserDefault:getInstance():getBoolForKey("heroSkinHint"..k, true) then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end

    return false
end

--【Awen】设置英雄提示状态
function HeroSkinManager:setSkinHint( heroId, status )
    Dprint("HeroSkinManager:setSkinHint", heroId, status)
    if heroId then
        cc.UserDefault:getInstance():setBoolForKey("heroSkinHint"..heroId, status)
    end
end

--英雄是否显示时装
function HeroSkinManager:isHeroShowSkin(heroId)
    if self.heroSkinList[heroId] then
        return #self.heroSkinList[heroId] > 0 
    end
    return false
end

--英雄是否穿戴时装
function HeroSkinManager:hasEquipSkin(heroId)
    local skinMap = self.heroSkinMap[heroId]
    if skinMap then
        for k, v in ipairs4ScatteredT(skinMap) do
            if atoi(v.state) == HeroSkinState.EquipOn then
                return true
            end
        end
    end

    return false
end

--英雄所穿时装id
function HeroSkinManager:getEquipSkin(heroId)
    local skinMap = self.heroSkinMap[heroId]
    if skinMap then
        for k, v in ipairs4ScatteredT(skinMap) do
            if atoi(v.state) == HeroSkinState.EquipOn then
                return v.skinId
            end
        end
    end
end

--英雄所穿时装技能id
function HeroSkinManager:getEquipSkinSkill(skinId)
    return self.m_skinData[skinId] or {}
end

--是否有激活的道具
function HeroSkinManager:getActiveItems(skinId)
    local items = {}
    local status = CCCommonUtilsForLua:getPropByIdGroup("hero_avatar_chuzheng", skinId, "status_id")
    local slots = splitString(status, ";")
    for _, statusId in ipairs(slots) do
        local itemId = CCCommonUtilsForLua:getPropByIdGroup("status", statusId, "itemId")
        local tinfo = ToolController:call("getToolInfoForLua", atoi(itemId))
        if tinfo and tinfo:call("getCNT") > 0 then
            table.insert(items, itemId)
        end
    end

    return items
end

function HeroSkinManager:getHeroSkinMap(heroId)
    return self.heroSkinMap[heroId] or {}
end

function HeroSkinManager:getHeroSkinList(heroId)
    if CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng") then
        return self.heroSkinList[heroId] or {}
    else
        return {}
    end
end

function HeroSkinManager:updateHeroSkinMap(heroId)
    local skinMap = self.heroSkinMap[heroId]
    if skinMap then
        local nowTime = GlobalData:call("getTimeStamp")
        for k, v in ipairs4ScatteredT(skinMap) do
            if atoi(v.endTime) >= 0 and atoi(v.endTime) < nowTime and atoi(v.state) == HeroSkinState.EquipOn then
                v.state = HeroSkinState.UnActive
                CCSafeNotificationCenter:postNotification("HeroSkinView:refreshView") 
                break
            end
        end
    end
end

function HeroSkinManager:activeSkin(data)
    if data then
        local skinMap = self.heroSkinMap[data.heroId]
        --脱下已穿戴的
        for k, v in pairs(skinMap) do
            if atoi(skinMap[k].state) == HeroSkinState.EquipOn then
                skinMap[k].state = HeroSkinState.Free
            end
        end
        --激活的默认穿戴
        skinMap[data.skinId] = {
            skinId = data.skinId,
            endTime = data.endTime,
            state = HeroSkinState.EquipOn,
        }
        --皮肤技能
        if data.skins then
            if not self.m_skinData then
                self.m_skinData = {}
            end
            for i,v in ipairs(data.skins) do
                self.m_skinData[v.skinId] = v
            end
        end
        CCSafeNotificationCenter:postNotification("CommonUseItemCell:removeWaitInterface") 
        CCSafeNotificationCenter:postNotification("CommonUseItemView:refreshView") 
        CCSafeNotificationCenter:postNotification("HeroSkinView:refreshView") 
    end
end

function HeroSkinManager:equipSkin(heroId, skinId)
    local HeroSkinEquipCmd = require("game.command.HeroSkinEquipCmd")
    local equipCmd = HeroSkinEquipCmd.create(heroId, skinId)
    equipCmd:send()
end

function HeroSkinManager:equipSkinDone(data)
    if data then
        local skinMap = self.heroSkinMap[data.heroId]
        for k, v in pairs(skinMap) do
            if atoi(skinMap[k].state) == HeroSkinState.EquipOn then
                skinMap[k].state = HeroSkinState.Free
            end
        end
        -- -1表示经典
        if data.skinId ~= "-1" then
            skinMap[data.skinId].state = HeroSkinState.EquipOn
        end
        --皮肤技能
        if data.skins then
            if not self.m_skinData then
                self.m_skinData = {}
            end
            for i,v in ipairs(data.skins) do
                self.m_skinData[v.skinId] = v
            end
        end
        CCSafeNotificationCenter:postNotification("HeroSkinView:refreshView") 
    end
end

function HeroSkinManager:updateHeroSkinData(tbl)
    if tbl.generalId and tbl.skinId then
        if table.isNilOrEmpty(self.heroSkinMap[tbl.generalId]) then
            self.heroSkinMap[tbl.generalId] = {}
        end

        if table.isNilOrEmpty(self.heroSkinMap[tbl.generalId][tbl.skinId]) then
            self.heroSkinMap[tbl.generalId][tbl.skinId] = {}
        end

        self.heroSkinMap[tbl.generalId][tbl.skinId] = {
            skinId = tbl.skinId,
            endTime = -1,
            state = self:hasEquipSkin(tbl.generalId) and HeroSkinState.Free or HeroSkinState.EquipOn,
        }        
    end
end

function HeroSkinManager:purge()
    _instance = nil
end

return HeroSkinManager