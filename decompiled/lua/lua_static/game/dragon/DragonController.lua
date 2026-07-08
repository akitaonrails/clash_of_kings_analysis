-- DragonController = DragonController or {}


function DragonController:getDragonSkillDescValue(skillId, level, withPer, point2f)
    local retDict = CCCommonUtilsForLua:call("getPropDictByIdGroup","dragon_skill", tostring(skillId))
    if retDict == nil then
        return 0
    end
    local groupDict = dictToLuaTable(retDict)
    local initLevel = tonumber(groupDict.init_lv) or 0
    local baseNum = tonumber(groupDict.desc_num) or 0
    local addNum = tonumber(groupDict.desc_num_add) or 0
    if not string.isNilOrEmpty(groupDict.maxlv) and skillId ~= "4906101" then
        level = math.min(level, atoi(groupDict.maxlv))
    end
    local ret = baseNum + addNum * math.max(0, level - initLevel)
    if point2f then
        ret = string.pointNf(ret, 2)
    end
    if withPer and CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", tostring(skillId), "desc_num_percent") == "1" then
        ret = ret.."%"
    end
    return ret
end

function DragonController:showGetDragonMethodViewByBaseId(baseId)
    -- 龙来源跳转
    local str = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", baseId, "reputation_condition")
    if string.isNilOrEmpty(str) then
        -- local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", baseId)
        local getMethodId = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_base", baseId, "egg_id")
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:addPopupView(ItemGetMethodView:create(getMethodId))
    else
        local t = string.split(str, ";")
        local needType = math.tonumber(t[1])
        local curType = CivilizationController:getCivilizationType()
        if curType ~= needType then
            CivilizationController:fireCommonEvent("openRaceSettingViewForLua",needType)
        else
            CivilizationController:fireCommonEvent("openPrestigeMainView")
        end       
    end
end

function DragonController:getDragonSkillDesc(descDialog, value, skillId)
    local baseCfg = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "base")
    local baseData = string.split(baseCfg,"|")
    local effectId = ""
    if #baseData > 0 then
        for i, v in ipairs(baseData) do
            -- body
            local temp = string.split(v,";")
            if effectId ~= "" then
                effectId = effectId .. ";"
            end
            effectId = effectId..temp[1]
        end
    end

    local curStr = atoi(string.gsub(value,"%%",""))
    local curStrFormat = curStr == math.floor(curStr) and '%0d' or nil

    local subStr = DataController.LuaEffectController:getEffectFormatStr(effectId, curStr, curStrFormat)
    local skillDesc = descDialog .. tostring(subStr)
    return skillDesc
end

-- 龙技能战力
function DragonController:getDragonSkillPower(skillId, starLv, skillLv)
	local summary = PowerCtrl:getInstance():getSummary("Single_DragonSkill")
	local power = summary:summaryDragonSkill(skillId, starLv, skillLv)
	return power
end

--单个龙战力
function DragonController:getSingleDragonPower(dragonInfo)
    local totalPower = 0
    if not dragonInfo then
        return totalPower
    end

    local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Single_Dragon", "formulaIds")
    if summary_data == "" then
        return 0
    end
    
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local summary_data_ids = string.split(summary_data, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_DragonBase" then --龙单体战力
            power1 = 0
        elseif value == "WithDragon_DragonSkill" then --龙技能战力
            local dragonSkill = dragonInfo:call("getSkill")
            local dragonUuid = dragonInfo:call("getUuid")
            local dragonLevel = dragonInfo:call("getLevel")
            local skillTable = string.split(dragonSkill, "|")
            for i=1,#skillTable do
                local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i])
                if skillInfo ~= nil then
                    local idx = skillInfo and skillInfo:call("getIndex") or 0
                    local skillUnlockLevel = DragonController:call("getDragonSkillUnlockLevel", dragonUuid, idx)
                    if dragonLevel >= skillUnlockLevel then --技能已经解锁
                        local SPECIAL_INDEX = 7
                        local FOREVER_INDEX = 9--第10个技能槽永久槽位
                        local isAdd = true
                        if idx == SPECIAL_INDEX then --特殊需要激活的技能
                            local leftTime = dragonInfo and (dragonInfo:call("getSkill8EndTime") - getTimeStamp()) or 0
                            if leftTime <= 0 then
                                isAdd = false
                            end
                        elseif idx == FOREVER_INDEX then --需要花钱永久解锁的技能
                            local isForeverUnlock = dragonInfo:call("getSkill9EndTime") == 0
                            if not isForeverUnlock then
                                isAdd = false
                            end
                        end

                        if isAdd then
                            local skillId = ""
                            local skillLevel = 1
                            local strenLevel = 0

                            if skillInfo then
                                skillId = skillInfo:call("getItemId")
                                skillLevel = skillInfo:call("getLevel")
                                strenLevel = skillInfo:call("getStrenLevel")
                            end
                            power2 = power2 + self:getDragonSkillPower(skillId, strenLevel, skillLevel)
                        end
                    end
                end
            end
        elseif value == "WithDragon_DragonSpell" then --龙语秘典战力
            local dragonSpellBook =  dragonInfo:call('getDragonSpellBook')
            if dragonSpellBook ~= "" then
                local model = DLSCodeController:getInstance():getModel()
                local arrPageData = model:getOneBookPageInfo(dragonSpellBook)
                power3 = DLSCodeController:getInstance():getOneDSLPower(arrPageData)
            end
        end
    end

    totalPower = power1 + power2 + power3
    return totalPower
end