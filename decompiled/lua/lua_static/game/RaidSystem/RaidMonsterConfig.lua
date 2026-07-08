--[[
    副本怪物信息
]]

local RaidMonsterConfig = class("RaidMonsterConfig")

function RaidMonsterConfig:getConfig()
    if self.config == nil then 
      self.config = luaXmlController:getGroupByKey('luaxml_raid_dungeon_monster')
    end
    return self.config
end

function RaidMonsterConfig:getConfigById(id)
    for _, v in pairs(self:getConfig()) do
        if v.id == id then 
            return v
        end
    end
    return nil
end

return RaidMonsterConfig