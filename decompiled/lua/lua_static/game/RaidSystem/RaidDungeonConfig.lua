--[[
    副本信息配置
]]

local RaidDungeonConfig = class("RaidDungeonConfig")

function RaidDungeonConfig:getConfig()
    if self.config == nil then 
      self.config = luaXmlController:getGroupByKey('luaxml_raid_dungeon')
    end
    return self.config
end

function RaidDungeonConfig:getConfigById(id)
    for _, v in pairs(self:getConfig()) do
        if v.id == id then 
            return v
        end
    end
    return nil
end

return RaidDungeonConfig