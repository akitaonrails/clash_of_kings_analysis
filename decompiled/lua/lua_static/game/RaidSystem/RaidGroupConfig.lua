--[[
    副本组配置表模块
    配置表： luaxml_alliance_raid_dungeon_group
]]

local RaidGroupConfig = class("RaidGroupConfig")

function RaidGroupConfig:getConfig()
  if self.config == nil then 
    self.config = luaXmlController:getGroupByKey('luaxml_alliance_raid_dungeon_group')
  end
  return self.config
end

function RaidGroupConfig:getConfigById(id)
  ----dump( self:getConfig() )
    for _, v in pairs(self:getConfig()) do
        if v.id == id then 
            return v
        end
    end
    return nil
end

return RaidGroupConfig