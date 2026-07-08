-- 老国王章节总页面
local OLegendChapterView = class("OLegendChapterView", 
	function() 
		return PopupBaseView:create() 
	end
)
OLegendChapterView.__index = OLegendChapterView
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendChapterView:create(groupId)
	local view = OLegendChapterView.new()
	Drequire("game.OutlandLegend.task.OLegendChapterView_ui"):create(view,1)
	if view:initView(groupId) == false then
		return nil
	end
  	return view
end

function OLegendChapterView:initView(groupId)
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_banner_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")

    self.curCollectedGroupId = groupId
    local curPointId = OL_Controller.currPointId
    local mapConfig = OL_MapController:getMapModule():getMapPointConfigById(curPointId)

    self.recommendChapter = mapConfig.recommend_chapter
    local key = PlayerInfoController:getUid().."_".."m_pNodeQuset"
    local state = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
    if state < 3 then
        local guideid = OL_ChapterController:getRecommendGroupId()
        self.recommendChapter = OL_ChapterController:getChapterIdByParam(guideid)
    end
    
    self.m_data = {}
    self.cellTbl = {}
    self.cellSelectedIdx = 0
	self.viewSize = self.ui.m_layerCenter:getContentSize()
    self:updateGroupIdPar()
	self:initTaskGroupTableView()
    self:refreshView(groupId,self.recommendChapter)
    self.ui.m_guideTest:setVisible(utils.isTestServer() and isFunOpenByKey('home_icons_testshow'))--引导test入口

	registerNodeEventHandler(self)
	return true
end

function OLegendChapterView:initTaskGroupTableView()
    self.m_tableView = CCTableView:create(cc.size(self.viewSize.width, self.viewSize.height ))
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    self:setAnchorPoint(ccp(0, 0))
    self.ui.m_layerCenter:addChild(self.m_tableView)
end

function OLegendChapterView:refreshView(taskGroupId,chapterid)
    local curchapter = chapterid
    if string.isNilOrEmpty(curchapter) then
        curchapter = OL_ChapterController:getChapterIdByParam(taskGroupId)
    end
    self.chapterData = self:getChaptersData()
    self.m_data = self:getChaptersDataById(curchapter, not string.isNilOrEmpty(curchapter))
    self.ui.m_taskBtnNode:setVisible(not string.isNilOrEmpty(self.curCollectedGroupId))
    self:updateTableView(self.cellSelectedIdx)
end

local groupCellHeight = 60
function OLegendChapterView:getCellHeightByType(data)
	local width, height = 640, 110
    local unFoldData = data.unFoldData
    if not table.isNilOrEmpty(unFoldData) then
        local vHeight = 0
        if #unFoldData.list > 0 then
            vHeight = #unFoldData.list*groupCellHeight
        end
        vHeight = vHeight + self:getChapterDescHeight(unFoldData,540,40) + 110 +50
        width, height = 640, vHeight
    end
	return width,height
end

function OLegendChapterView:getChapterDescHeight(data, lbWidth, offset)
    local dHeight = 30
    if not lbWidth then lbWidth = 480 end
    local desLabel = cc.Label:createWithSystemFont(getLang(data.desc), "Helvetica", 18, cc.size(lbWidth,0))
    dHeight = desLabel:getContentSize().height + offset
    return dHeight
end

function OLegendChapterView:cellSizeForTable(tab, idx)
    local width, height = 640, 110
	if idx < #self.m_data then
		local data = self.m_data[idx+1]
		width, height = self:getCellHeightByType(data)
	end
	return width, height
end

function OLegendChapterView:numberOfCellsInTableView(tab)
    return #self.m_data
end

function OLegendChapterView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.m_data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.OutlandLegend.task.OLegendChapterCell"):create()
    end
    cell:refreshCell(self.m_data[idx + 1], idx)
    self.cellTbl[idx] = cell
    return cell
end

function OLegendChapterView:updateUnfold(data)
    self:updateGroupIdPar()
    local cell = self.cellTbl[data.idx]
    if cell then
        self.preUnfoldHeight = self.unfoldHeight
        local chapterId = data.hasShow and "" or data.id
        if data.hasShow then
            self.m_data = self:getChaptersDataById("", false)
        else
            self.m_data = self:getChaptersDataById(data.id, true)
        end
        self:updateTableView(data.idx,true)
    end
end

function OLegendChapterView:getChaptersData()
    local cfg = OL_ChapterController:getChapterCfg()
	local data = {}
	for _, v in pairs(cfg) do
        if v and v.show == "1" then
            local oneTemp = clone(v)
            oneTemp.groups = self:getChapterGroupData(oneTemp)
            table.insert(data, oneTemp)
        end
	end
    local function sortByOrder( a,b )
		return atoi(a.order) < atoi(b.order)
	end
	table.sort(data, sortByOrder)
    return data
end

function OLegendChapterView:getChaptersDataById(chapterId, isShow)
    local unfoldHeight = 0
	local data = {}
	for _, v in pairs(self.chapterData) do
        local unfold = chapterId and v.id == chapterId
        v.hasShow = unfold
        v.unFoldData = unfold and v.groups or {}
        local width, height = self:getCellHeightByType(v)
        v.groupBgHeight = height
        v.groupIdPar = self.m_groupIdPar
        table.insert(data, v)
        if unfold then
            unfoldHeight = height-110
        end 
	end
    self.unfoldHeight = unfoldHeight
    return data
end

function OLegendChapterView:getChapterGroupData(chapterData)
    local groupIds = string.split(chapterData.task_group_ids,";")
	local groupData = {}
    for _, groupId in ipairs(groupIds) do
        local one = OL_ChapterController:getChapterGroupCfgById(groupId) or {}
        local v = clone(one)
        local curGroupData = OL_ChapterController:getChapterGroupDataById(v.id)
        v.collect = curGroupData.collect
        v.unlockState = self:checkUnLock(v.unlock_condition)
        table.insert(groupData, v)
    end
    local v = {list=groupData,desc=chapterData.desc}
    return v
end

function OLegendChapterView:updateTableView(idx, updUnfold)
    self.cellSelectedIdx = idx
    self.ui.m_lbTip:setVisible(table.isNilOrEmpty(self.m_data))
    local addHeight = 0
    for k=1, #self.m_data do
        local v = self.m_data[k]
        if idx+1 < k then
            local width, height = self:getCellHeightByType(v)
            addHeight = addHeight + height
        end
    end
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    local contentSizeH = self.m_tableView:getContentSize().height
    local y = self.viewSize.height - contentSizeH
    if self.preUnfoldHeight ~= nil and updUnfold then
        if self.unfoldHeight == 0 then
            y = offset.y + self.preUnfoldHeight
        else
            y = offset.y - (self.unfoldHeight-self.preUnfoldHeight)
            if y < -addHeight then
                y = -addHeight
            end
        end
    end
    self.m_tableView:setContentOffset(cc.p(0,y)) 
end

function OLegendChapterView:checkUnLock(conditions)
    if string.isNilOrEmpty(conditions) then return true end
	local temp = string.split(conditions, ";")
    for _, id in ipairs(temp) do
        local cfg = OL_MapController:getMapModule():getMapUnlockConfigById(id)
        if cfg.type == "1" then
            local count = OLegendItemController:getInstance():getItemModle():getItemCountById(cfg.key)
            if count < atoi(cfg.num) then
                return false
            end
        end
    end
    return true
end

function OLegendChapterView:reqChapterInfoBack(tbl)
    self.curCollectedGroupId = tbl.taskGroupId
	self:refreshView(tbl.taskGroupId,self.recommendChapter)
end

function OLegendChapterView:taskGroupCellClick(tbl)
    self:updateGroupIdPar()
    if tbl.unlockState == false then
        OL_ChapterController:openTaskConditionView(tbl)
        return
    end
    OL_ChapterController:openChapterTaskViewById(tbl.id)
end

function OLegendChapterView:refreshCollect(tbl)
    self.curCollectedGroupId = (tbl.collect == "1" and tbl.taskGroupId) and tbl.taskGroupId or ""
    self:playCollectAni()
    self:refreshView(tbl.taskGroupId)
end

function OLegendChapterView:playCollectAni()
    if string.isNilOrEmpty(self.curCollectedGroupId) then
        return
    end
    local curchapter = OL_ChapterController:getChapterIdByParam(self.curCollectedGroupId)
    local idx = -1
    for k=1, #self.m_data do
        local v = self.m_data[k]
        if v and v.id == curchapter then
			idx = k
            break
        end
    end
    local cellNode = self.cellTbl[idx-1]
    if not cellNode then return end
    local btnNode = cellNode.groupCells and cellNode.groupCells[self.curCollectedGroupId] or nil
    if btnNode then
        local btnNode = cellNode.groupCells[self.curCollectedGroupId]
        btnNode = btnNode.ui.m_collectBtn
        local wPos = btnNode:convertToWorldSpace(cc.p(0,0))
        local fromPos = self.ui.m_content:convertToNodeSpace(wPos)
        fromPos = ccp(fromPos.x+24.5, fromPos.y+20)
        local pic = CCLoadSprite:call("createSprite","Common666_butten_shoucang.png")
        self:addChild(pic)
        pic:setPosition(fromPos)

        local a = self.ui.m_taskBtnNode:convertToWorldSpace(cc.p(0,0))
        local toPos = self.ui.m_content:convertToNodeSpace(a)
        local moveto = cc.MoveTo:create(0.5, toPos)
        local scaleTo = cc.ScaleTo:create(0.5,0.1)
        local callFunc = cc.CallFunc:create(function()
            pic:removeFromParent()
        end)
        local sequence = cc.Sequence:create(moveto,callFunc)
        pic:runAction(cc.Spawn:create(scaleTo,sequence))
    end
end

function OLegendChapterView:updateGroupIdPar()
    local key = PlayerInfoController:getUid().."_".."m_pNodeQuset"
    if self.m_groupIdPar then
        self.m_groupIdPar = ""
        cc.UserDefault:getInstance():setIntegerForKey(key, 3)
        cc.UserDefault:getInstance():flush()
        return
    end

    local state = cc.UserDefault:getInstance():getIntegerForKey(key, 0)
    if state<3 then -- 引导
        self.m_groupIdPar = OL_ChapterController:getRecommendGroupId()
        LuaScriptGuideController:getInstance():push("54073546") --章节任务组引导
    end
end

function OLegendChapterView:refreshUpdate()
    OL_ChapterController:reqChapterRewardStatus()
end

function OLegendChapterView:refreshRedPt()
    self:updateTableView(self.cellSelectedIdx)
end

function OLegendChapterView:gotoMapPoint(pointId)
	PopupViewController:call('removePopupView', self)
	local curView = PopupViewController:call("getCurrentPopupView")
	if curView and curView.__cname == "OLegendBattleMainView" then
		PopupViewController:call('removePopupView', curView)
	end
end

function OLegendChapterView:onEnter() 
    gNotifierCenter:listen("outlandLegend_chapterInfo", self.reqChapterInfoBack, self) 
    gNotifierCenter:listen("outlandLegend_TaskGroupCellClick", self.taskGroupCellClick, self)
    gNotifierCenter:listen("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
    gNotifierCenter:listen("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
    gNotifierCenter:listen("outlandLegend_ChapterCellClick", self.updateUnfold, self)
    gNotifierCenter:listen("outlandLegend_ChapterUpdateRedPt", self.refreshUpdate, self)
    gNotifierCenter:listen("outlandLegend_chapterRewardStatus", self.refreshRedPt, self)

    OL_ChapterController:reqGetChapterInfo()
    OL_ChapterController:reqChapterRewardStatus()
end

function OLegendChapterView:onExit()
    gNotifierCenter:ignore("outlandLegend_chapterInfo", self.reqChapterInfoBack, self)
    gNotifierCenter:ignore("outlandLegend_TaskGroupCellClick", self.taskGroupCellClick, self)
    gNotifierCenter:ignore("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
    gNotifierCenter:ignore("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
    gNotifierCenter:ignore("outlandLegend_ChapterCellClick", self.updateUnfold, self)
    gNotifierCenter:ignore("outlandLegend_ChapterUpdateRedPt", self.refreshUpdate, self)
    gNotifierCenter:ignore("outlandLegend_chapterRewardStatus", self.refreshRedPt, self)
end

function OLegendChapterView:onClickTaskGroupBtn()
	OL_ChapterController:openChapterTaskViewById(self.curCollectedGroupId)
end

function OLegendChapterView:onCloseClick()
	self:call("closeSelf")
end

function OLegendChapterView:onClickGmGuide()
	local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
	PopupViewController:addPopupView(view)
end

return OLegendChapterView
