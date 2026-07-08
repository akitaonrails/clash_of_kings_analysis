-- @Author: yanwei
-- @Date: 2022-02-25 16:30:09
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-25 16:30:09
-- 圣器 控制类
local RelicController = class('RelicController')
local instance = nil

function RelicController:getInstance()
    if not instance then
        instance = RelicController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function RelicController:purge()
    instance = nil
end

function RelicController:ctor()
    
end

function RelicController:init()
    -- model
    self.m_relicModel = require('game.NightCity.relic.models.RelicModel'):create()
    self.m_configModel = require('game.NightCity.relic.models.RelicConfigModel'):create()
    -- cmdManager
    self.m_cmdManager = require('game.NightCity.relic.models.RelicCmd'):create()
end

function RelicController:getRelicModel()
    return self.m_relicModel
end

function RelicController:getConfigModel()
    return self.m_configModel
end

function RelicController:getCmdManager()
    return self.m_cmdManager
end

function RelicController:isOpen()
    local open = isFunOpenByKey("relic_base")
    open = open and not isCrossServerNow()
    return open
end

function RelicController:openRelicView(idx)
    -- 打开圣器页面
    idx = idx or 2 --默认背包界面
    local view = Drequire('game.NightCity.relic.view.RelicView'):create(idx)
    PopupViewController:addPopupInView(view)
end

function RelicController:onPushEvent(msg, tbl)
    -- 消息推送
    if msg == 'push.relic.tasks' then
        self.m_relicModel:parseRelicTasks(tbl)
        gNotifierCenter:trigger(Events.RelicOnPushRelicTasks, tbl)
    end
end

return RelicController