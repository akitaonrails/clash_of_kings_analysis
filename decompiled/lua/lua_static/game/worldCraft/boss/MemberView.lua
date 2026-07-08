local MemberView = class("MemberView", PopupBaseView)

function MemberView:create(pointId)
    local view = MemberView.new(pointId)
    Drequire("game.NationalWar.WorldBoss.RankView_ui"):create(view, 1)
    if view:initView() then return view end
end

function MemberView:ctor(pointId)
    self.pointId = pointId
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function MemberView:initView()
    self.ui.m_titleTxt:setString(getLang("45000208"))
    self.ui.m_textTitle1:setString(getLang("623009"))
    self.ui.m_textTitle2:setString(getLang("165222"))
    self.ui.m_textTitle3:setString(getLang("165223"))
    self.ctrl:reqBossMember(self.pointId)

    return true
end

function MemberView:updateView(param)
    self.m_data = {}

    local data = dictToLuaTable(param) 
    if data then
        self.m_data = data.rank or {}

        local function sort(m1, m2)
            if m1 and m2 then
                return atoi(m2.point) < atoi(m1.point)
            else
                return false
            end
        end
        table.sort(self.m_data, sort)

        self.ui:setTableViewDataSource("m_listView", self.m_data)
    end

    if #self.m_data == 0 then 
        self.ui.m_noRankTxt:setString(getLang("170042"))
    end
end

function MemberView:onEnter()
    registerScriptObserver(self, self.updateView, "msg.craft.bossMember")
end

function MemberView:onExit()
    unregisterScriptObserver(self, "msg.craft.bossMember")
end

return MemberView