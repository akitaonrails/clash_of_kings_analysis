local StarBaseModel = class("StarBaseModel")

function StarBaseModel:ctor()
    self.bases = {}
    self.fieldGroups = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_star_base")
    for k,v in pairs(xmlData) do
        local nt = deepcopy(v)
        nt.upgrade_distance = tonumber(nt.upgrade_distance)
        nt.upgrade_brightness = tonumber(nt.upgrade_brightness)
        nt.position = ccp(tonumber(nt.position_x), tonumber(nt.position_y))
        nt.position_x = nil
        nt.position_y = nil
        nt.maxlevel = tonumber(nt.maxlevel)
        nt.color = tonumber(nt.color)
        nt.upgrade_speed = tonumber(nt.upgrade_speed)
        nt.line = v.line and string.split(v.line,":") or {}
        self.bases[v.id] = nt
        if not self.fieldGroups[nt.star_field_id] then
            self.fieldGroups[nt.star_field_id] = {}
        end
        self.fieldGroups[nt.star_field_id][nt.id] = nt
    end
end

function StarBaseModel:getStarFieldStars(id)
    return self.fieldGroups[id]
end

function StarBaseModel:getStarBaseConfig(starBaseId)
    return self.bases[starBaseId]
end

return StarBaseModel