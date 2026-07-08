local StarFieldGroupModel = class("StarFieldGroupModel")

function StarFieldGroupModel:ctor()
    self.config = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_star_field_group")
    for k,v in pairs(xmlData) do
        local group = tonumber(v.group)
        local id = v.id
        local name = v.name
        self.config[group] = {group=group,id=id,name=name}
    end
end

function StarFieldGroupModel:itemCount()
    return #self.config
end

function StarFieldGroupModel:getItemById(id)
    for k,v in pairs(self.config) do
        if v.id == id then
            return v
        end
    end
end

function StarFieldGroupModel:getItemByIndex(index)
    return self.config[index]
end

return StarFieldGroupModel