--骑士王国排行榜积分面板
local knightActRankScoreView = class("knightActRankScoreView",PopupBaseView)

function knightActRankScoreView:ctor(tableData)
    Drequire("game.knightActivity.rank.knightActRankScoreView_ui"):create(self)
    self.m_data = tableData
    self.ui:setTableViewDataSource("m_pTableView2",tableData)
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("682242"))
    self.ui.m_tipsLabel:setString(getLang("682243")) 
end

function knightActRankScoreView:onCloseBtnClick()
    self:call("closeSelf")
end

function knightActRankScoreView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_touchNode, x, y) then
        return true
    end
    return false
end

function knightActRankScoreView:onTouchMoved(x, y)

end

function knightActRankScoreView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_touchNode, x, y) then
        self:call("closeSelf")
    end
end

return knightActRankScoreView