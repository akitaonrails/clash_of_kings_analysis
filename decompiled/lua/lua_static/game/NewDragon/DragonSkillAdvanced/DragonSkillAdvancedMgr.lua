-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶功能 信息管理类

local DragonSkillAdvancedMgr = class("DragonSkillAdvancedMgr")
local _DragonSkillAdvancedMgr = _DragonSkillAdvancedMgr or nil
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
function DragonSkillAdvancedMgr.getInstance()
    if not _DragonSkillAdvancedMgr then 
        _DragonSkillAdvancedMgr = DragonSkillAdvancedMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_DragonSkillAdvancedMgr)
    end
    return _DragonSkillAdvancedMgr
end

function DragonSkillAdvancedMgr:purge()
    self.m_dragonGiftTbl = nil
    self.m_allAdvancedData = nil
    self.m_canAdvancedSkill = nil
    self.m_xmlDragonData = nil
end

function DragonSkillAdvancedMgr:checkOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('dragon_skill_advanced')
end

function DragonSkillAdvancedMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function DragonSkillAdvancedMgr:reqResolveSkill( uuid_tbl )
    local arr = CCArray:create()
    for k,v in ipairs(uuid_tbl) do
        arr:addObject(CCString:create(v))
    end
    utils.requestServer("petdragon.resolve.skill",
    {{"uuids", arr}},nil,function ( tbl )
        if tbl.succ == '1' then
            for _,uuid in ipairs(uuid_tbl) do
                DragonController:call("removeDragonSkillInfoByUuid",uuid)
            end
            self:getEvent('onResolveSkillBack'):emit(tbl)
        end
    end)
end

function DragonSkillAdvancedMgr:reqAdvancedSkill( itemId, baseUuid, materialUuid )
    local reqParams = {
        {"materialId", CCString:create(itemId)},
        {"materialA", CCString:create(baseUuid)},
    }
    if not string.isNilOrEmpty(materialUuid) then
        reqParams = {
            {"materialId", CCString:create(itemId)},
            {"materialA", CCString:create(baseUuid)},
            {"materialB", CCString:create(materialUuid)},
        }
    end
    utils.requestServer("petdragon.advanced.skill",reqParams,nil,function ( tbl, params )
        DragonController:call("removeDragonSkillInfoByUuid",baseUuid)
        if not string.isNilOrEmpty(materialUuid) then
            DragonController:call("removeDragonSkillInfoByUuid",materialUuid)
        end
        DragonController:call("initDragonSkill", params)
        self:getEvent('onAdvancedSkillBack'):emit(tbl)
    end)
end

function DragonSkillAdvancedMgr:getLocalXmlData( )
    local skillData = self.m_skillData or {}
    if table.isNilOrEmpty(skillData) then
        local xmlData = luaXmlController:getGroupByKey("dragon_skill")
        if not table.isNilOrEmpty(xmlData) then
            for _,v in pairs(xmlData) do
                if atoi(v.advanced_level) > 0 then
                    table.insert(skillData, v)
                end
            end
        end
        self.m_skillData = skillData
    end
    return skillData
end

--此函数是传入进阶后的itemId
function DragonSkillAdvancedMgr:checkCanAdvancedWithTargetItemId( itemId, ownSkillData )
    local dragonSkills = self:getBaseDragonSkillsWithItemId(itemId, ownSkillData)
    if not table.isNilOrEmpty(dragonSkills) then
        -- 排序下，找到最值得进阶的龙技能
        table.sort(dragonSkills, function(a, b)
            if a.strenLevel ~= b.strenLevel then
                return a.strenLevel > b.strenLevel
            elseif a.level ~= b.level then
                return a.level > b.level
            else
                return a.skillId > b.skillId
            end
        end)
        -- 同种龙技能进阶条件相同，不需要遍历，只判断最符合条件的
        local baseData = dragonSkills[1]
        local xml_id = self.m_canAdvancedSkill[baseData.itemId]
        local xmlData = self.m_allAdvancedData
        local advancedData = xmlData[xml_id]
        return self:checkCanAdvanced(baseData), baseData.skillId
    end
    return false
end

function DragonSkillAdvancedMgr:getAllObtainXmlId()
    local ownSkillItemData = {}
    local ownSkillData = DragonSkillUtils.getAllOwnDragonSkill()
    if not table.isNilOrEmpty(ownSkillData) then
        for k,v in ipairs(ownSkillData) do
            ownSkillItemData[v.itemId] = 1
        end
    end
    return ownSkillItemData, ownSkillData
end

function DragonSkillAdvancedMgr:checkIsDragonGift(item_id)
    local dragonGiftTbl = self.m_dragonGiftTbl or {}
    if table.isNilOrEmpty(dragonGiftTbl) then
        local xmlData = luaXmlController:getGroupByKey("dragon_base")
        for _,v in pairs(xmlData) do
            local giftStr = v.gift
            local giftTbl = string.split(giftStr, "|")
            for _,gift_id in ipairs(giftTbl) do
                table.insert(dragonGiftTbl, gift_id)
            end
        end
        self.m_dragonGiftTbl = dragonGiftTbl
    end
    return table.findVar(dragonGiftTbl, item_id)
end

function DragonSkillAdvancedMgr:getObtainDragonSkillsWithItemId( itemId, ownSkillData )
    local allSkillData = {}
    if not table.isNilOrEmpty(ownSkillData) then
        allSkillData = table.findAll(ownSkillData, function(cur)
            return cur.itemId == itemId
        end)
    end
    return allSkillData
end

function DragonSkillAdvancedMgr:getAdvancedMaterialDragonSkill( self_skill_id, t_quality, t_base_level, t_advanced_level, base_data )
    local allSkillData = {}
    t_advanced_level = t_advanced_level or 0
    local ownSkillData = base_data or DragonSkillUtils.getAllOwnDragonSkill()
    if not table.isNilOrEmpty(ownSkillData) then
        allSkillData = table.findAll(ownSkillData, function(cur)
            return cur.quality == t_quality and cur.skillId ~= self_skill_id
                and string.isNilOrEmpty(cur.ownerId) and cur.belongId == 'all'
                and cur.level >= t_base_level and cur.advancedLevel == t_advanced_level
        end)
    end
    return allSkillData
end

--获取进阶基础龙技能，itemId为进阶龙技能
function DragonSkillAdvancedMgr:getBaseDragonSkillsWithItemId( itemId, ownSkillData )
    local allSkillData = {}
    if not table.isNilOrEmpty(ownSkillData) then
        local xmlData = self.m_allAdvancedData
        if xmlData then
            local base_id = ""
            for _,v in pairs(xmlData) do
                -- 被进阶的技能itemId
                if v.targetSkill == itemId then
                    base_id = v.material
                    break
                end
            end
            if not string.isNilOrEmpty(base_id) then
                allSkillData = table.findAll(ownSkillData, function(cur)
                    return cur.itemId == base_id
                end)
            end
        end
    end
    return allSkillData
end

function DragonSkillAdvancedMgr:initAllAdvancedData()
    if not table.isNilOrEmpty(self.m_allAdvancedData) then
        return
    end
    self.m_allAdvancedData = luaXmlController:getGroupByKey("dragon_advanced")
    if not table.isNilOrEmpty(self.m_allAdvancedData) then
        self.m_canAdvancedSkill = {}
        for k,v in pairs(self.m_allAdvancedData) do
            local strengNum = v.strengNum
            if v["break"] == '1' then
                v.strenTbl = string.split(strengNum,'|')
            else
                v.strenTbl = string.splitNSep(strengNum,';|')
                local baseQLStr = v.qualityAndLevel1
                v.baseQLTbl = string.split(baseQLStr,';')
                local materialQLStr = v.qualityAndLevel2
                v.materialQLTbl = string.split(materialQLStr,';')
            end
            self.m_canAdvancedSkill[v.material] = k
        end
    end
end

function DragonSkillAdvancedMgr:checkIsAdvancedSkill(itemId)
    if table.isNilOrEmpty(self.m_canAdvancedSkill) then
        return false
    end
    return not string.isNilOrEmpty(self.m_canAdvancedSkill[itemId])
end

function DragonSkillAdvancedMgr:getLocalXmlAdvancedData()
    return self.m_allAdvancedData or {}
end

function DragonSkillAdvancedMgr:checkCanAdvanced( baseData )
    if table.isNilOrEmpty(baseData) 
    or table.isNilOrEmpty(self.m_allAdvancedData)
    or table.isNilOrEmpty(self.m_canAdvancedSkill) then
        return false
    end
    local xml_id = self.m_canAdvancedSkill[baseData.itemId]
    if not xml_id then
        return false
    end
    local advancedData = self.m_allAdvancedData[xml_id]
    if not advancedData then
        return false
    end
    local strengNum = advancedData.strengNum
    if advancedData["break"] == '1' then
        --强化满的橙色可突破到金色
        local max_stren_level = luaXmlController:getPropByIdGroup("dragon_skill", baseData.itemId, "boost_level")
        local baseLimit = atoi(max_stren_level) > baseData.strenLevel
        if baseLimit then
            return false
        end
        --道具数量限制
        local goods_id = atoi(advancedData.strenTbl[1])
        local needNum = atoi(advancedData.strenTbl[2])
        local tinfo = ToolController:call("getToolInfoForLua", goods_id)
        if tinfo == nil then
            return false
        end
        if tinfo:call("getCNT") < needNum then
            return false
        end
        return true
    else
        --进阶基础龙技能等级限制
        local baseLimit = atoi(advancedData.baseQLTbl[1]) > baseData.quality or atoi(advancedData.baseQLTbl[2]) > baseData.level
        if baseLimit then
            return false
        end
        --道具数量限制
        local goods_id = atoi(advancedData.strenTbl[baseData.strenLevel+1][1])
        local needNum = atoi(advancedData.strenTbl[baseData.strenLevel+1][2])
        local tinfo = ToolController:call("getToolInfoForLua", goods_id)
        if tinfo == nil then
            return false
        end
        if tinfo:call("getCNT") < needNum then
            return false
        end
        --进阶材料限制
        local selfSkillId = baseData.skillId
        local limitQuality = atoi(advancedData.materialQLTbl[1])
        local limitLevel = atoi(advancedData.materialQLTbl[2])
        local allData = DragonController:call("getDragonSkillVector")
        if allData == nil or type(allData) ~= "table" then
            return false
        end
        for _,cur in pairs(allData) do
            if cur:call("getQuality") == limitQuality and cur:call("getUuid") ~= selfSkillId
            and string.isNilOrEmpty(cur:call("getOwnerId")) and cur:call("getBelongId") == 'all'
            and cur:call("getLevel") >= limitLevel then
                return true
            end
        end
    end
end

function DragonSkillAdvancedMgr:getAllDragonInfo()
    local xmlDragonData = self.m_xmlDragonData
    if table.isNilOrEmpty(xmlDragonData) then
        xmlDragonData = luaXmlController:getGroupByKey("dragon_base")
        self.m_xmlDragonData = xmlDragonData
    end
    return xmlDragonData
end

return DragonSkillAdvancedMgr