local FinalRankView = class("FinalRankView", PopupBaseView)

function FinalRankView:create()
    return FinalRankView.new()
end

function FinalRankView:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    
    self.rank1Data = {}
    self.rank2Data = {}
    self.rank3Data = {}
    
    Drequire("game.worldCraft.match.FinalRankView_ui"):create(self, 1)
    self:initView()
end

function FinalRankView:initView()
    self.size = self.ui.m_listNode:getContentSize()
    self:onClickPage1()

    return true
end

function FinalRankView:refreshView(param)
    removeLoadingAni(self.ui.m_loadingNode)

    local data = dictToLuaTable(param)

    if atoi(data.infoDic.room) == 1 then
        self.rank1Data = data.rank
        self.ui:setTableViewDataSource("m_listView", self.rank1Data)
    elseif atoi(data.infoDic.room) == 2 then
        self.rank2Data = data.rank
        self.ui:setTableViewDataSource("m_listView", self.rank2Data)
    else
        self.rank3Data = data.rank
        self.ui:setTableViewDataSource("m_listView", self.rank3Data)
    end
end

function FinalRankView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.rank")
end

function FinalRankView:onExit()
    unregisterScriptObserver(self, "msg.craft.rank")
end

function FinalRankView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    if table_is_empty(self.rank1Data) then
        self.ctrl:reqRankData(1)
        addLoadingAni(self.ui.m_loadingNode)
    else
        self.ui:setTableViewDataSource("m_listView", self.rank1Data)
    end
end

function FinalRankView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    if table_is_empty(self.rank2Data) then
        self.ctrl:reqRankData(2)
        addLoadingAni(self.ui.m_loadingNode)
    else
        self.ui:setTableViewDataSource("m_listView", self.rank2Data)
    end
end

function FinalRankView:onClickPage3()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    if table_is_empty(self.rank3Data) then
        self.ctrl:reqRankData(3)
        addLoadingAni(self.ui.m_loadingNode)
    else
        self.ui:setTableViewDataSource("m_listView", self.rank3Data)
    end
end

return FinalRankView