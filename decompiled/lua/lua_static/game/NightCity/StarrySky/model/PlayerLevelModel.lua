local PlayerLevelModel = class("PlayerLevelModel")

function PlayerLevelModel:ctor()
    self.levels = {}
    self.unlockLevels = {}
    local xmlData = luaXmlController:getGroupByKey("luaxml_stargazing_level")
    for k,v in pairs(xmlData) do
        local nt = deepcopy(v)
        nt.level = tonumber(nt.level)
        nt.exp = tonumber(nt.exp)
        self.levels[nt.level] = nt
        if nt.unlock_star_field then
            self.unlockLevels[nt.unlock_star_field] = nt.level
        end
    end
end

function PlayerLevelModel:getExpBounds(exp)
    for k,v in pairs(self.levels) do
        if exp < v.exp then
            return v.exp, self.levels[k-1].exp
        end
    end
    return self.levels[#self.levels].exp, self.levels[#self.levels-1].exp
end

function PlayerLevelModel:getStarFieldUnlockLevel(starFieldId)
    return self.unlockLevels[starFieldId] or 1000000000
end

return PlayerLevelModel