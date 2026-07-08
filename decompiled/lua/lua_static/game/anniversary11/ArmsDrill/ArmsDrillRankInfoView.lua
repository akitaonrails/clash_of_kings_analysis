local ArmsDrillRankInfoViewCell = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankInfoViewCell")
local ArmsDrillRankInfoView = class("ArmsDrillRankInfoView", PopupBaseView)

function ArmsDrillRankInfoView:create(isOver) 
    local view = ArmsDrillRankInfoView.new()
    Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankInfoView_ui"):create(view, 1)
    if view:initView(isOver) == false then
        return nil
    end
    return view
end

function ArmsDrillRankInfoView:initView(isOver)
    self.m_currentPage = 0
    self.ctrl = require("game.anniversary11.ArmsDrill.ArmsDrillController").getInstance()
    self.ui.m_timeNode:setVisible(not isOver)
    self.ui.m_labelStamp2:setVisible(isOver)
    return true
end

function ArmsDrillRankInfoView:onEnter()
    registerScriptObserver(self, self.reqRankInfoCallback, "ArmsDrillController_reqRankInfo_callback")
    self.ctrl:reqRankInfo(self.m_currentPage)
    self.rankBack = true
end

function ArmsDrillRankInfoView:onExit()
    unregisterScriptObserver(self, "ArmsDrillController_reqRankInfo_callback")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function ArmsDrillRankInfoView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode1:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.ui.m_listNode1:addChild(self.m_tableView)
    end 
    local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
	self.m_tableView:reloadData()
    local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end 

function ArmsDrillRankInfoView:scrollViewDidScroll(view)
	if self.rankBack then 
        return 
    end
    if not self.m_data then
        return
    end
    if self.m_currentPage > atoi(self.m_data.pageNum) then return end
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self.rankBack = true
        self.ctrl:reqRankInfo(self.m_currentPage)
    end
end

local cellHeight = 90
function ArmsDrillRankInfoView:cellSizeForTable(tab, idx)
    return 640,cellHeight
end 

function ArmsDrillRankInfoView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rankData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rankData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = ArmsDrillRankInfoViewCell:create()
	end
	cell:refreshCell(itemData,luaIndex)
	return cell
end 

function ArmsDrillRankInfoView:numberOfCellsInTableView()
    return #self.m_rankData
end

function ArmsDrillRankInfoView:reqRankInfoCallback()
    self.rankBack = false
    self.m_data = self.ctrl.m_rankInfo
    self.m_currentPage = self.m_currentPage + 1
    self:refreshSelfNode(self.m_data)
    if not self.m_rankData then
        self.m_rankData = self.m_data and self.m_data.rankArray or {}
    else
        if self.m_data.rankArray then
            for index, value in ipairs(self.m_data.rankArray) do
                table.insert(self.m_rankData, value)
            end
        end
    end
    self:initTableView()
    self:updateView()
end

function ArmsDrillRankInfoView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ArmsDrillRankInfoView:refreshSelfNode(rankInfo)
    local info = (rankInfo and rankInfo.myRank) and rankInfo.myRank.u_info or {}
    self.ui.m_selfNode:setVisible(not table.isNilOrEmpty(info))
    if table.isNilOrEmpty(info) then
        return
    end
    local selfRankNum = rankInfo.myRank and atoi(rankInfo.myRank.rank) or -1
    local rankStr = selfRankNum == -1 and getLang("150290") or tostring(selfRankNum)
    self.ui.m_numText:setString(rankStr)

    local info = rankInfo.myRank.u_info
    local allname = ""
    local name = info.name or ""
    if info.sid then
        allname = "#"..info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_text1:setString(name)
    self.ui.m_text2:setString(allname)
    self.ui.m_text3:setString(CC_CMDITOAL(atoi(rankInfo.myRank.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end

function ArmsDrillRankInfoView:updateView()
    if not self.updateStamp then
        return
    end
    -- 剩余时间
    self.v_endTime = (tonumber(self.ctrl.m_activityData.endTime) or 2199990000000) / 1000
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        local view = self
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) view:updateStamp() end, 1, false)
    end
end

function ArmsDrillRankInfoView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("52228094", format_time(_time)))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function ArmsDrillRankInfoView:onClickReward()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankRewardView"):create()
    PopupViewController:addPopupView(view)
end

function ArmsDrillRankInfoView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("53119812"))
    PopupViewController:addPopupView(view)
end

return ArmsDrillRankInfoView