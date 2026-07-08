-- 王座活动
local FightForThroneView = class("FightForThroneView", cc.Node)
local FightForThroneController = require("game.WelfareIntegrate.FightForThrone.FightForThroneController")
local ACTSTATE = FightForThroneController.ACT_STATE

function FightForThroneView:create(id, viewSize) 
    local view = FightForThroneView.new()
    Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneView_ui"):create(view,1,viewSize)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function FightForThroneView:initView(id)
    CCLoadSprite:call("loadDynamicResourceByName", "FightForThroneBg_face")
    CCLoadSprite:call("loadDynamicResourceByName", "FightForThrone_face")
    self.ctrl = require("game.WelfareIntegrate.FightForThrone.FightForThroneController").getInstance()
    self.m_id = id
    self.actObj = ActivityController:call("getActObj", tostring(id))
	if not self.actObj then
		return false
	end
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_currentRoundEndTime)/1000)
    self.m_tabShowData = {}
    self:initTableView()

    return true
end

function FightForThroneView:refreshView(isForce)
    self.m_info = self.ctrl:getInfo()
    self.goData = {}
    self.v_endTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_currentRoundEndTime)/1000)
    local state = self.ctrl.m_nowStageNum
    self.curState = state
    self.ui.m_content:setVisible(state == ACTSTATE.RUNNING)
    self.ui.m_centerNode:setVisible(state >= ACTSTATE.RUNNING)
    self.ui.m_bannerSpr3:setVisible(state == ACTSTATE.RUNNING)
    self.ui.m_bannerSpr4:setVisible(state == ACTSTATE.SHOW)
    local showPre = state == ACTSTATE.PREVIEW
    self.ui.m_preContentNode:setVisible(showPre)
    if not showPre then
        self.ui.m_preContentNode:removeAllChildren()
    end
    self.ui.m_contentEnd:setVisible(state == ACTSTATE.SHOW)
    self.ui.m_bgPre:setVisible(showPre)
    self.ui.m_preRewardBtn:setVisible(showPre)
    
    if state == ACTSTATE.RUNNING then
        self:refreshViewRunning(state)
    elseif state == ACTSTATE.PREVIEW  then
        local preNode = self.ui.m_preContentNode:getChildByTag(1001)
        local function reqDataFunc ()
            self.ctrl:reqData()
        end
        local previewEndTime = GlobalDataCtr.changeTime(atoi(self.ctrl.m_currentRoundEndTime)/1000)
        local pre_ui = "game.WelfareIntegrate.FightForThrone.FightForThronePreNode_ui"
        local preParams = {actId=self.m_id,ctrl=self.ctrl,ccb_ui=pre_ui,timeoffReqFunc=reqDataFunc,previewEndTime=previewEndTime}
        if not preNode then
            preNode = Drequire("game.anniversary11.Anniversary11PreNode"):create(preParams)
            preNode:setTag(1001)
            self.ui.m_preContentNode:addChild(preNode)
        else
            preNode:refreshNode(preParams)
        end
    elseif state == ACTSTATE.SHOW then -- 结算期
        self:refreshViewEnd(state)
    end
end

function FightForThroneView:refreshRankNode()
    local rankStr = atoi(self.m_info.myRank)
    if rankStr <= 0 then
        rankStr = getLang("52793456")
    end
    self.ui.m_rank:setString(rankStr)
    self.ui.m_myPoint:setString(atoi(self.m_info.myPoints))
    local lbTxtRankSize = self.ui.m_rankTxt:getContentSize()
    self.ui.m_rank:setPositionX(self.ui.m_rankTxt:getPositionX() + lbTxtRankSize.width + 5)
    local lbTxtScoreSize = self.ui.m_myPointTxt:getContentSize()
    self.ui.m_myPoint:setPositionX(self.ui.m_myPointTxt:getPositionX() + lbTxtScoreSize.width + 5)
end

function FightForThroneView:refreshTabBtns(state, defaultTag)
    defaultTag = defaultTag or 1
    local nameList = {getLang("52793390"),getLang("52793391")}
    if state == ACTSTATE.SHOW then
        nameList = {getLang("52793412"),getLang("52793391")}
    end
    for index = 1, 2 do
        local tabBtn = self.ui["m_tabBtn" .. index]
        tabBtn:setEnabled(index ~= defaultTag)
        CCCommonUtilsForLua:setButtonTitle(tabBtn, nameList[index])
    end
    self:refreshTabUI(defaultTag)
    self.curTag = defaultTag
end

function FightForThroneView:refreshViewRunning(state)
    self.ui.m_lbState:setString(getLang("52793403"))
    self:refreshTabBtns(state)
end

function FightForThroneView:refreshViewEnd(state)
    self:initTableViewEnd()
    self.ui.m_lbState:setString(getLang("52793404"))
    self:refreshTabBtns(state)
end

function FightForThroneView:initTableView()
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end
	self.m_tableView:reloadData()
end

function FightForThroneView:initTableViewEnd()
    if not self.m_tableViewEnd then
        local size = self.ui.m_endListNode:getContentSize()
        local winSize = cc.Director:getInstance():getIFWinSize()
        if winSize.height > 1139 then 
            size = self.ui.m_endListNodeRef:getContentSize()
            self.ui.m_endListNode:setContentSize(size)
        end

        self.m_tableViewEnd = cc.TableView:create(size)
        self.m_tableViewEnd:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableViewEnd:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableViewEnd:setDelegate()
        self.m_tableViewEnd:registerScriptHandler(function(tab, idx) return self:cellSizeForTableEnd(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableViewEnd:registerScriptHandler(function(tab, idx) return self:tableCellAtIndexEnd(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableViewEnd:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_endListNode:addChild(self.m_tableViewEnd)
        self.m_tableViewEnd:setTouchEnabled(winSize.height <= 1139)
    end
	self.m_tableViewEnd:reloadData()
end

function FightForThroneView:cellSizeForTable(tab, idx)
    local itemData = self.m_tabShowData and self.m_tabShowData[idx+1] or {}
    if itemData.showType == 1 then
        return 640,180
    elseif itemData.showType == 2 then
        if itemData.subType == 4 then
            return 640,122
        end
        return 640,180
    else
        return 640,135
    end
end 

function FightForThroneView:tableCellAtIndex(tab, idx)
	if idx >= #self.m_tabShowData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_tabShowData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneCell"):create()
	end
	cell:refreshCell(itemData,luaIndex)
	return cell
end 

function FightForThroneView:numberOfCellsInTableView()
    return #self.m_tabShowData
end

function FightForThroneView:cellSizeForTableEnd(tab, idx)
    return 640,600
end 

function FightForThroneView:tableCellAtIndexEnd(tab, idx)
	if idx >= #self.m_tabShowData then return end
    local luaIndex  = idx +1 
	local itemData =  self.m_tabShowData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneEndCell"):create()
	end
	cell:refreshCell(itemData,luaIndex)
	return cell
end 

function FightForThroneView:refreshViewForce()
    self:refreshView(true)
end

function FightForThroneView:onClickTip()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local params = {}
    params.title = getLang("52793388")
    params.info = getLang("52793389")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function FightForThroneView:onClickRank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneRankView"):create()
    PopupViewController:addPopupView(view)
end

function FightForThroneView:onClickRewardPre()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneRewardView"):create()
    PopupViewController:addPopupView(view)
end

function FightForThroneView:onClickGoThrone()
    if not self.m_info.pointIndex then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local pointIndex = self.m_info.pointIndex
    PopupViewController:call("forceClearAll", true)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        local point = WorldController:call("getPointByIndex", tonumber(pointIndex))
        WorldMapView:call("gotoTilePoint",point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, tonumber(pointIndex))
    end
end

function FightForThroneView:onClickTreatment()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctrl:showTreatmentView()
end

function FightForThroneView:onClickMyPoint()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.FightForThrone.FightForThroneMyPointView"):create()
    PopupViewController:addPopupView(view)
end

function FightForThroneView:onClickTab(pSender, event)
    local tag = pSender:getTag()
    if tag == self.curTag then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:refreshTabUI(tag)
    self.curTag = tag
end

function FightForThroneView:refreshTabUI(tabNum, isForce)
    if tabNum == self.curTag and not isForce then return end
    for index = 1, 2 do
        self.ui["m_tabBtn" .. index]:setEnabled(index ~= tabNum)
    end
    local state = self.ctrl.m_nowStageNum
    self.ui.m_goThroneBtn:setVisible(state == ACTSTATE.RUNNING and tabNum == 1)
    self.ui.m_treatmentBtn:setVisible(state == ACTSTATE.SHOW and tabNum == 1)
    self.ui.m_endListNode:setVisible(state == ACTSTATE.SHOW and tabNum == 1)
    self.ui.m_myRankNode:setVisible(tabNum == 2)
    self.ui.m_bottomBtns:setVisible(tabNum == 1)
    local listData = self:getShowData(tabNum, state)
    self.m_tabShowData = listData
    
    if state == ACTSTATE.RUNNING then
        self.ui.m_listNode:setVisible(true)
        self.m_tableView:reloadData()
    elseif state == ACTSTATE.SHOW then
        self.ui.m_listNode:setVisible(tabNum == 2)
        if tabNum == 1 then
            self.m_tableViewEnd:reloadData()
        else
            self.m_tableView:reloadData()
        end
    end
    if tabNum == 2 then
        self:refreshRankNode()
    end
end

function FightForThroneView:getShowData(tabNum, state)
    local showData = {}
    if tabNum == 2 then
        showData = self.ctrl.m_rewardPoints
    end
    if state == ACTSTATE.RUNNING then
        if tabNum == 1 then
            showData = self.ctrl.m_occupyData
        end
    elseif state == ACTSTATE.SHOW then
        if tabNum == 1 then
            showData = {{occupyDetail=self.m_info.occupyDetail}}
        end
    end
    return showData
end

function FightForThroneView:updateTime()
    if not self.curState or (self.curState and (self.curState ~= ACTSTATE.RUNNING and self.curState ~= ACTSTATE.SHOW)) then
        return
    end
    local _endTime = self.v_endTime
    if self.curState == ACTSTATE.RUNNING then
        _endTime = self.v_endTime
    end
	local now = LuaController:call("getWorldTime")
	if now < _endTime then
		local leftTime = _endTime - now 
        self.ui.m_lbTime:setString(format_time(leftTime))
	else
        if not self.hasReqNextEndTime then
            self.hasReqNextEndTime = true
            self.ctrl:reqData()
        end
        self.ui.m_lbTime:setString("00:00:00")
	end
end

function FightForThroneView:onEnter()
    self.ctrl:reqData()
    registerScriptObserver(self, self.refreshViewForce, 'MSG_FIGHTFORTHRONE_DATA')

    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
end

function FightForThroneView:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self,  "MSG_FIGHTFORTHRONE_DATA")
end

return FightForThroneView