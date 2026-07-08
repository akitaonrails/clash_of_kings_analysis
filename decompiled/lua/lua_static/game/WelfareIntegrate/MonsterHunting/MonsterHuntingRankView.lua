local MonsterHuntingRankView = class("MonsterHuntingRankView", PopupBaseView)
local ClashSettlementRankCell = class("ClashSettlementRankCell", cc.TableViewCell)

function MonsterHuntingRankView:create(params) 
    local view = MonsterHuntingRankView.new()
    Drequire("game.WelfareIntegrate.ClashSettlement.ClashSettlementRankView_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function MonsterHuntingRankView:initView(params)
    self.params = params
    self.ctrl = params.ctrl
    self.m_rankTop3 = {}
    self.m_rankData = {}
    self.pageNum = 0
    self.viewCtrl = require("game.WelfareIntegrate.MonsterHunting.MonsterHuntingController").getInstance()
    self:initTableView()
    return true
end

function MonsterHuntingRankView:initTableView()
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

function MonsterHuntingRankView:cellSizeForTable(tab, idx)
    return 640,112
end 

function MonsterHuntingRankView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rankData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rankData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = ClashSettlementRankCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function MonsterHuntingRankView:numberOfCellsInTableView()
    return #self.m_rankData
end 

function MonsterHuntingRankView:refreshView()
    local rankTop3,rankArray = self.ctrl:getRankList()
    self.m_rankData = rankArray
    self.m_rankTop3 = rankTop3

    self.ui.m_btnFaq:setVisible(true)
    self.ui.m_lbListTip:setVisible(#self.m_rankData == 0)
    self:refreshTop3()
    self.m_tableView:reloadData()
    self:refreshSelfNode()
end

function MonsterHuntingRankView:refreshTop3()
    for index = 1, 3 do
        local _info = self.m_rankTop3[index] or {}
        local info =  _info.u_info or {}
        local allname = ""
        local allname = info.name or ""
        if not string.isNilOrEmpty(info.abbr) then
            allname = allname.."("..info.abbr..")"
        end
        self.ui["m_lbName"..index]:setString(allname)
        self.ui["m_lbScore"..index]:setString(CC_CMDITOAL(atoi(_info.score)) or "")

        local headNode = self.ui["m_nodePlayer"..index]
        headNode:removeAllChildren()
        local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
        headNode:addChild(head)
    end
end

function MonsterHuntingRankView:refreshSelfNode()
    local myRank = self.ctrl:getSelfRankInfo()
    local info =  myRank.u_info or {}
    self.ui.m_selfRank:setVisible(not table.isNilOrEmpty(info))
    if table.isNilOrEmpty(info) then
        return
    end
    local selfRankNum = atoi(myRank.rank) or -1
    local rankStr = selfRankNum == -1 and getLang("684622") or tostring(selfRankNum)
    self.ui.m_lbMyRank:setString(rankStr)

    local allname = info.name or ""
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_lbMyName:setString(allname)
    self.ui.m_lbMyScore:setString(CC_CMDITOAL(atoi(myRank.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end

function MonsterHuntingRankView:refreshRank()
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

    if not self.params.rankRewards and self.ctrl.m_rankInfo.reward then
        self.params.rankRewards = self.ctrl.m_rankInfo.reward
    end
    if self.viewCtrl.m_state == ANNI11_ACT_STATE.RUNNING then
        self.v_endTime = GlobalDataCtr.changeTime(atoi(self.viewCtrl.m_showStartTime)/1000)
        self:updateRankTime()
    else
        self.ui.m_lbListDes:setString(getLang("10200544"))
    end
    
end

function MonsterHuntingRankView:scrollViewDidScroll(view)
    if not self.rankBack then 
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
    local rankInfo = self.ctrl.m_rankInfo
    if self.pageNum + 1 >= atoi(rankInfo.totalPage) then return end
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self.rankBack = false
        self.ctrl:reqGetRank(self.pageNum+1)
        self.pageNum = self.pageNum + 1
    end
end

function MonsterHuntingRankView:updateRankTime()

    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end
end

function MonsterHuntingRankView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        local str = getLang("52228094",CC_SECTOA(_time))
        self.ui.m_lbListDes:setString(str)
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.ui.m_lbListDes:setString(getLang("10200544"))
    end
end

function MonsterHuntingRankView:onRewardButtonClick()
    local rankReward = self.params.rankRewards or ""
    local view = Drequire("game.CommonPopup.CommonRankRewardView"):create({rankReward=rankReward})
    PopupViewController:addPopupView(view)
end

function MonsterHuntingRankView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function MonsterHuntingRankView:onClickPicBtn(pSender, event)
    local info = nil
    local tag = pSender:getTag()
    if tag <= 3 then
        info = self.m_rankTop3[tag] or {}
    elseif tag == 4 then
        info = self.ctrl:getSelfRankInfo()
    end
    if table.isNilOrEmpty(info) then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function MonsterHuntingRankView:onClickBtnFaq()
	local params = {}
    params.title = getLang("53119871")
    params.info = getLang("53119872")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function MonsterHuntingRankView:onEnter()
    UIComponent:call("showPopupView", 1)
    --UIComponent:call("hideReturnBtn")
    self:setTitleName(getLang("108100"))
    self.ctrl:reqGetRank(self.pageNum)
    registerScriptObserver(self, self.refreshRank, 'MSG_MonsterHunting_RANK')
end

function MonsterHuntingRankView:onExit()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    unregisterScriptObserver(self,  "MSG_MonsterHunting_RANK")
end

----------------------------------------------------------------
function ClashSettlementRankCell:create()
    local view = ClashSettlementRankCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"ClashSettlementRankCell.ccbi",0,nil,true,{"onClickHead"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function ClashSettlementRankCell:init()
    self.ctrl = require("game.WelfareIntegrate.MonsterHunting.MonsterHuntingController").getInstance()
	return true 
end 

function ClashSettlementRankCell:refreshCell(idx,_info)
    self.m_index = idx
    self.m_info = _info
    local info = _info.u_info
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    if uid == _info.id then
        local myRank = self.ctrl:getSelfRankInfo()
        info = myRank and myRank.u_info or info
    end
    local str = _info.rank == -1 and getLang("684622") or _info.rank
    self.ui.m_lbRank:setString(str)

    local allname = info.name or ""
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_lbName:setString(allname)
    self.ui.m_lbScore:setString(CC_CMDITOAL(atoi(_info.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end 

function ClashSettlementRankCell:onClickHead()
    if not self.m_info then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.m_info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end
----------------------------------------------------------------

return MonsterHuntingRankView