-- 老国王章节任务详情页
local OLegendChapterTaskView = class("OLegendChapterTaskView", 
	function() 
		return PopupBaseView:create() 
	end
)
OLegendChapterTaskView.__index = OLegendChapterTaskView
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()

function OLegendChapterTaskView:create(groupId)
	local view = OLegendChapterTaskView.new()
	Drequire("game.OutlandLegend.task.OLegendChapterTaskView_ui"):create(view,1)
	if view:initView(groupId) == false then
		return nil
	end
	return view
end

function OLegendChapterTaskView:initView(groupId)
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_slow_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_banner_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_detail_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_detail_face2")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

	self.groupId = groupId
	self.data = OL_ChapterController:getChapterGroupCfgById(groupId)
	if self.data == nil then
		MyPrint("task is nill")
		return false
	end
	self.mapModule = OL_MapController:getMapModule()
	self.viewSize = self.ui.m_layerCenter:getContentSize()
	self.isGetReward = false
	self.cellTbl = {}
	self.oldCollect = OL_ChapterController:getCurCollectedTaskGroupId()
	self:initTaskBlockTableView()

	self:updateView(self.groupId)
	
	self.ui.m_guideTest:setVisible(utils.isTestServer() and isFunOpenByKey('home_icons_testshow'))--引导test入口
	return true
end

function OLegendChapterTaskView:updateView(groupId)
	local data = OL_ChapterController:getChapterGroupCfgById(groupId)
	if data == nil then
		return 
	end
	self.groupId = groupId
	self.data = data
	self:refreshView()
end

function OLegendChapterTaskView:refreshView(tbl)
	self.curGroupData = OL_ChapterController:getChapterGroupDataById(self.groupId)
	self.showData = self:getBlockData()
	self:refreshCollect(self.curGroupData, true)

	local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    local contentSizeH = self.m_tableView:getContentSize().height
	local y = self.viewSize.height - contentSizeH
	if tbl then
		y = offset.y
		self.isGetReward = true
	end
	self.m_tableView:setContentOffset(cc.p(0,y))
end

function OLegendChapterTaskView:refreshCollect(tbl, skipAni)
	local isCollect = tbl.collect == "1"
	local function fnishCb()  
        local curCollect = OL_ChapterController:getCurCollectedTaskGroupId()
		local showTaskBtn = not string.isNilOrEmpty(curCollect) and curCollect~=self.groupId
		self.ui.m_taskBtnNode:setVisible(showTaskBtn)
    end
	local isPlay = false
	local curCollect = OL_ChapterController:getCurCollectedTaskGroupId()
	if isCollect and not skipAni and (self.oldCollect~="" and self.oldCollect~=self.groupId) then
		isPlay = true
	end
	self.oldCollect = OL_ChapterController:getCurCollectedTaskGroupId()
	if isPlay then
		self:playCollectAni(fnishCb)
		return
	end
	fnishCb()
end

function OLegendChapterTaskView:playCollectAni(fnishCb)
	local cellNode = self.cellTbl[1]
    if not cellNode then return end
    if not cellNode.ui.m_collectBtn then return end
	local btnNode = cellNode.ui.m_collectBtn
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
		if fnishCb then
			fnishCb()
		end
	end)
	local sequence = cc.Sequence:create(moveto,callFunc)
	pic:runAction(cc.Spawn:create(scaleTo,sequence))
end

function OLegendChapterTaskView:getBlockData()
	local blockIdsStr = self.data.task_block_ids
	local arr = string.split(blockIdsStr, ";")
	local list = {}
	table.insert(list, {showType = 3, data = self.data, curGroupData=self.curGroupData})
	for index, blockId in ipairs(arr) do
		local taskBlock = OL_ChapterController:getChapterBlockCfgById(blockId)
		local blockData = OL_ChapterController:getTaskBlockDataById(blockId)
		local subtaskIds = (taskBlock and taskBlock.subtask_ids) or ""
		local subList = self:getDealSubTaskData(subtaskIds, blockData) or {}
		if #subList > 0 then
			table.insert(list, {showType = 0, title = taskBlock.name})
			for _, v2 in ipairs(subList) do
				table.insert(list, {showType = 1, list = v2})
			end
			if taskBlock.reward then
				local receivestate = blockData and blockData.receives or "0"
				table.insert(list, {showType = 2, id = blockId, receives = receivestate, reward=taskBlock.reward})
			end
		end
	end
	return list
end

function OLegendChapterTaskView:getDealSubTaskData(subtaskIds, blockData)
	if string.isNilOrEmpty(subtaskIds) then return end
	
	local list = blockData and blockData.list or {}
	local tempTbl = {}
	local arr = string.split(subtaskIds, ";")
	local count = 2
	for k=1, #(arr or {}) do
		local subTaskId = arr[k]
		local rowIdx = math.floor((k - 1) / count) + 1
		local cowCellIdx = (k % count) ==0 and count or (k % count)
		if not tempTbl[rowIdx] then
			tempTbl[rowIdx] = {}
		end
		local subTaskCfg = OL_ChapterController:getChapterSubtaskCfgById(subTaskId) or {}
		tempTbl[rowIdx][cowCellIdx] = {cfg = subTaskCfg, subProData = list[subTaskId]}
	end
	return tempTbl
end

function OLegendChapterTaskView:initTaskBlockTableView()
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

-- showType0标题;1任务行;2奖励;3banner
function OLegendChapterTaskView:getCellHeightByType(showType)
	local width, height = 640, 55
	if showType == 1 then
		width, height = 640, 90
	elseif showType == 2 then
		width, height = 640, 160
	elseif showType == 3 then
		width, height = 640, 365
	end
	return width,height
end

function OLegendChapterTaskView:cellSizeForTable(tab, idx)
    local data = self.showData[idx+1]
	if data then
		return self:getCellHeightByType(data.showType)
	end
	return 640, 55
end

function OLegendChapterTaskView:numberOfCellsInTableView(tab)
    return #self.showData
end

function OLegendChapterTaskView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.showData) then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.OutlandLegend.task.OLegendChapterTaskCell"):create(self.showData[idx + 1], idx)
    end
    cell:refreshCell(self.showData[idx + 1], idx)
	self.cellTbl[idx + 1] = cell
    return cell
end

function OLegendChapterTaskView:onEnter() 
	OL_ChapterController:reqChapterTaskGroupInfo(self.groupId)
	gNotifierCenter:listen("outlandLegend_TaskGroupInfo", self.refreshView, self)
	gNotifierCenter:listen("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
	gNotifierCenter:listen("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
	gNotifierCenter:listen("outlandLegend_TaskBlockReward", self.refreshView, self)
	gNotifierCenter:listen("outlandLegend_TaskClickCollect", self.onCollectClick, self)
end

function OLegendChapterTaskView:onExit()
	gNotifierCenter:ignore("outlandLegend_TaskGroupInfo", self.refreshView, self)
	gNotifierCenter:ignore("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
	gNotifierCenter:ignore("outlandLegend_TaskGroupCollectChange", self.refreshCollect, self)
	gNotifierCenter:ignore("outlandLegend_TaskBlockReward", self.refreshView, self)
	gNotifierCenter:ignore("outlandLegend_TaskClickCollect", self.onCollectClick, self)
end

function OLegendChapterTaskView:gotoMapPoint(pointId)
	gNotifierCenter:trigger("outlandLegend_select_map_point",pointId)
	PopupViewController:call('removePopupView', self)
end

function OLegendChapterTaskView:onCollectClick()
	if table.isNilOrEmpty(self.curGroupData) then return end
	local collect = self.curGroupData.collect == "1" and 0 or 1
	OL_ChapterController:reqChangeTaskGroupCollectState(self.groupId, collect)
end

function OLegendChapterTaskView:onClickChapterBtn()
	local groupId = OL_ChapterController:getCurCollectedTaskGroupId()
	self:updateView(groupId)
end

function OLegendChapterTaskView:onCloseClick(pSender, event)
	if self.isGetReward then
		gNotifierCenter:trigger("outlandLegend_ChapterUpdateRedPt")
	end
	self:call("closeSelf")
end

function OLegendChapterTaskView:onClickGmGuide()
	local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
	PopupViewController:addPopupView(view)
end

return OLegendChapterTaskView
