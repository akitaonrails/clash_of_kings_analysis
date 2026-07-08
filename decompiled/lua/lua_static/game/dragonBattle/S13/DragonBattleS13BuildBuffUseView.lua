-- s13建筑buff使用页面
local DragonBattleS13BuildBuffUseView = class("DragonBattleS13BuildBuffUseView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS13BuildBuffUseView.__index = DragonBattleS13BuildBuffUseView
local DragonBattleS13BuildBuffUseCell = class('DragonBattleS13BuildBuffUseCell', CCTableViewCell)
local DragonBattleS13BuildBuffController = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")

function DragonBattleS13BuildBuffUseView:create(params)
	local view = DragonBattleS13BuildBuffUseView.new()
	Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUseView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS13BuildBuffUseView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	self.params = params
	local unlockList = self.ctrl:getUnlockBuffList()
	if table.isNilOrEmpty(unlockList) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53139824"))
		return false
	end

	self.showData = {}
	self.curSelectIdx = 1
	self.curSelectId = ""
	self.curCdLeftTime = 0
	self.updCdTime = false
	self:addTableView(self.ui.m_listNode)
	self:refreshView()

	registerNodeEventHandler(self)
	registerTouchHandler(self)
	return true
end

function DragonBattleS13BuildBuffUseView:refreshTopItem()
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

function DragonBattleS13BuildBuffUseView:refreshContent(_updTime)
	local mindy = self.m_tabView:minContainerOffset().y
	local cur = self.m_tabView:getContentOffset()
	self.m_tabView:reloadData()
	cur.y = cur.y + self.m_tabView:minContainerOffset().y - mindy
	self.m_tabView:setContentOffset(cur)

	local selectData = self:getSelectData()
	self:updButton()
	if not selectData then
		return
	end
	local buffCfg = selectData.buffCfg
	self.ui.m_lbName:setString(getLang(buffCfg.name))
	self.ui.m_lbDesc:setString(getLang(buffCfg.desc))
	local targetTypePic = self:getTargetTypePic(atoi(buffCfg.target))
	local frameTargetType = CCLoadSprite:call("getSF", targetTypePic..'.png')
    if frameTargetType then
        self.ui.m_targetTypeSpr:setSpriteFrame(frameTargetType)
    end
	self.updCdTime = _updTime
	self:updateTime()
end

function DragonBattleS13BuildBuffUseView:getTargetTypePic(targetType)
	local targetTypePic = "db_buff_icon_build"
	if targetType ~= DragonBattleS13BuildBuffController.TargetType.Build then
		targetTypePic = "db_buff_icon_player"
	end
	return targetTypePic
end

function DragonBattleS13BuildBuffUseView:getSelectData()
	local selectData = nil
	for key, value in pairs(self.showData) do
		local list = value.list
		for index, v2 in ipairs(list) do
			if v2.buffId == self.curSelectId then
				selectData = v2
				return selectData
			end
		end
	end
	return selectData
end

function DragonBattleS13BuildBuffUseView:setOkBtn(str)
	local width = self.ui.m_btnOK:getContentSize().width
	self.ui.m_lbOk:setAnchorPoint(cc.p(0.5, 0.5))
	self.ui.m_lbOk:setPositionX(width*0.5)
	self.ui.m_lbOk:setString(str)
	self.ui.m_item:setVisible(false)
	self.ui.m_btnOK:setEnabled(false)
end

function DragonBattleS13BuildBuffUseView:updButton()
	local state,needRank = self.ctrl:checkBuffUnlockOpRank()
    if not state then
		self:setOkBtn(getLang("53139857",needRank))
        return
    end

	local selectData = self:getSelectData()
	self.ui.m_btnOK:setEnabled(false)
	if not selectData then
		return
	end
	local buffCfg = selectData.buffCfg
	local targetType = atoi(buffCfg.target)
	local costNum = buffCfg.use_cost
	self.ui.m_lbOk:setString(CC_ITOA_2K(atoi(costNum)))
	local crystalNum = self.dbs13ctrl:getCrystalValue()
	local canUse = crystalNum >= atoi(costNum) and not table.isNilOrEmpty(selectData)  
	canUse = canUse and self.curCdLeftTime <= 0
	if not state then
		canUse = false
	end
	if canUse and self.params and targetType ~= self.params.targetType then
		canUse = false
	end
	self.ui.m_btnOK:setEnabled(canUse)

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
	local okBtnWidth = self.ui.m_btnOK:getContentSize().width
	self.ui.m_lbOk:setAnchorPoint(cc.p(1, 0.5))
	self.ui.m_lbOk:setPositionX(totalWidth*0.5+okBtnWidth*0.5)
	self.ui.m_item:setPositionX(-totalWidth*0.5+okBtnWidth*0.5)
	self.ui.m_item:setVisible(true)
end

function DragonBattleS13BuildBuffUseView:refreshView()
	local unlockList = self.ctrl:getUnlockBuffList()
	local temp = {}
	for key, value in pairs(unlockList) do
		local buffInfo = self.dbs13ctrl:getConfigModel():getDragonBuffCfgById(value.buffId)
		table.insert(temp,{buffId=value.buffId, buffCfg=buffInfo, orderNum=buffInfo.index})
	end
	table.sort( temp, function( a,b )
        return atoi(a.orderNum) < atoi(b.orderNum)
    end)
	local total = self.dbs13ctrl:getConfigModel():getUnlockTotalNum()
	local count = total - #temp
	for index = 1, count do
		table.insert(temp,{buffId="-1"})
	end
	if string.isNilOrEmpty(self.curSelectId) then
		self.curSelectId = temp[1].buffId or ""
	end
	self.showData = self.ctrl:getDealShowData(temp,3)
    self:refreshContent(true)
	self:refreshTopItem()
end

function DragonBattleS13BuildBuffUseView:addTableView(parent)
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

function DragonBattleS13BuildBuffUseView:cellSizeForTable(tab, idx)
   return 510, 140
end

function DragonBattleS13BuildBuffUseView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattleS13BuildBuffUseView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
		cell = DragonBattleS13BuildBuffUseCell:create()
    end
	local cellData = self.showData[idx + 1]
	cellData.curSelectId = self.curSelectId
	if self.params then
		cellData.buildTargetType = self.params.targetType
	end
    cell:refreshCell(cellData, idx)
    return cell
end

function DragonBattleS13BuildBuffUseView:selectBack(tbl)
	if not tbl then return end
	if tbl.id == self.curSelectId then return end
	self.curSelectIdx = tbl.num
	self.curSelectId = tbl.id
	self:refreshContent(true)
end

function DragonBattleS13BuildBuffUseView:onEffectBuffUpdate(dict)
	self:refreshView()
end

function DragonBattleS13BuildBuffUseView:onClickUse()
	local selectData = self:getSelectData()
	if not selectData or not selectData.buffCfg then
		return
	end
	local buffCfg = selectData.buffCfg
	local buffId = buffCfg.id
	local targetType = atoi(buffCfg.target)
	local curCrystalValue = self.dbs13ctrl:getCrystalValue()
	local cost = atoi(buffCfg.use_cost)
	local crystalPic = self.dbs13ctrl:getCrystalPic()
	if self.params and self.params.targetType == targetType then
		local buildData = self.dbs13ctrl:getDBFBuildDataByIndex(self.params.cityIndex)
		local buildingId = buildData.buildingId
		local cfg = self.dbs13ctrl:getConfigModel():getDragonnBuildCfgById(buildingId)
		local name = cfg and self.dbs8Ctrl:getBuildNameByType(atoi(cfg.type)) or ""
		local posStr = ""
		if cfg and cfg.location then
			local locationTbl = string.split(cfg.location, ";")
			posStr = cfg and string.format("(X:%d,Y:%d)", locationTbl[1],locationTbl[2]) or ""
		end
		local contentStr = getLang("53139914", getLang(name)..posStr, getLang(buffCfg.name))
		local function confirmFunc ()
			self.ctrl:reqUseBuff(buildingId, buffId)
		end
		YesNoDialogExp(getLang("53139818"), contentStr, confirmFunc, {okItemPic = crystalPic, okItemNum = cost, curCnt = curCrystalValue})
		return
	end

	if targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer
		or targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampAllPlayer then
		local allianceId = "-1"
		if targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer then
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			allianceId = playerInfo:call("getAllianceId")
		end
		local campType,campname = self.dbs13ctrl:getCampTypeByAId(allianceId)
		local contentStr = getLang("53139828", campname, getLang(buffCfg.name))
		local function confirmFunc ()
			self.ctrl:reqUseBuff("", buffId)
		end
		YesNoDialogExp(getLang("53139818"), contentStr, confirmFunc, {okItemPic = crystalPic, okItemNum = cost, curCnt = curCrystalValue})
		return
	end

	local params = {
		buffInfo = selectData,
	}
	local view = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUseSelectView"):create(params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS13BuildBuffUseView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS13BuildBuffUseView:updateTime()
	local cdLeftTime = 0
	self.curCdLeftTime  = cdLeftTime
	if not self.updCdTime then
		return
	end
	
	local selectData = self:getSelectData()
	if not selectData then
		return
	end
	local unlockBuffData = self.ctrl:getUnlockBuffData()
	local cdEndTime = unlockBuffData[selectData.buffId].cdEndTime
	cdLeftTime = GlobalDataCtr.changeTime(atoi(cdEndTime)/1000) - getWorldTime()
	if cdEndTime and cdLeftTime > 0 then
		self.ui.m_cdTime:setString("")
		self.ui.m_btnOK:setEnabled(false)
		self:setOkBtn(CC_SECTOA(cdLeftTime))--52525332
	else
		self:refreshContent(false)
		self.updCdTime = false
	end
	self.curCdLeftTime = cdLeftTime
	self.ui.m_cdTime:setVisible(cdLeftTime > 0)
end

function DragonBattleS13BuildBuffUseView:onCrystalChange()
	self:refreshView()
end

function DragonBattleS13BuildBuffUseView:onEnter()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	registerScriptObserver(self, self.onEffectBuffUpdate, "msg_EffectBuff_update")
	registerScriptObserver(self, self.onCrystalChange, "msg_DBS13UpdateCrystal")
	gNotifierCenter:listen("msg_onClickDragonBattleS13BuildBuffSelect", self.selectBack, self)
end

function DragonBattleS13BuildBuffUseView:onExit()
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
	gNotifierCenter:ignore("msg_onClickDragonBattleS13BuildBuffSelect", self.selectBack, self)
	
	unregisterScriptObserver(self, "msg_EffectBuff_update")
	unregisterScriptObserver(self, "msg_DBS13UpdateCrystal")
	CCSafeNotificationCenter:call("postNotification", "msg_DBS13BuffUseIconRed_tip")
end

function DragonBattleS13BuildBuffUseView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS13BuildBuffUseView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

----------------- DragonBattleS13BuildBuffUseCell start-----------------------
function DragonBattleS13BuildBuffUseCell:create()
    local cell = DragonBattleS13BuildBuffUseCell.new()
    CCBLoadFile('DragonBattleS13BuildBuffUseCell', cell)
    cell:initCell()
    return cell
end

function DragonBattleS13BuildBuffUseCell:initCell()
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    registerNodeEventHandler(self)
end

function DragonBattleS13BuildBuffUseCell:refreshCell(info, idx)
    self.m_info = info
	self.m_idx = idx
	local list = info.list
	local unlockBuffData = self.ctrl:getUnlockBuffData()
	for index = 1, 3 do
		local showState = index <= #list
		self["m_itemNode"..index]:setVisible(showState)
		if showState then
			local node = self["m_itemNode"..index]:getChildByTag(1)
			if not node then
				node = Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffItem"):create()
				node:setTag(1)
				node:setContentSize(cc.size(130,130))
				node:setPosition(ccp(-65, -65))
				self["m_itemNode"..index]:addChild(node)
			end
			local buffData = list[index]
			buffData.canSelect = buffData.buffId ~= "-1"
			buffData.beSelect = info.curSelectId == buffData.buffId
			buffData.showBg = true
			local cdLeftTime = 0
			if buffData.buffId ~= "-1" then
				local cdEndTime = unlockBuffData[buffData.buffId].cdEndTime
				if cdEndTime ~= nil then
					cdLeftTime = GlobalDataCtr.changeTime(atoi(cdEndTime)/1000) - getWorldTime()
				end
			end
    		buffData.isGray = cdLeftTime > 0
			local buffTargetType = buffData.buffCfg and atoi(buffData.buffCfg.target) or -1
			if info.buildTargetType and info.buildTargetType ~= buffTargetType then
				buffData.isGray = true
			end
			node:refreshCell(buffData, index-1)
		end
	end
end
----------------- DragonBattleS13BuildBuffUseCell end-----------------------

return DragonBattleS13BuildBuffUseView
