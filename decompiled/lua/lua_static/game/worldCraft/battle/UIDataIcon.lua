local UIDataIcon = class("UIDataIcon", cc.Node)

function UIDataIcon.create(nodeSize, contentSize)
    return UIDataIcon.new(nodeSize, contentSize)
end

function UIDataIcon:ctor(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    Drequire("game.worldCraft.battle.UIDataIcon_ui"):create(self, 0)
    self:initNode(nodeSize, contentSize)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function UIDataIcon:initNode(nodeSize, contentSize)  --view初始化函数
    self:setContentSize(nodeSize)
    self:setPosition(contentSize.width / 2 + 70, contentSize.height - 50)
end

function UIDataIcon:onEnterFrame()
    if self.ctrl.endTime and self.ctrl.baseData then
        local now = getTimeStamp()
        local remain = self.ctrl.endTime - now
        if remain > 0 then
            self.ui.m_timeLabel:setString(format_time(remain))
        else
            self.ui.m_timeLabel:setString(getLang("45000723"))
        end

        for _, data in ipairs(self.ctrl.baseData) do
            local str = CC_CMDITOA(atoi(data.point))
            self.ui["m_score" .. data.camp]:setString(str)
        end
    end
end

function UIDataIcon:onEnter()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.entryId = self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function UIDataIcon:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entryId)
end

function UIDataIcon:touchEvent()
    
end

function UIDataIcon:onSceneChanged(sceneId)
    if sceneId == SCENE_ID_WORLD then
        self:setVisible(true)
    else
        self:setVisible(false)
    end
end

return UIDataIcon