-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 科技树页面

local ForeignCiviTechTreeView = class("ForeignCiviTechTreeView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local cell_dw = 80
local cell_dh = 92
local start_pos_x = -160
function ForeignCiviTechTreeView:ctor(civiType,chapterId)
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechTreeView.ccbi",0,nil,true)
	self:initView(civiType,chapterId)
end

function ForeignCiviTechTreeView:initView(civiType,chapterId)
    self.m_civiType = civiType
	self.m_chapterId = chapterId
    ForeignCiviTechController:getEvent('researchBeganEvent'):add(self.refreshView,self)
    ForeignCiviTechController:getEvent('finishSearchEvent'):add(self.refreshView,self)
    ForeignCiviTechController:getEvent('endCDSearchEvent'):add(self.refreshView,self)
	registerScriptObserver(self, self.refreshDirectUpNodeNumber, MSG_TOOL_CHANGE)

    self.scrollView = cc.ScrollView:create()
	self.scrollView:setViewSize(self.ui.m_listNode:getContentSize())
	self.ui.m_listNode:addChild(self.scrollView)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setContentSize(self.ui.m_listNode:getContentSize())
	self.scrollView:setDelegate()
	self.scrollView:setPosition(cc.p(0, 0))
	self.scrollView:setAnchorPoint(cc.p(0, 0))
	self.m_cellNode = cc.Node:create()
	self.m_cellNode:setPositionX(320)
	self.m_lineNode = cc.Node:create()
	self.m_lineNode:setPositionX(320)
	self.scrollView:addChild(self.m_lineNode)
	self.scrollView:addChild(self.m_cellNode)

	local nodeBgTbl = {
		[0] = {"xinwenming_chuancheng_jinengBG.png", "xinwenming_chuancheng_jinengBG2.png"},
		[1] = {"ForeignCiviTech_yongyejinengBG.png", "ForeignCiviTech_yongyekejiBG.png"},
		[2] = {"xinwenming_ytldsjinengBG2.png", "xinwenming_ytldskejiBG.png"},
		[3] = {"xinwenming_aidajinengBG.png", "xinwenming_aidakejiBG.png"},
		[4] = {"ForeignCiviTechHolyLand_bg3.png", "ForeignCiviTechHolyLand_bg4.png"},
	}
    utils.resetSpriteFrame(self.ui.m_treeBg, nodeBgTbl[atoi(civiType)][1], nodeBgTbl[1][1] )
    utils.resetSpriteFrame(self.ui.m_treeCiviTypeBg, nodeBgTbl[atoi(civiType)][2], nodeBgTbl[1][2])
	utils.formatBgSprite(self.ui.m_treeBg)
	local screenSize = cc.Director:getInstance():getWinSize()
	local sub_width = civiType == '2' and 34 or 12
	self.ui.m_treeCiviTypeBg:setPreferredSize(cc.size(screenSize.width - sub_width, screenSize.height - 100))
	if civiType == '1' then
		cell_dw = 85
		cell_dh = 95
		start_pos_x = -170
	elseif civiType == '2' then
		cell_dh = 80
	end

	self.scienceIds = ForeignCiviTechController:getValidScienceIdsByChapterCiviType(civiType, chapterId)
    self:refreshView()

	if civiType == '4' then
		self.ui.m_nameAndPro:setColor(cc.c3b(255,255,255))
	end
end

function ForeignCiviTechTreeView:refreshView()
    self:refreshScrollView()
	self:refreshProcess()
	self:refreshDirectUpNode()
end

function ForeignCiviTechTreeView:refreshDirectUpNodeNumber()
	if self.ui.m_directUpNode:isVisible() then
		local node = self.ui.m_directUpNode:getChildByTag(1)
		if node then
			node:refreshItem()
		end
	end
end

function ForeignCiviTechTreeView:refreshProcess()
	local sdata = ForeignCiviTechController:getScienceDataById(self.scienceIds[1])
	if sdata then
		local chapterName = getLang(sdata:getChapterName())
		self.ui.m_titleTxt:setString(chapterName)
		local pro = ForeignCiviTechController:getChapterProcess(self.m_civiType, self.m_chapterId)
		local proTxt = tostring(math.floor(pro * 100 + 0.5))
		self.ui.m_nameAndPro:setString(getLang('52247192', chapterName, proTxt))
	end
end

function ForeignCiviTechTreeView:refreshDirectUpNode()
	local process = ForeignCiviTechController:getChapterProcess(self.m_civiType, self.m_chapterId)
	self.directUpItemStr = ForeignCiviTechController:getForeignCivilizationChapterXmlData(self.m_civiType, self.m_chapterId)
	if self.directUpItemStr and process < 1 and CCCommonUtilsForLua:isFunOpenByKey("foreign_civilization_research_max") then
		self.directUpItemStr = self.directUpItemStr.itemId .. ";" .. self.directUpItemStr.itemNum
		local showDirectUp = true
		self.ui.m_directUpNode:setVisible(showDirectUp)
		if showDirectUp then
			local node = self.ui.m_directUpNode:getChildByTag(1)
			if not node then
				local function cbFun ()
					local function confirmFunc ()
						ForeignCiviTechController:requireResearchMax(self.m_civiType, self.m_chapterId)
					end
					YesNoDialogExp(getLang("53109802"), getLang("52247318"), confirmFunc, {itemCostStr=self.directUpItemStr})
				end
				node = Drequire("game.CommonPopup.DirectUpNode"):create({directCostStr = self.directUpItemStr,confirmFunc = cbFun})
				node:setTag(1)
				self.ui.m_directUpNode:addChild(node)
			end
			node:refreshItem()
		end
	else
		self.ui.m_directUpNode:setVisible(false)
	end
end

function ForeignCiviTechTreeView:onCleanup()
	ForeignCiviTechController:getEvent('researchBeganEvent'):remove(self.refreshView,self)
    ForeignCiviTechController:getEvent('finishSearchEvent'):remove(self.refreshView,self)
    ForeignCiviTechController:getEvent('endCDSearchEvent'):remove(self.refreshView,self)
	unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function ForeignCiviTechTreeView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function ForeignCiviTechTreeView:onExit()
	self.getRefreshPosition = self.scrollView:getContentOffset()
end

function ForeignCiviTechTreeView:refreshScrollView(  )
	if self.m_notFirstRefresh then
		self.getRefreshPosition = self.scrollView:getContentOffset()
	end
	self.m_notFirstRefresh = true
	self:refreshCells()
	self:refreshLines()
end

function ForeignCiviTechTreeView:drawLine( sl, sr, el, er, bActive )
	local civiType = tonumber(self.m_civiType)
	local _type ={
		[0] = 0,
		[1] = 0,
		[2] = 2,
		[3] = 3,
		[4] = 4,
	}
	local spx = start_pos_x + (sr - 1) * cell_dw
	local spy = -(sl - 1) * cell_dh
	local epx = start_pos_x + (er - 1) * cell_dw
	local epy = -(el - 1) * cell_dh
	local picName = "ForeignCiviTech_line1.png"
	local line2Tbl = {
		[0] = "ForeignCiviTechAtlantis_line",
		[1] = "ForeignCiviTech_line",
		[2] = "ForeignCiviTechAtlantis_line",
		[3] = "ForeignCiviTechAda_line",
		[4] = "ForeignCiviTechHolyLand_line",
	}
	if spx == epx then
		picName = line2Tbl[civiType].."2.png"
	elseif civiType == _type[civiType] and math.abs(sl-el) ~= 2 then
		picName = line2Tbl[civiType].."2.png"
	end

	if civiType == _type[civiType] and sr ~= er and math.abs(sl-el) == 2 then
		picName = line2Tbl[civiType].."1.png"
		local length = cc.pGetDistance(cc.p(spx, spy), cc.p(epx, epy))
		local spr = CCLoadSprite:call("createScale9Sprite", picName)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPosition(cc.p((spx + epx) / 2, (spy + epy) / 2))
		if sr < 3 and sr < er then
			spr:setRotation(270)
		elseif sr > 3 and sr > er then
			spr:setRotation(180)
		else
			spr:setScaleX((sr > er) and 1 or -1)
		end
		self.m_lineNode:addChild(spr)
	else
		local length = cc.pGetDistance(cc.p(spx, spy), cc.p(epx, epy))
		local spr = CCLoadSprite:call("createScale9Sprite", picName)
		spr:setAnchorPoint(cc.p(0.5, 0))
		local size = spr:getContentSize()
		spr:setPreferredSize(cc.size(size.width, length))
		spr:setContentSize(cc.size(size.width, length))
		spr:setPosition(cc.p(spx, spy))
		spr:setRotation(90 + (-math.atan2(epy - spy, epx - spx) / math.pi * 180))
		self.m_lineNode:addChild(spr)
	end
end

function ForeignCiviTechTreeView:refreshLines(  )
	self.m_lineNode:removeAllChildren()
	local cnt = #self.scienceIds
	for i=1,cnt do
		local scienceId = self.scienceIds[i]
		local data = ForeignCiviTechController:getScienceDataById(scienceId)
		if nil ~= data then
			local relatedIds = data:getRelatedIds()
			for j=1,#relatedIds do
				local tdata = ForeignCiviTechController:getScienceDataById(relatedIds[j])
				local shouldDraw = false
				if tdata ~= nil and tdata:getIsHide() == false then
                    shouldDraw = true
				end
				if shouldDraw == true then
					self:drawLine(data:getLine(), data:getRow(), tdata:getLine(), tdata:getRow(), 
                    data:isLocked() == false or tdata:isLocked() == false)
				end
			end
		end
	end
	self.m_lineNode:setPositionX(self.m_cellNode:getPositionX())
	self.m_lineNode:setPositionY(self.m_cellNode:getPositionY())
end

function ForeignCiviTechTreeView:refreshCells(  )
	self.m_cellNode:removeAllChildren()
	local cnt = #self.scienceIds
	local ForeignCiviTechTreeNode = Drequire("game.ForeignCiviTech.ForeignCiviTechTreeNode")
	local totalh = 0
	for i=1,cnt do
		local scienceId = self.scienceIds[i]
		local data = ForeignCiviTechController:getScienceDataById(scienceId)
		if data ~= nil then
			local cell = ForeignCiviTechTreeNode.create(scienceId, self.m_civiType)
			if nil ~= cell then
				cell:setTouchBoundNode(self.ui.m_listNode)
				local line = data:getLine()
				local row = data:getRow()
				local posx = start_pos_x + (row - 1) * cell_dw
				local posy = -(line - 1) * cell_dh
				cell:setPosition(cc.p(posx, posy))
				if math.abs(posy) > math.abs(totalh) then
					totalh = math.abs(posy)
				end
				self.m_cellNode:addChild(cell)
			end
		end
	end

	-- 加上上下两半圆
	totalh = totalh + 220

	local listW = self.ui.m_listNode:getContentSize().width
	local listH = self.ui.m_listNode:getContentSize().height

	if totalh > listH then
		self.scrollView:setContentSize(cc.size(listW, totalh))
		self.m_cellNode:setPositionY(totalh - 100)
	else
		self.scrollView:setContentSize(cc.size(listW, listH))
		self.m_cellNode:setPositionY(listH * 0.5 + totalh * 0.5 - 100)
	end
	local scrollH = self.scrollView:getContentSize().height
	self.scrollView:setContentOffset(cc.p(0, listH - scrollH))
	if self.getRefreshPosition then
		self.scrollView:setContentOffset(self.getRefreshPosition)
	end
end

return ForeignCiviTechTreeView
