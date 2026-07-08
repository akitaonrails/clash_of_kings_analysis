local StarFieldModel = class("StarFieldModel")

function StarFieldModel:ctor()
    self.groups = {}
    self.groupItemCount = {}
    self.items = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_star_field")
    for k,v in pairs(xmlData) do
        v.group = tonumber(v.group)
        v.effect_group = tonumber(v.effect_group)
        v.maxlevel = tonumber(v.maxlevel)
        v.weight = tonumber(v.weight)
        local group = v.group
        if not self.groups[group] then
            self.groups[group] = {}
            self.groupItemCount[group] = 0
        end
        local id = v.id
        self.groups[group][id] = v
        self.groupItemCount[group] = self.groupItemCount[group] + 1
        self.items[id] = v
    end

    self.groupSortedKeys = {}
    for k,v in pairs(self.groups) do
        local sortedKeys = self:calcSortedKeysForGroup(v)
        self.groupSortedKeys[k] = sortedKeys
    end
end

function StarFieldModel:calcSortedKeysForGroup(groupData)
    local keys = {}
    for k,_ in pairs(groupData) do
        table.insert(keys, k)
    end

    table.sort(keys, function(a, b)
        return tonumber(a) < tonumber(b)
    end)
    return keys
end

function StarFieldModel:getGroupById(id)
    return self.groups[id], self.groupSortedKeys[id]
end

function StarFieldModel:getNextFieldId(currFieldId, reverse)
    local keys = self.groupSortedKeys[self.items[currFieldId].group]
    for k,v in pairs(keys) do
        if v == currFieldId then
            local index = reverse and k - 1 or k + 1
            index = index - 1
            index = index % #keys
            index = index + 1
            return keys[index]
        end
    end
end

function StarFieldModel:itemCountForGroup(id)
    return self.groupItemCount[id] or 0
end

function StarFieldModel:getStarFieldById(starFieldId)
    return self.items[starFieldId]
end

return StarFieldModel