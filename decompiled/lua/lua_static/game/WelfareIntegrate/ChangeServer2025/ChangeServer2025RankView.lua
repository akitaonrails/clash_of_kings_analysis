local ChangeServer2025RankView = class("ChangeServer2025RankView", PopupBaseView)
local ChangeServer2025RankCell = class("ChangeServer2025RankCell", cc.TableViewCell)

function ChangeServer2025RankView:create() 
    local view = ChangeServer2025RankView.new()
    Drequire("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025RankView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function ChangeServer2025RankView:initView()
    self.m_rankData = {}
    self.pageNum = 0
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
    self:initTableView()
    self.ui.m_lbInfoDes:setString(getLang("383010"))
    self.ui.m_textTitle1:setString(getLang("173331"))
    self.ui.m_textTitle2:setString(getLang("173332"))
    self.ui.m_textTitle3:setString(getLang("173333"))
    return true
end

function ChangeServer2025RankView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function ChangeServer2025RankView:cellSizeForTable(tab, idx)
    return 640,96
end 

function ChangeServer2025RankView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rankData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rankData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = ChangeServer2025RankCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function ChangeServer2025RankView:numberOfCellsInTableView()
    return #self.m_rankData
end 

function ChangeServer2025RankView:refreshView()
    local rankArray = self.ctrl:getTop100RankList()
    self.m_rankData = rankArray

    self.ui.m_btnFaq:setVisible(true)
    self.ui.m_lbListTip:setVisible(#self.m_rankData == 0)
    self.m_tableView:reloadData()
    self:refreshSelfNode()
end

function ChangeServer2025RankView:refreshSelfNode()
    local myRank = self.ctrl:getSelfRankInfo()
    local info =  myRank or {}
    self.ui.m_selfRank:setVisible(not table.isNilOrEmpty(info))
    if table.isNilOrEmpty(info) then
        return
    end
    local selfRankNum = atoi(info.rank) > 0 and atoi(info.rank) or -1
    local rankStr = selfRankNum == -1 and getLang("684622") or tostring(selfRankNum)
    self.ui.m_lbMyRank:setString(rankStr)
    self.ui.m_myRankDes:setString(getLang("170902"))
    self.ui.m_myRanking:setString(info.rank)

    -- local allname = info.allianceName or ""
    -- if not string.isNilOrEmpty(info.name) then
    --     allname = allname.."("..info.name..")"
    -- end
    self.ui.m_lbMyName:setString(info.name)
    self.ui.m_lbMyScore:setString(CC_CMDITOAL(atoi(info.power)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end

function ChangeServer2025RankView:refreshRank()
    local rankInfo = self.ctrl.m_rankInfo
	local totalPage = tonumber(rankInfo.totalPage)
    self.rankBack = true
    if self.pageNum >= totalPage then
        self.pageNum = totalPage
    end
    local miny = self.m_tableView:minContainerOffset().y
    local pos = self.m_tableView:getContentOffset()
    self:refreshView()
    local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)

    if self.ctrl.m_phase == CHANGE_SREVER_PHASE.PREPARE then
        self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_phaseEndTime)/1000)
        self:updateRankTime()
    else
        self.ui.m_lbListDes:setString(getLang("10200544"))
    end
    
end

function ChangeServer2025RankView:scrollViewDidScroll(view)
    if not self.rankBack then 
        return 
    end
    -- local mindy = self.m_tableView:minContainerOffset().y
    -- local dy = self.m_tableView:getContentOffset().y
    -- local rankInfo = self.ctrl.m_rankInfo
    -- if self.pageNum + 1 >= atoi(rankInfo.totalPage) then return end
	-- local dy = self.m_tableView:getContentOffset().y
    -- if dy > 0 then
    --     self.rankBack = false
    --     self.ctrl:reqTop100RankData(self.pageNum+1)
    --     self.pageNum = self.pageNum + 1
    -- end
end

function ChangeServer2025RankView:updateRankTime()

    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function ChangeServer2025RankView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = CC_SECTOA(_time)
        self.ui.m_lbListDes:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.ui.m_lbListDes:setString(getLang("10200544"))
    end
end

function ChangeServer2025RankView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function ChangeServer2025RankView:onClickPicBtn(pSender, event)
    local info = self.ctrl:getSelfRankInfo()
    local tag = pSender:getTag()
    if table.isNilOrEmpty(info) then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function ChangeServer2025RankView:onClickBtnFaq()
	local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53119872")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ChangeServer2025RankView:onEnter()
    UIComponent:call("showPopupView", 1)
    self:setTitleName(getLang("383008"))
    self.ctrl:reqTop100RankData(self.pageNum)
    registerScriptObserver(self, self.refreshRank, 'GET_CHANGESERVER2025_RANKTOP100DATA_BACK')
end

function ChangeServer2025RankView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "GET_CHANGESERVER2025_RANKTOP100DATA_BACK")
end

----------------------------------------------------------------
function ChangeServer2025RankCell:create()
    local view = ChangeServer2025RankCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ChangeServer2025RankCell.ccbi",0,nil,true,{"onClickHead"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ChangeServer2025RankCell:init()
    self.ctrl = require("game.WelfareIntegrate.ChangeServer2025.ChangeServer2025Controller").getInstance()
	return true 
end 

function ChangeServer2025RankCell:refreshCell(idx,info)
    self.m_index = idx
    self.m_info = info
    for i=1,3 do
        self.ui["m_numspr"..i]:setVisible(false)
    end
    local str = atoi(info.rank) == -1 and getLang("684622") or info.rank
    self.ui.m_lbRank:setString(str)

    -- self.ui.m_lbRank:setVisible(atoi(info.rank) > 3)
    -- local allname = info.allianceName or ""
    -- if not string.isNilOrEmpty(info.name) then
    --     allname = allname.."("..info.name..")"
    -- end
    self.ui.m_lbName:setString(info.name)
    self.ui.m_lbScore:setString(CC_CMDITOAL(atoi(info.power)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end 

function ChangeServer2025RankCell:onClickHead()
    if not self.m_info then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.m_info.uid), "uid")
	LuaController:call("openPopViewInLua", dict)
end
----------------------------------------------------------------

return ChangeServer2025RankView