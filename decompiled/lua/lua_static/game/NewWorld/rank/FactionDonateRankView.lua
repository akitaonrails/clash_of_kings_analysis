-- @Description: 纷争战场 捐献记录
local FactionDonateRankView = class('FactionDonateRankView', PopupBaseView)
function FactionDonateRankView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionDonateRankView.ccbi",0,viewSize,true,{
        'onClickCloseBtn'
    })
    self:initView(params)
end
-- 52248251=捐献记录
-- 52248252=名次
-- 52248253=领主名称
-- 52248254=捐献积分
-- 52248255=仅展示捐献最高的50为领主名称
function FactionDonateRankView:initView(params)
    self:registerTouchFuncs()
    self.ui.m_titleName:setString(getLang("52248251"))
    self.ui.m_tipLbl:setString(getLang("52248255"))
    self.ui.m_rankLbl:setString(getLang("52248252"))
    self.ui.m_nameLbl:setString(getLang("52248253"))
    self.ui.m_scoreLbl:setString(getLang("52248254"))
    self:initTableViewByOwner()
    self.m_ctl = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
    self.m_ctl.m_refreshViewEvent:add(self.refreshView,self)
    local reqParams = {
        requestInfoCmd = "clashKingdom.user.rank",
        eventName = "m_refreshViewEvent",
        rankType = 2,
    }
    self.m_ctl:reqRankInfoWithParam(reqParams)
end

function FactionDonateRankView:refreshView(data)
    self.m_cellList = data.userRanking
    if table.isNilOrEmpty(self.m_cellList) then
        self.ui.m_noDataDes:setString(getLang(138130))
    else
        self.ui:setTableViewDataSource("m_infoList", self.m_cellList)
    end
end

function FactionDonateRankView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function FactionDonateRankView:onClickCloseBtn()
    self:closeSelf()
end

function FactionDonateRankView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function FactionDonateRankView:onTouchMoved(x, y)
    self.touchedInView = false
end

function FactionDonateRankView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_nodeBg, x, y) then 
        self:closeSelf()
    end
end

function FactionDonateRankView:onCleanup()
    self.m_ctl.m_refreshViewEvent:remove(self.refreshView,self)
end

function FactionDonateRankView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_infoList", 
    "game.NewWorld.rank.FactionDonateRankCell", 
    1, 5, "FactionDonateRankCell")
end

return FactionDonateRankView