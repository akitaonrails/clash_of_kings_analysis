-- s13建筑buff解锁页面
local DragonBattleS13BuildBuffUnlockView = class("DragonBattleS13BuildBuffUnlockView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS13BuildBuffUnlockView.__index = DragonBattleS13BuildBuffUnlockView

function DragonBattleS13BuildBuffUnlockView:create()
	local view = DragonBattleS13BuildBuffUnlockView.new()
	Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUnlockView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleS13BuildBuffUnlockView:initView()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

	self.isClickItem = false
	self.isExpandLv = ""
	self.isExpandId = ""
	self:addTableView(self.ui.m_listNode)
    self:refreshUI()

	registerNodeEventHandler(self)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)    
    self.ui.m_touchLayer:setSwallowsTouches(true)

	return true
end

function DragonBattleS13BuildBuffUnlockView:getShowData()
	local temp = {}
	local curLevel = self.ctrl:getCurUnlockLevel()
	local showData = self.dbs13ctrl:getConfigModel():getDragonBuffUnlockCfg()
	for index, value in ipairs(showData) do
		if not table.isNilOrEmpty(value) then
			table.insert(temp, {cfg = value, curUnlockLevel = curLevel, isExpandLv = self.isExpandLv, isExpandId = self.isExpandId, touchPos = self.touchPos})
		end
	end
	return temp
end

function DragonBattleS13BuildBuffUnlockView:refreshTopItem()
	local icon = self.ui.m_icon1
	local label = self.ui.m_iconNum1
	local iconStr = self.dbs13ctrl:getCrystalPic()
	icon:setSpriteFrame(CCLoadSprite:call("loadResource", iconStr))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 60, true)
	local itemNum = self.dbs13ctrl:getCrystalValue()
	label:setString(CC_CMDITOA(tostring(itemNum)))

	local iconScale = icon:getScale()
	local iconSizeW = icon and icon:getContentSize().width * iconScale or 0
	local lbWidth = label and label:getContentSize().width or 0
	local totalWidth = iconSizeW + 10 + lbWidth
	label:setPosition(totalWidth*0.5,0)
	icon:setPosition(-totalWidth*0.5,0)
end

function DragonBattleS13BuildBuffUnlockView:selectBuff(tbl)
	if not table.isNilOrEmpty(tbl) then
		self.isClickItem = true
	end
	if tbl and (tbl.level ~= self.isExpandLv or tbl.id ~= self.isExpandId) then
		self.isExpandLv = tbl.level
		self.isExpandId = tbl.id
		self.touchPos = tbl.touchPos
	else
		self.isExpandLv = ""
		self.isExpandId = ""
	end
	self:refreshUI()
end

function DragonBattleS13BuildBuffUnlockView:refreshUI()
	self:refreshTopItem()
	self.showData = self:getShowData()

	local mindy = self.m_tabView:minContainerOffset().y
	local cur = self.m_tabView:getContentOffset()
	self.m_tabView:reloadData()
	cur.y = cur.y + self.m_tabView:minContainerOffset().y - mindy
	if self.isExpandLv ~= "" then
		local cSize = self.m_tabView:getContentSize()
		local _height = self.isExpandLv * 170 + 240
		local viewSize = self.m_tabView:getViewSize()
		local offsetY = (#self.showData - self.isExpandLv) * 170
		if _height > viewSize.height and cur.y < -offsetY then
			cur.y = -offsetY
		end
	end
	self.m_tabView:setContentOffset(cc.p(0, cur.y))
end

function DragonBattleS13BuildBuffUnlockView:addTableView(parent)
	parent:setVisible(true)
	parent:removeAllChildren()
    local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	
	local viewSize = parent:getContentSize()
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    parent:addChild(self.m_tabView)
end

function DragonBattleS13BuildBuffUnlockView:cellSizeForTable(tab, idx)
	local index = idx + 1
	local cellData = self.showData[index]
    if not table.isNilOrEmpty(cellData) and cellData.cfg.level == tostring(self.isExpandLv)	then
		return 640, 410
    end
    return 640, 170
end

function DragonBattleS13BuildBuffUnlockView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattleS13BuildBuffUnlockView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUnlockCell"):create()
    end
	local cellData = self.showData[idx + 1]
    cell:refreshCell(cellData, idx)
    return cell
end

function DragonBattleS13BuildBuffUnlockView:unlockBuff(tbl)
	local levelInfo = self.showData[tbl.level].cfg
	local buffId = tbl.id
	self.ctrl:reqUnlockBuff(buffId)
end

function DragonBattleS13BuildBuffUnlockView:unlockBuffBack(dict)
	-- local tbl = dictToLuaTable(dict)
	self:refreshUI()
end

function DragonBattleS13BuildBuffUnlockView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS13BuildBuffUnlockView:onTouchBegan(x, y) 
	self.touchType = nil
	if isTouchInside(self.ui.m_touchLayer, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		self.touchType = 1
		return true
	end

	return false
end

function DragonBattleS13BuildBuffUnlockView:onTouchEnded(x, y)
    if self.touchType == 1 and isTouchInside(self.ui.m_touchLayer,x,y) then
		if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
		if not self.isClickItem then
        	self:selectBuff()
		end
    end
	self.isClickItem = false
end

function DragonBattleS13BuildBuffUnlockView:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("msg_onClickDragonBattleS13BuildBuffSelect", self.selectBuff, self)
	gNotifierCenter:listen("msg_S13BuildBuffUnlock", self.unlockBuff, self)
	registerScriptObserver(self, self.unlockBuffBack, "msg_DBS13UnlockBuff")
end

function DragonBattleS13BuildBuffUnlockView:onExit()
	gNotifierCenter:ignore("msg_onClickDragonBattleS13BuildBuffSelect", self.selectBuff, self)
	gNotifierCenter:ignore("msg_S13BuildBuffUnlock", self.unlockBuff, self)
	unregisterScriptObserver(self, "msg_DBS13UnlockBuff")

	CCSafeNotificationCenter:call("postNotification", "msg_DBS13BuffUnlockIconRed_tip")
end

return DragonBattleS13BuildBuffUnlockView
