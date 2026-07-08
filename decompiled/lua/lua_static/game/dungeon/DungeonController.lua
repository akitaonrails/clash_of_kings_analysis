-- @Author: yanwei
-- @Date: 2022-02-21 11:17:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:17:50
-- PVE 控制类
local DungeonController = class('DungeonController')
local instance = nil

function DungeonController:getInstance()
    if not instance then
        instance = DungeonController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function DungeonController:purge()
    instance = nil
end

function DungeonController:ctor()
    
end

function DungeonController:init()
    -- model
    self.m_dungeonModel = require('game.dungeon.models.DungeonModel'):create()
    self.m_configModel = require('game.dungeon.models.DungeonConfigModel'):create()
    -- cmdManager
    self.m_cmdManager = require('game.dungeon.models.DungeonCmd'):create()
end

function DungeonController:getDungeonModel()
    return self.m_dungeonModel
end

function DungeonController:getConfigModel()
    return self.m_configModel
end

function DungeonController:getCmdManager()
    return self.m_cmdManager
end

function DungeonController:isOpen()
    local open = isFunOpenByKey('story_dungeon')
    return open
end

return DungeonController