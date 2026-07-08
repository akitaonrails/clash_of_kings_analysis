local StarFieldEffectModel = class("StarFieldEffectModel")

function StarFieldEffectModel:ctor()
    self.effects = {}
    self.effect_of_groups = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_star_field_effect")
    for k,v in pairs(xmlData) do
        local nt = deepcopy(v)
        nt.effect_group = tonumber(nt.effect_group)
        nt.power = tonumber(nt.power)
        nt.level = tonumber(nt.level)
        if nt.effect_value then
            nt.effect_value = tonumber(nt.effect_value)
        end
        self.effects[nt.id] = nt
        if not self.effect_of_groups[nt.effect_group] then
            self.effect_of_groups[nt.effect_group] = {}
        end
        self.effect_of_groups[nt.effect_group][nt.level] = nt
    end
end

function StarFieldEffectModel:getStarEffectGroup(effectGroupId)
    return self.effect_of_groups[effectGroupId]
end

function StarFieldEffectModel:getStarEffectForLevel(effectGroupId, level)
    return self.effect_of_groups[effectGroupId][level]
end

return StarFieldEffectModel