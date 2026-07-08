local FactionPlayerRankView = class("FactionPlayerRankView", PopupBaseView)

function FactionPlayerRankView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"VampireRankView.ccbi",0,nil,true,
    {'onClickBtnTab1','onClickBtnTab2'})
	self:initView()
end

function FactionPlayerRankView:initView()
    self.ui.m_rankRoot:setVisible(false)
    local size = self.ui.m_rankNode:getContentSize()
    self.ui.m_rankNode:setContentSize(CCSize(size.width, size.height - 64))
    self.m_rankTbl = {}
    self:initStaticTxt()
    self:onClickBtnTab1()
    return true
end


function FactionPlayerRankView:initStaticTxt()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52248021"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52248022"))
end

function FactionPlayerRankView:onCleanup()
end

function FactionPlayerRankView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52248020"))
    UIComponent:call("showPopupView", 1)
end

function FactionPlayerRankView:onExit()
end

function FactionPlayerRankView:updateBtnShow()
    if self.m_randIndex == 1 then
        self.ui.m_btnTab1:setEnabled(false)
        self.ui.m_btnTab2:setEnabled(true)
    else
        self.ui.m_btnTab2:setEnabled(false)
        self.ui.m_btnTab1:setEnabled(true)
    end
end

function FactionPlayerRankView:onClickBtnTab1()
    self.m_randIndex = 1
    self:updateBtnShow()
    local params = {
        name = "clashKingdom_user_rank0",
        id = "35366073",
        viewSize = self.ui.m_rankNode:getContentSize(),
        rankType = 1,
        reqParams = {
            requestInfoCmd = "clashKingdom.user.rank",
            eventName = "m_refreshViewEvent",
            rankType = 1,
        }
    }
    self:showRankInfo(params)
end

function FactionPlayerRankView:onClickBtnTab2()
    self.m_randIndex = 2
    self:updateBtnShow()
    local params = {
        name = "clashKingdom_user_rank1",
        id = "35366072",
        viewSize = self.ui.m_rankNode:getContentSize(),
        rankType = 0,
        reqParams = {
            requestInfoCmd = "clashKingdom.user.rank",
            eventName = "m_refreshViewEvent",
            rankType = 0,
        }
    }
    self:showRankInfo(params)
end

function FactionPlayerRankView:showRankInfo(params)
    local otherIndex = self.m_randIndex == 1 and 2 or 1
    if self.m_rankTbl[self.m_randIndex] == nil then
        local rankView = Drequire("game.NewWorld.rank.FactionPlayerRankLayer"):create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
            self.m_rankTbl[self.m_randIndex] = rankView
        end
    end
    self.m_rankTbl[self.m_randIndex]:setVisible(true)
    if self.m_rankTbl[otherIndex] then
        self.m_rankTbl[otherIndex]:setVisible(false)
    end
    return rankView
end


return FactionPlayerRankView