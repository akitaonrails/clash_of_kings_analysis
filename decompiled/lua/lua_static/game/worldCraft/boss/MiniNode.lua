local MiniNode = class("MiniNode", cc.Node)

function MiniNode:ctor(data, clearSelf, mini)
    Drequire("game.worldCraft.boss.MiniNode_ui"):create(self, 0)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.pointId = data.pointId
    self.clearSelf = clearSelf
    self.mini = mini
    self.data = data
    self:initNode()
end

function MiniNode:initNode()
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "field_monster", self.data.id, "name")
    self.ui.m_nameText:setString(getLang(name))

    local effect = self.ctrl:getBossEffect(self.data.id, self.data.effectPos)
    self.ui.m_effectText:setString(effect)

    if self.mini then self.ui.m_nameNode:setPositionY(-40) end
end

function MiniNode:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    local escapeTime = atoi(self.data.escapeTime) / 1000

    local remain = escapeTime - now

    if remain > 0 then
        self.ui.m_timeText:setString(getLang("45000206", format_time(remain)))
    else
        if self.clearSelf then
            self:removeIcon()
            self:removeFromParent()
        end
    end
end

function MiniNode:removeIcon()
    if self.icon then self.icon:removeFromParent() end
end

function MiniNode:onEnter()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    self:onEnterFrame()
end

function MiniNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MiniNode:onClickInfo()

end

return MiniNode