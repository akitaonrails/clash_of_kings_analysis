local KingdomTransUINode = class("KingdomTransUINode",function ( ... )
    return cc.Node:create()
end)

function KingdomTransUINode:create()
    local node = KingdomTransUINode.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomTransUINode_ui"):create(node)
    if node:initNode() then
        return node
    end
end

function KingdomTransUINode:initNode()
    self.ctl = require("game.FestivalActivities.FestivalActKingdomTransController").getInstance()
    self.userName = self.ctl:getOpenerName()
    self.showFinishTime = self.ctl:getShowFinishTime()
    self:checkShow()
    return true
end

function KingdomTransUINode:onEnter()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    self:checkShow()
end

function KingdomTransUINode:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function KingdomTransUINode:checkShow()
    local currentSceneId = SceneController:call("getCurrentSceneId")
    if currentSceneId ~= SCENE_ID_MAIN then
        self:setVisible(false)
        return
    end

    self.userName = self.ctl:getOpenerName()
    self.showFinishTime = self.ctl:getShowFinishTime()
    self.ui.m_tipLabel:setString(getLang("650191",self.userName))
    local now = getTimeStamp()
    if now <= self.showFinishTime then
        self:setVisible(true)
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
        end
        self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:onEnterFrame(dt)
        end, 1, false))
    else
        self:setVisible(false)
    end
end

function KingdomTransUINode:onEnterFrame(dt)
    local now = getTimeStamp()
    local lessTime = self.showFinishTime - now
    if lessTime < 0 then
        self:setVisible(false)
        self:getScheduler():unscheduleScriptEntry(self.entry)
    else
        self.ui.m_timeLabel:setString(getLang("650192",format_time(lessTime)))
    end
end
return KingdomTransUINode