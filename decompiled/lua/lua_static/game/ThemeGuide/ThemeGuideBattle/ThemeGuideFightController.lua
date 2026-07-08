-- @Author: yanwei
-- @Date: 2022-02-21 11:17:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:17:50
-- PVE 控制类
local ThemeGuideFightController = class('ThemeGuideFightController')
local instance = nil

function ThemeGuideFightController:getInstance()
    if not instance then
        instance = ThemeGuideFightController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function ThemeGuideFightController:purge()
    instance = nil
end

function ThemeGuideFightController:ctor()
    self.m_themeId = nil
    self.m_themeConfig = nil
end

function ThemeGuideFightController:init()
    
end

function ThemeGuideFightController:openFightView(id)
    -- 跳转列表界面
    self:setThemeId(id)
    local view = Drequire("game.ThemeGuide.ThemeGuideBattle.ThemeGuideFightListView"):create()
    PopupViewController:addPopupInView(view)
end

function ThemeGuideFightController:setThemeId(id)
    if string.isNilOrEmpty(id) then
        return
    end
    self.m_themeId = id
    local ctrl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
    self.m_themeConfig = ctrl:getSubConfigById(id)
end

function ThemeGuideFightController:getThemeConfig()
    return self.m_themeConfig
end

function ThemeGuideFightController:isOpen()
     return true
end

return ThemeGuideFightController