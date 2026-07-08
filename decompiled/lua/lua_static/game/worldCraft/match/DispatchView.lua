local DispatchView = class("DispatchView", PopupBaseView)

function DispatchView:ctor()
    Drequire("game.worldCraft.match.DispatchView_ui"):create(self, 1)
    self:initView()
end

function DispatchView:reqData()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    self.ctrl:reqPresentData()
    addLoadingAni(self.ui.m_loadNode)
end

function DispatchView:initView()
    require "game.particle.ParticleFireAni"
    local par = ParticleFireAni:create()
    self.ui.m_fireNode1:addChild(par)
    
    local par2 = ParticleFireAni:create()
    self.ui.m_fireNode2:addChild(par2)

    self.ui.m_listView._saveOriginOffset = true
end

function DispatchView:refreshView(param)
    removeLoadingAni(self.ui.m_loadNode)

    local data = dictToLuaTable(param)

    if data.list then
        self.ui:setTableViewDataSource("m_listView", data.list)
    end
end

function DispatchView:onEnter()
    self:reqData()
    registerScriptObserver(self, self.refreshView, "msg.craft.present")
end

function DispatchView:onExit()
    unregisterScriptObserver(self, "msg.craft.present")
end

function DispatchView:onClickHistory()
    local view = Drequire("game.worldCraft.match.DispatchRecord").new()
    PopupViewController:addPopupView(view)
end

function DispatchView:onClickIntro()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52023001"))
    PopupViewController:addPopupView(view)
end

return DispatchView