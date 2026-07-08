--[[
    副本怪物技能配置

]]

local RaidMonsterSkillConfig = class("RaidMonsterSkillConfig")

function RaidMonsterSkillConfig:getConfig()
    if self.config == nil then 
      self.config = luaXmlController:getGroupByKey('luaxml_raid_dungeon_monster_skill')
    end
    return self.config
end

function RaidMonsterSkillConfig:getConfigById(id)
    local config = self:getConfig()
    if config == nil then return nil end 
    return config[id]
end

return RaidMonsterSkillConfig