local DragonSkillSuitControler = class("DragonSkillSuitControler")

local _DragonSkillSuitControlerInstance = nil

function DragonSkillSuitControler.getInstance()
    if not _DragonSkillSuitControlerInstance then
        _DragonSkillSuitControlerInstance = DragonSkillSuitControler.new()
    end
    return _DragonSkillSuitControlerInstance
end


function DragonSkillSuitControler:ctor()
    self.xmlSuitCfg = nil
    self.suitCfgActivitedNumMap = {}
end

function DragonSkillSuitControler:getSuitMaxCfgNum(suitId)
    --加载配置数据
    self:loadSuitCfgById(suitId)
    
    local maxNum = 0
    for k, v in pairs(self.suitCfgActivitedNumMap[suitId]) do
        if tonumber(v.activited_num) > maxNum then
            maxNum = tonumber(v.activited_num)
        end
    end
    return maxNum
end

--所有的套装不同等级的配置都混在了一起，需要筛选出来并以激活数量作为key
function DragonSkillSuitControler:loadSuitCfgById(suitId)
    if self.suitCfgActivitedNumMap[suitId] == nil or next(self.suitCfgActivitedNumMap[suitId]) == nil then
        local tempSuit = {}
        if self.xmlSuitCfg == nil then
            self.xmlSuitCfg = CCCommonUtilsForLua:getGroupByKey("dragon_skill_suit") or {}
        end
        
        for k, v in pairs(self.xmlSuitCfg) do
            if v.dragon_skill_suit_id == suitId then
                tempSuit[k]  = v
            end
        end
        self.suitCfgActivitedNumMap[suitId] = tempSuit
    end
end

function DragonSkillSuitControler:getSuitDataById(suitId)
    --加载配置数据
    self:loadSuitCfgById(suitId)

    if self.suitCfgMap == nil or next(self.suitCfgMap) == nil then
        self.suitCfgMap = {}
        for k, v in pairs(self.suitCfgActivitedNumMap[suitId]) do
            table.insert(self.suitCfgMap, v)
        end
    end
    table.sort(self.suitCfgMap, function (a,b)
        return atoi(a.activited_num) < atoi(b.activited_num)
    end)
    return self.suitCfgMap
end

return DragonSkillSuitControler