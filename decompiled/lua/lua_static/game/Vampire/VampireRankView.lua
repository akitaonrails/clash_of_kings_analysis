local VampireRankView = class("VampireRankView", PopupBaseView)

function VampireRankView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"VampireRankView.ccbi",0,nil,true,
    {'onClickHistoryBtn','onClickBtnTab1','onClickBtnTab2'})
	self:initView()
end

function VampireRankView:initView()
    self.m_ctrl = require("game.Vampire.VampireBossController").getInstance()
	self.m_data = self.m_ctrl:getBossInfoData()

    if (tonumber(self.m_data.activityWeek) or 0) <= 1 then
        self.ui.m_rankRoot:setVisible(false)
    end
    self.m_rankTbl = {}
    self:initStaticTxt()
    self:onClickBtnTab1()
    return true
end


function VampireRankView:initStaticTxt()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52515251"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52515252"))
    self.ui.m_historyTxt:setString(getLang("660017"))
end

function VampireRankView:onCleanup()
end

function VampireRankView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52515221"))
    UIComponent:call("showPopupView", 1)
end

function VampireRankView:onExit()
end

function VampireRankView:updateBtnShow()
    if self.m_randIndex == 1 then
        self.ui.m_btnTab1:setEnabled(false)
        self.ui.m_btnTab2:setEnabled(true)
    else
        self.ui.m_btnTab2:setEnabled(false)
        self.ui.m_btnTab1:setEnabled(true)
    end
end

function VampireRankView:onClickBtnTab1()
    self.m_randIndex = 1
    self:updateBtnShow()
    local params = {
        name = "VampireTotalSyncRank",
        id = "35366049",
        viewSize = self.ui.m_rankNode:getContentSize(),
    }
    -- 35366049
    self:showRankInfo(params)
end

function VampireRankView:onClickBtnTab2()
    self.m_randIndex = 2
    self:updateBtnShow()
    local curWeek = self.m_data.activityWeek
    local strName = string.join("", "VampireGroup", curWeek, "SyncRank")
    local strId = tostring(35366049+curWeek)
    local params = {
        name = strName,
        id = strId,
        viewSize = self.ui.m_rankNode:getContentSize(),
    }
    self:showRankInfo(params)
end

function VampireRankView:showRankInfo(params)
    local otherIndex = self.m_randIndex == 1 and 2 or 1
    if self.m_rankTbl[self.m_randIndex] == nil then
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        dump(params, "VampireRankView:showRankInfo  params is: ")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_rankNode:addChild(rankView)
            self.m_rankTbl[self.m_randIndex] = rankView
        end
    end
    self.m_rankTbl[self.m_randIndex]:setVisible(true)
    if self.m_rankTbl[otherIndex] then
        self.m_rankTbl[otherIndex]:removeFromParent()
        self.m_rankTbl[otherIndex] = nil
    end
end

function VampireRankView:onClickHistoryBtn()
    local view = Drequire("game.Vampire.VampireHistoryRankView"):create()
    PopupViewController:addPopupInView(view)
end


return VampireRankView