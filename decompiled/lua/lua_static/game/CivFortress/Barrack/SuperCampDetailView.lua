
local CampDetailView = Drequire("game.CivFortress.Barrack.CampDetailView")
local SuperCampDetailView = class("SuperCampDetailView", CampDetailView)

function SuperCampDetailView:create(info)
    local view = SuperCampDetailView.new()
    Drequire("game.CivFortress.Barrack.CampDetailView_ui"):create(view, 0)
    if view:initView(info) == false then
        return nil
    end
    return view
end

function SuperCampDetailView:initView(info)
    self.super.initView(self, info)
    -- registerNodeEventHandler(self)
    Dprint("SuperCampDetailView:initView")
    self.m_info = info
    -- self.ui.
    self.ui.m_attackDescLable:setVisible(false)
    self.ui.m_attackDescLable:setString("TODO")
    -- local size = self.ui.m_listNode:getContentSize()
    -- self.ui.m_listNode:setContentSize(cc.size(size.width, size.height - 40))

    local data = self:getData()
    if tonumber(data.state) == 2 and data.recoveryAt and tonumber(data.recoveryAt) / 1000 > getTimeStamp() then
        local function updateTimeLabel()
            local diff = tonumber(data.recoveryAt) / 1000 - getTimeStamp()
            if diff >= 0 then
                self.ui.m_recoverTimeLabel:setString(getLang("650257", format_time(diff)))
            else
                self.ui.m_recoverTimeLabel:setVisible(false)
            end
        end
        self.ui.m_recoverTimeLabel:setVisible(true)
        updateTimeLabel()

        if self.recoveTimer then
            XEvtTimer:cancelTimer(self.recoveTimer)
        end
        self.recoveTimer = XEvtTimer:intervalTimer(0.5, updateTimeLabel)
    end
end

function SuperCampDetailView:onCleanup()
    if self.recoveTimer then
        XEvtTimer:cancelTimer(self.recoveTimer)
    end
end

function SuperCampDetailView:initConfig()
    local data = self:getData()
    if data.npc then
        self.m_data = string.split(data.npc, "|")
    else
        self.m_data = {}
    end
    self.firstReward = data.attack_reward
    self.hero = data.hero
    self.hero_level = data.hero_level
end

function SuperCampDetailView:getData()
    local data = {
        state = self.m_info.state,
        recoveryAt = self.m_info.recoverTime,
        npc = self.m_info.npc,
        attack_reward = self.m_info.attack_reward,
        hero = self.m_info.hero,
        hero_level = self.m_info.hero_level
    }
    return data
end

return SuperCampDetailView