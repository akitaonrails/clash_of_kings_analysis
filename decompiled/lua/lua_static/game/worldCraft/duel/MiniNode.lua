local MiniNode = class("MiniNode", cc.Node)

function MiniNode:ctor(pointId, data)
    Drequire("game.worldCraft.duel.MiniNode_ui"):create(self, 0)
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.pointId = pointId
    self.data = data
    self:initNode()
end

function MiniNode:initNode()
    local build = self.ctrl:getBuildConfig(self.pointId)
    if build then
        self.ui.m_nameText:setString(getLang(build.name))

        local effect = self.ctrl:getDuelEffect(self.pointId, self.data)
        if table.getn(effect) == 2 then
            replaceRichText(self.ui.m_duelText1, effect[1], 666, false, false)
            replaceRichText(self.ui.m_duelText2, effect[2], 888, false, false)
        end
    end
end

function MiniNode:onEnterFrame(dt)
    if self.ctrl.duel and self.ctrl.duel.pointId == self.pointId then
        dump(self.ctrl.duel, "duel")

        local now = GlobalData:call("getTimeStamp")
        local startTime = self.ctrl.duel.startTime
        local applyEndTime = self.ctrl.duel.applyEndTime
        local selectEndTime = self.ctrl.duel.selectEndTime
        local endTime = self.ctrl.duel.endTime

        if now < startTime then
            self.ui.m_stateText:setString(getLang("45000230"))
        elseif startTime <= now and now < applyEndTime then
            local remain = applyEndTime - now
            self.ui.m_stateText:setString(getLang("45000216", format_time(remain)))
        elseif applyEndTime <= now and now < selectEndTime then
            local remain = selectEndTime - now
            self.ui.m_stateText:setString(getLang("45000221", format_time(remain)))
        elseif selectEndTime <= now and now < endTime then
            local remain = endTime - now
            self.ui.m_stateText:setString(getLang("45000231", format_time(remain)))
        else
            self.ui.m_stateText:setString(getLang("45000230"))
        end
    else
        self.ui.m_stateText:setString(getLang("45000230"))
    end
end

function MiniNode:onEnter()
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
    self:onEnterFrame()
end

function MiniNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function MiniNode:onClickInfo()
    local externData = {}
    externData.win = self.data

    local view = Drequire("game.worldCraft.duel.HistoryView"):create(self.pointId, externData)
    if view then
        PopupViewController:addPopupView(view)
    end
end

return MiniNode