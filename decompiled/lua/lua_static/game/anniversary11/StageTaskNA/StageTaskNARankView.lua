-- 周年庆阶段活动-排行
local StageTaskNARankView = class("StageTaskNARankView", PopupBaseView)
local StageTaskNARankCell = class("StageTaskNARankCell", cc.TableViewCell)

function StageTaskNARankView:create(params) 
    local view = StageTaskNARankView.new()
    Drequire("game.anniversary11.StageTaskNA.StageTaskNARankView_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function StageTaskNARankView:initView(params)
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
    self.defalutPageIdx = params and params.pageIdx or 1
    self.pageIndex = -1
    self.curSel = -1
    self.m_rankInfo = {}
    self.m_rankData = {}
    self.rewardNodePosY = self.ui.m_rewardNode:getPositionY()
    self.stageList = self.ctrl:getStageList()
    self.pageNum = 0
    if #self.stageList > 1 and not self.tabNode then
        local params = {
            ccbi = "StageTaskTabBtn.ccbi",
            tabList = self.stageList,
            m_tabNode = self.ui.m_tabNode,
            changeTabSelect = function(idx)
                self:changeTabSelect(idx)
            end
        }
        self.tabNode = Drequire("game.anniversary11.Anniversary11TabNode"):create(params)
        self.ui.m_tabNode:addChild(self.tabNode)
    end
    self:initTableView()
    self:changePage(self.defalutPageIdx)
    return true
end

function StageTaskNARankView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode1:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode1:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

local cellHeight = 90
function StageTaskNARankView:cellSizeForTable(tab, idx)
    return 640,cellHeight
end 

function StageTaskNARankView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_rankData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_rankData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = StageTaskNARankCell:create()
	end
	cell:refreshCell(luaIndex,itemData)
	return cell
end 

function StageTaskNARankView:numberOfCellsInTableView()
    return #self.m_rankData
end 

function StageTaskNARankView:onClickPage(pSender, event)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local tag = pSender:getTag()
    self:changePage(tag)
end

function StageTaskNARankView:changePage( index )
	if self.pageIndex==index then
		return
	end
	self.pageIndex = index
    self.pageNum = 0
    for i=1,2 do
        self.ui["m_pageBtn"..i]:setEnabled(index ~= i)
    end

    local showStageTab = index == 1 and #self.stageList > 1
    self.ui.m_tabNodeRoot:setVisible(showStageTab)
    local posY = showStageTab and self.rewardNodePosY or self.rewardNodePosY+110
    self.ui.m_rewardNode:setPositionY(posY)
    local size = self.ui.m_listNode2:getContentSize()
    local height = self.pageIndex == 2 and size.height or size.height-107
    local cSize = cc.size(size.width, height)
    self.ui.m_listNode1:setContentSize(cSize)
    self.m_tableView:setViewSize(cSize)

    if self.curSel == -1 and index == 1 then
        local defaultIdx = self.ctrl.m_currentStage~=-1 and self.ctrl.m_currentStage or 1
        self:changeTabSelect(defaultIdx, true)
        return
    end
    self:refreashData(true)
    self:updateTime(0)
end

function StageTaskNARankView:changeTabSelect(idx, isInit)
    if self.curSel == idx then
        return
    end
    if not isInit then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end
    self.curSel = idx
    self.pageNum = 0
    local topTableView = self.tabNode and self.tabNode.topTableView or {}
    for i=1,#topTableView do
        topTableView[i]:updateSelect(self.curSel == i)
    end
    self:refreashData(true)
    self:updateTime(0)
end

function StageTaskNARankView:refreashData(isReq)
    local stageNum = self.pageIndex == 2 and 0 or self.curSel
    if isReq then
        self.ctrl.cmd:reqScoreRank(stageNum, self.pageNum)
    end

    local rankInfo,rankData = self.ctrl:getRankInfoByStage(stageNum,self.pageNum)
    self.m_rankInfo = rankInfo
    self.m_rankData = rankData
    self.m_tableView:reloadData()
    self.ui.m_lbListTip:setVisible(#self.m_rankData == 0)
    if self.pageIndex == 1 then
        local name = self.stageList[self.curSel] and getLang(self.stageList[self.curSel].name) or ""
        local str = string.format("%s%s", getLang("53119817",self.curSel), name)
        self.ui.m_stageTxt:setString(str)
    end
    self.m_currentStage = self.ctrl.m_currentStage~=-1 and self.ctrl.m_currentStage or 1
    self.ui.m_timeNode:setVisible(self.ctrl.m_currentStage ~= -1 and (self.curSel==self.ctrl.m_currentStage or self.pageIndex == 2))
    local str = ""
    if self.pageIndex == 1 and self.curSel~=self.m_currentStage then
        str = self.curSel>self.m_currentStage and getLang("52665918") or getLang("10200544")
    end
    if self.ctrl.m_currentStage==-1 then
        str = getLang("10200544")
    end
    self.ui.m_lbText:setString(str)

    self:refreshSelfNode(rankInfo)
end

function StageTaskNARankView:refreshSelfNode(rankInfo)
    local myRank = (rankInfo and rankInfo.myRank) or {}
    local info =  myRank.u_info or {}
    self.ui.m_selfNode:setVisible(not table.isNilOrEmpty(info))
    if table.isNilOrEmpty(info) then
        return
    end
    local selfRankNum = atoi(myRank.rank) or -1
    local rankStr = selfRankNum == -1 and getLang("150290") or tostring(selfRankNum)
    self.ui.m_numText:setString(rankStr)

    local allname = ""
    local name = info.name or ""
    if myRank.sid then
        allname = "#"..myRank.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_text1:setString(name)
    self.ui.m_text2:setString(allname)
    self.ui.m_text3:setString(CC_CMDITOAL(atoi(myRank.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end

function StageTaskNARankView:refreshRank(dict)
    local tbl = dictToLuaTable(dict)
	local pageNum = tonumber(tbl.infoDic.page)
    self.rankBack = true
    if pageNum >= self.pageNum then
        self.pageNum = pageNum
    end
    local miny = self.m_tableView:minContainerOffset().y
	local pos = self.m_tableView:getContentOffset()
    self:refreashData()

	local mincurry = self.m_tableView:minContainerOffset().y
	pos.y = pos.y - miny + mincurry
	self.m_tableView:setContentOffset(pos)
end

function StageTaskNARankView:scrollViewDidScroll(view)
    if not self.rankBack then 
        return 
    end
    local mindy = self.m_tableView:minContainerOffset().y
    local dy = self.m_tableView:getContentOffset().y
    local stageNum = self.pageIndex == 2 and 0 or self.curSel
    local rankInfo = self.ctrl:getRankInfoByStage(stageNum)
    if self.pageNum+1 >= atoi(rankInfo.pageNum) then return end
	local dy = self.m_tableView:getContentOffset().y
    if dy > 0 then
        self.rankBack = false
        self.ctrl.cmd:reqScoreRank(stageNum, self.pageNum+1)
    end
end

function StageTaskNARankView:onClickReward()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local view = Drequire("game.anniversary11.StageTaskNA.StageTaskNARewardView"):create()
    PopupViewController:addPopupView(view)
end

function StageTaskNARankView:onClickBtnBack()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function StageTaskNARankView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local str = getLang(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", self.ctrl.activityId, "desc_info"))
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(str)
    PopupViewController:addPopupView(view)
end

function StageTaskNARankView:onClickHead()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local info = self.ctrl:getSelfRankInfo()
    if table.isNilOrEmpty(info) then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end

function StageTaskNARankView:onEnter()
    UIComponent:call("showPopupView", 1)
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
    self:updateTime(0)
    registerScriptObserver(self, self.refreshRank, "MSG_STAGETASKNA_RANK")
end

function StageTaskNARankView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self,  "MSG_STAGETASKNA_RANK")
end

function StageTaskNARankView:updateTime(dt)
    if self.ctrl.m_currentStage==-1 then return end
    if self.pageIndex == 1 and self.curSel~=self.m_currentStage then return end
    local stageData = self.ctrl.m_allRankInfo
    if self.pageIndex == 1 then
        stageData = self.stageList[self.curSel]
    end
    if not stageData then return end

    local endTime = stageData and atoi(stageData.endTime)/1000 or 0
    local left = endTime - getTimeStamp()
    self.ui.m_timeNode:setVisible(left > 0)
    if left > 0 then
        self.ui.m_lbText:setString("")
        self.ui.m_lbTime:setString(getLang("53119822")..format_time(left))
    else
        self.ui.m_lbTime:setString("")
	end
end

----------------------------------------------------------------
function StageTaskNARankCell:create()
    local view = StageTaskNARankCell:new()
	utils.getExtendClass( "Template_ui" ):create(view,"StageTaskNARankCell.ccbi",0,nil,true,{"onClickHead"})
	if view:init() then
		return  view
	end 
	return nil 
end  

function StageTaskNARankCell:init()
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
	return true 
end 

function StageTaskNARankCell:refreshCell(idx,_info)
    self.m_index = idx
    self.m_info = _info
    local info = _info.u_info
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    if uid == _info.id then
        local myRank = self.ctrl:getSelfRankInfo()
        info = myRank and myRank.u_info or info
    end
    
    for i=1,3 do
        self.ui["m_sprBG"..i]:setVisible(self.m_index == i)
        self.ui["m_numspr"..i]:setVisible(self.m_index == i)
    end
    self.ui.m_numText:setVisible(self.m_index > 3)  
    if self.m_index > 3 then
        self.ui.m_numText:setString(CC_ITOA(self.m_index))
    end
    self.ui["m_sprBG4"]:setVisible(self.m_index > 3)

    local allname = ""
    local name = info.name or ""
    if _info.sid then
        allname = "#".._info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_text1:setString(name)
    self.ui.m_text2:setString(allname)
    self.ui.m_text3:setString(CC_CMDITOAL(atoi(_info.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end 

function StageTaskNARankCell:onClickHead()
    if not self.m_info then return end
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.m_info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end
----------------------------------------------------------------

return StageTaskNARankView