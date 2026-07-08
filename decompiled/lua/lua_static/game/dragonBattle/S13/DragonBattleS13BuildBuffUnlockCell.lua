local DragonBattleS13BuildBuffUnlockCell = class("DragonBattleS13BuildBuffUnlockCell",function() return CCTableViewCell:new() end)

function DragonBattleS13BuildBuffUnlockCell:create()
    local cell = DragonBattleS13BuildBuffUnlockCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"DragonBattleS13BuildBuffUnlockCell.ccbi",0,cellSize,true,{"onClickUse"})
    if cell:initView() == false then
        return nil
    end
    return cell	
end
function DragonBattleS13BuildBuffUnlockCell:initView()
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

    self.listData = {}
    self.isUnlock = false
    self:addTableView(self.ui.m_content)

    registerNodeEventHandler(self)
end

function DragonBattleS13BuildBuffUnlockCell:refreshCell(info, idx)
    self.m_info = info
    self.m_index = idx
    if table.isNilOrEmpty(info) then
        return
    end
    local curLevel = info.curUnlockLevel
    self.curLevel = curLevel
    local cfg = info.cfg
    self.level = tonumber(cfg.level)
    self.isUnlock = curLevel >= self.level
    
    self.ui.m_labelLevel:setString("Lv."..cfg.level)
    self.ui.m_labelPoint:setString(cfg.unlock_cost)
    -- 进度
    local maxLv = self.dbs13ctrl:getConfigModel():getMaxLv()
    local maxLvScaleY = (self.level == maxLv ) and 0 or 1
    self.ui.m_sprProgress:setScaleY(curLevel > self.level and maxLvScaleY or 0)
    self.ui.m_sprProgressBg:setScaleY(maxLvScaleY)

    local isExpand = self.level == info.isExpandLv
    self.ui.m_desNode:setVisible(isExpand)
    self.ui.m_mainNode:setPositionY(isExpand and 240 or 0)
    if isExpand then
        self.ui.m_sprProgress:setScaleY(curLevel > self.level and maxLvScaleY*2.3 or 0)
        self.ui.m_sprProgressBg:setScaleY(maxLvScaleY*2.3)
        self:refreshDesc()
    end
    self.ui.m_lockSpr:setVisible(curLevel < self.level)

    self.ui.m_sprAfter:setVisible(curLevel >= self.level)
    local isLiang = self.level == curLevel
    self.ui.m_sprCur:setVisible(isLiang)
    
    local tempList = {}
    if not string.isNilOrEmpty(cfg.buffs) then
        local tmpVec = string.split(cfg.buffs, "|")
        for i, buffId in pairs(tmpVec) do
            table.insert(tempList, {buffId = buffId})
        end
    end
    self.listData = tempList
    self.m_tabView:reloadData()
end

function DragonBattleS13BuildBuffUnlockCell:addTableView(parent)
	parent:setVisible(true)
	parent:removeAllChildren()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
	local viewSize = parent:getContentSize()
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:setTouchEnabled(false)

    parent:addChild(self.m_tabView)
end

function DragonBattleS13BuildBuffUnlockCell:cellSizeForTable(tab, idx)
    return 150, 140
end

function DragonBattleS13BuildBuffUnlockCell:numberOfCellsInTableView(tab)
    return #self.listData
end

function DragonBattleS13BuildBuffUnlockCell:tableCellAtIndex(tab, idx)
    if idx >= #self.listData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.dragonBattle.S13.DragonBattleS13BuildBuffItem'):create()
    end
    local cellData = self.listData[idx + 1]
    cellData.isUnlock = self.isUnlock
    cellData.level = self.level
    local isUnlock = self.ctrl:checkIsUnlockBuffById(cellData.buffId)
    cellData.isGray = not isUnlock
    cellData.canSelect = true
    cellData.selectSprType = 2
    cellData.beSelect = cellData.buffId == self.m_info.isExpandId
    if self.isUnlock then
        if not isUnlock then
            local itemCanUnlock = self.ctrl:checkCanUnlockLevelBuffById(cellData.buffId)
            cellData.itemCanUnlock = itemCanUnlock
        end
    end
    
    cell:refreshCell(cellData, idx)
    return cell
end

function DragonBattleS13BuildBuffUnlockCell:refreshDesc()
    local buffData = self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(self.m_info.isExpandId)
    local name = buffData and getLang(buffData.name) or ""
    local desc = buffData and getLang(buffData.desc) or ""
    self.ui.m_nameLabel:setString(name)
    self.ui.m_useBtn:setEnabled(false)
    local posX  = 230
    if self.m_info.touchPos then
        posX = math.min(self.m_info.touchPos.x, 535)
    end
    self.ui.m_arrowSpr:setPositionX(posX)
    self:setDesc(desc)
    self:refreshButton()
end

function DragonBattleS13BuildBuffUnlockCell:setDesc(text)
	local viewSize = self.ui.m_lbDesNode:getContentSize()
	local desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 18, cc.size(viewSize.width,0))
	local a = desLabel:getContentSize()
	local isOverlen = desLabel:getContentSize().height > viewSize.height
	self.ui.m_desLabel:setString(text)
	self.ui.m_desLabel:setVisible(not isOverlen)
    self.ui.m_lbDesNode:setVisible(isOverlen)
    if not isOverlen then
        return
    end
	self.ui.m_lbDesNode:removeAllChildren()
	local ContentLabel = desLabel
    desLabel:setAnchorPoint(cc.p(0, 0))
	desLabel:setColor(cc.c3b(182, 159, 119))
	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(self.ui.m_lbDesNode:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.ui.m_lbDesNode:addChild(scrollView)
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(desLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = desLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, self.ui.m_lbDesNode:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end

	return ContentLabel
end

function DragonBattleS13BuildBuffUnlockCell:refreshButton()
    local state,needRank = self.ctrl:checkBuffUnlockOpRank()
    if not state then
        local width = self.ui.m_useBtn:getContentSize().width
        self.ui.m_lbOk:setAnchorPoint(cc.p(0.5, 0.5))
        self.ui.m_lbOk:setPositionX(width*0.5)
        self.ui.m_lbOk:setString(getLang("53139857",needRank))
        self.ui.m_item:setVisible(false)
        self.ui.m_useBtn:setEnabled(false)
        return
    end

    local cfg = self.m_info.cfg
	local costNum = cfg and atoi(cfg.unlock_cost) or 0
	self.ui.m_lbOk:setString(CC_ITOA_2K(costNum))
	local crystalPic = self.dbs13ctrl:getCrystalPic()
	local frame = CCLoadSprite:call("getSF", crystalPic)
    if frame then
        self.ui.m_item:setSpriteFrame(frame)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_item, 50, true)
    end
	
	local iconScale = self.ui.m_item:getScale()
	local iconSizeW = self.ui.m_item and self.ui.m_item:getContentSize().width * iconScale or 0
	local lbWidth = self.ui.m_lbOk and self.ui.m_lbOk:getContentSize().width or 0
	local totalWidth = iconSizeW + 5 + lbWidth
	local okBtnWidth = self.ui.m_useBtn:getContentSize().width
    self.ui.m_lbOk:setAnchorPoint(cc.p(1, 0.5))
	self.ui.m_lbOk:setPositionX(totalWidth*0.5+okBtnWidth*0.5)
	self.ui.m_item:setPositionX(-totalWidth*0.5+okBtnWidth*0.5)
    self.ui.m_item:setVisible(true)

	self:updOkBtn()
end

function DragonBattleS13BuildBuffUnlockCell:updOkBtn()
    local state = self.ctrl:checkBuffUnlockOpRank()
    local enable = state
    local isUnlock = self.ctrl:checkIsUnlockBuffById(self.m_info.isExpandId)
    local itemCanUnlock = self.ctrl:checkCanUnlockLevelBuffById(self.m_info.isExpandId)
    if not itemCanUnlock then
        enable = false
    end
    if enable then
        local cfg = self.m_info.cfg
        local costNum = cfg and atoi(cfg.unlock_cost) or 0
        local itemNum = self.dbs13ctrl:getCrystalValue()
        enable = itemNum >= costNum
    end
	self.ui.m_useBtn:setEnabled(enable)
    self.ui.m_useBtn:setVisible(self.isUnlock and not isUnlock and itemCanUnlock)
end

function DragonBattleS13BuildBuffUnlockCell:onClickUse()
    if string.isNilOrEmpty(self.m_info.isExpandId) or string.isNilOrEmpty(self.m_info.isExpandLv) then
        return
    end
    local cfg = self.m_info.cfg
    local text = getLang("53139859", cfg.num) 
    local function callBack(  )
        gNotifierCenter:trigger("msg_S13BuildBuffUnlock", {num=self.m_index, id = self.m_info.isExpandId,level = self.m_info.isExpandLv})
    end
    YesNoDialog:call("showYesNoFun",text, cc.CallFunc:create(callBack), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

return DragonBattleS13BuildBuffUnlockCell