local RankView = class("RankView", PopupBaseView)

function RankView:create()
    local view = RankView.new()
    Drequire("game.NationalWar.WorldBoss.RankView_ui"):create(view, 1)
    if view:initView() then return view end
end

function RankView:ctor()
    self.ctrl = require("game.NationalWar.NationalWarController").getInstance()
end

function RankView:initView()
    self.ui.m_titleTxt:setString(getLang("623019"))
    self.ui.m_textTitle1:setString(getLang("623009"))
    self.ui.m_textTitle2:setString(getLang("165222"))
    self.ui.m_textTitle3:setString(getLang("165223"))
    self.ctrl:reqBossRank()

    return true
end

function RankView:updateView(param)
    self.m_data = {}

    local data = dictToLuaTable(param) 
    if data then
        self.m_data = data.ranks or {}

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

function RankView:onEnter()
    registerScriptObserver(self, self.updateView, "RankView:updateView")
end

function RankView:onExit()
    unregisterScriptObserver(self, "RankView:updateView")
end

return RankView