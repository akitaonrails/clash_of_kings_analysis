-- @Author:fenghaibin 
-- @Date: 2021-09-03
-- @Description: 魔宠排行榜 主页面

local VampireHistoryRankView = class("VampireHistoryRankView", PopupBaseView)

function VampireHistoryRankView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"VampireHistoryRank.ccbi",0,nil,true,
    {'onClickArrowLeft','onClickArrowRight','onClickBtnTab2'})
	self:initView()
end

function VampireHistoryRankView:initView()
    self.m_ctrl = require("game.Vampire.VampireBossController").getInstance()
	self.m_data = self.m_ctrl:getBossInfoData()
    self.m_rankCtl = require("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeMgr").getInstance()
	self.m_rankCtl.m_refreshViewEvent:add(self.onDataBack,self)
    self.curWeek = tonumber(self.m_data.activityWeek) - 1
    if self.curWeek < 1 then
        return false
    end
	self:setTitleName(getLang("660017"))
    self.m_rankTbl = {}
    self:onShowRank(self.curWeek)

    return true
end

function VampireHistoryRankView:initStaticTxt()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab1, getLang("52515251"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnTab2, getLang("52515252"))
end

function VampireHistoryRankView:onCleanup()
	self.m_rankCtl.m_refreshViewEvent:remove(self.onDataBack,self)
end

function VampireHistoryRankView:onShowRank(rankIndex)
    local weekKey = tostring(10200603 + tonumber(rankIndex))
	self.ui.m_rankPhaseDes:setString(getLang(weekKey))
    self.m_waitFlag = true
    if self.m_phaseIndex and self.m_rankTbl[self.m_phaseIndex] then
        self.m_rankTbl[self.m_phaseIndex]:setVisible(false)
    end
    local rankView = self.m_rankTbl[rankIndex]
    if rankView then
        rankView:setVisible(true)
        if rankView.m_hadInit then
            self.myRank = rankView.myRank 
            self:showMyRank()
        end
    else
        local curWeek = rankIndex
        local strName = string.join("", "VampireGroup", tostring(rankIndex), "SyncRank")
        local strId = tostring(35366049+curWeek)
        local params = {
            name = strName,
            id = strId,
            viewSize = self.ui.m_listNode:getContentSize(),
            hideTop3 = true,
            hideRefreshBtn = true,
            hideMore = true,
            requestInfoCmd = "vampire_comping.historyRank",
        }
        local CommonRankRealTimeView = Drequire("game.CommonPopup.CommonRankRealTime.CommonRankRealTimeView")
        local rankView = CommonRankRealTimeView:create(params)
        if rankView then
            self.ui.m_listNode:addChild(rankView)
            self.m_rankTbl[rankIndex] = rankView
            rankView.ui.m_headLayer:setPositionY(100000)
        end
        self.myRank = -1
        self:showMyRank()
    end

    self.m_phaseIndex = rankIndex
end

function VampireHistoryRankView:onEnter()
    -- self.ui.m_titleTxt:setString(getLang("52515221"))
    -- UIComponent:call("showPopupView", 1)
end

function VampireHistoryRankView:onExit()
end

function VampireHistoryRankView:onDataBack(tbl)
	if table.isNilOrEmpty(tbl) or table.isNilOrEmpty(tbl.rank) then
		return
	end
    self.myRank = -1
	local selfrank = tbl.selfrank
	if not table.isNilOrEmpty(selfrank) then
		self.myRank = tonumber(selfrank.rank)
	end
    
    self:showMyRank()
end

function VampireHistoryRankView:showMyRank()
    if self.myRank <= 0 then
        self.ui.m_rankPhaseMyRank:setString(_lang_1("108104","0"))
    else
        self.ui.m_rankPhaseMyRank:setString(_lang_1("108104",tostring(self.myRank)))
    end
    self.m_waitFlag = false
end

function VampireHistoryRankView:onClickArrowLeft()
    if self.m_waitFlag then
        return
    end
    if self.m_phaseIndex <=1 then
        return
    end
    -- self.m_phaseIndex = self.m_phaseIndex - 1 
    self:onShowRank(self.m_phaseIndex - 1)
end

function VampireHistoryRankView:onClickArrowRight()
    if self.m_waitFlag then
        return
    end

    if self.m_phaseIndex >=self.curWeek then
        return
    end
    self:onShowRank(self.m_phaseIndex + 1) 
end

function VampireHistoryRankView:onClickHistoryBtn()

	PopupViewController:call("removePopupView", self)
end


return VampireHistoryRankView