-- s13建筑buff使用页面
local DragonBattleS13BuildBuffUseSelectView = class("DragonBattleS13BuildBuffUseSelectView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS13BuildBuffUseSelectView.__index = DragonBattleS13BuildBuffUseSelectView
local DragonBattleS13BuildBuffUseSelectCell = class('DragonBattleS13BuildBuffUseSelectCell', CCTableViewCell)
local DragonBattleS13BuildBuffController = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController")

function DragonBattleS13BuildBuffUseSelectView:create(params)
	local view = DragonBattleS13BuildBuffUseSelectView.new()
	Drequire("game.dragonBattle.S13.DragonBattleS13BuildBuffUseSelectView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS13BuildBuffUseSelectView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()

	self.m_params = params
	self.buffInfo = params.buffInfo
	local buffCfg = self.buffInfo.buffCfg
	self.targetType = tonumber(buffCfg.target)
	self.showData = {}
	self.curSelectId = ""
	self.m_srcData = {}
	self:addTableView(self.ui.m_listNode)

	local build = buffCfg.building
	if not string.isNilOrEmpty(build) then
		self.showData = string.split(build, "|")
	end

	if self.targetType == 1 then
		local temp = self.ctrl:getDealShowData(self.showData,3)
		self.showData = temp
	else
		self.dbs11Ctrl.reqDragonBattleFightRank()
	end
	self:refreshButton()
	self:refreshUI()

	registerNodeEventHandler(self)
	registerTouchHandler(self)
	return true
end

function DragonBattleS13BuildBuffUseSelectView:refreshButton()
	local buffCfg = self.buffInfo.buffCfg
	local costNum = buffCfg and atoi(buffCfg.use_cost) or 0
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
	local okBtnWidth = self.ui.m_btnOK:getContentSize().width
	self.ui.m_lbOk:setPositionX(totalWidth*0.5+okBtnWidth*0.5)
	self.ui.m_item:setPositionX(-totalWidth*0.5+okBtnWidth*0.5)
end

function DragonBattleS13BuildBuffUseSelectView:addTableView(parent)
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

function DragonBattleS13BuildBuffUseSelectView:cellSizeForTable(tab, idx)
    return 530, 200
end

function DragonBattleS13BuildBuffUseSelectView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattleS13BuildBuffUseSelectView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = DragonBattleS13BuildBuffUseSelectCell:create()
    end
	local cellData = self.showData[idx + 1]
	cellData.selectId = self.curSelectId
    cell:refreshCell(self.showData[idx + 1], idx, self.targetType)
    return cell
end

function DragonBattleS13BuildBuffUseSelectView:selectBack(selectId)
	self.curSelectId = selectId
	self:refreshUI()
end

function DragonBattleS13BuildBuffUseSelectView:refreshUI()
	local mindy = self.m_tabView:minContainerOffset().y
	local cur = self.m_tabView:getContentOffset()
	self.m_tabView:reloadData()
	cur.y = cur.y + self.m_tabView:minContainerOffset().y - mindy
	self.m_tabView:setContentOffset(cur)

	self:updOkBtn()
end

function DragonBattleS13BuildBuffUseSelectView:updOkBtn()	
	local enable = not string.isNilOrEmpty(self.curSelectId)
	if enable then
		local crystalNum = self.dbs13ctrl:getCrystalValue()
		local buffCfg = self.buffInfo.buffCfg
		local costNum = buffCfg and atoi(buffCfg.use_cost) or 0
		enable = crystalNum >= atoi(costNum) and enable
	end
	self.ui.m_btnOK:setEnabled(enable)
end

function DragonBattleS13BuildBuffUseSelectView:getServerData(param)
	local data = dictToLuaTable(param)
	self.m_srcData = data.rank or {}
	self:updateData()
end

function DragonBattleS13BuildBuffUseSelectView:updateData()
	local tempData = {}
	local campA = {}
	local campB = {}
	local tagNum = 0
	if self.targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampAllPlayer 
		or self.targetType == DragonBattleS13BuildBuffController.TargetType.SelfCampOnePlayer then
		tagNum = 1
	elseif self.targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampAllPlayer 
		or self.targetType == DragonBattleS13BuildBuffController.TargetType.EnemyCampOnePlayer then
		tagNum = 2
	end
	local selfIndex = -1
	local campType = GlobalData:call("shared"):getProperty("campType")
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	for index = 1, #self.m_srcData do
		local data = self.m_srcData[index]
		if data.inFight == "1" then
			if data and tagNum == 0 then
				if data.id ~= playerInfo:getProperty("uid") then
					table.insert(tempData, data)
				else
					selfIndex = index
				end
			elseif data and (tagNum == 1 or tagNum == 2) then
				if atoi(data.campType) == campType then
					table.insert(campA, data)
				else
					table.insert(campB, data)
				end
				tempData = tagNum == 1 and campA or campB

				table.sort(tempData, function(a, b)
					return atoi(a.score) > atoi(b.score)
				end)
			end
		end
	end
	
	if tagNum == 0 and selfIndex ~= -1 then
		table.insert(tempData, 1, self.m_srcData[selfIndex])
	end
	self.showData = self.ctrl:getDealShowData(tempData,3)
	local str = self.targetType == 1 and getLang('53139867') or getLang('53139866')
	self.ui.m_lbTip:setString(str)
	self.ui.m_lbTip:setVisible(#self.showData == 0)
	self.m_tabView:reloadData()
end

function DragonBattleS13BuildBuffUseSelectView:onClickUse()
	if string.isNilOrEmpty(self.curSelectId) or string.isNilOrEmpty(self.buffInfo.buffId) then
		return
	end
	self.ctrl:reqUseBuff(self.curSelectId, self.buffInfo.buffId)
	self:call("closeSelf")
end

function DragonBattleS13BuildBuffUseSelectView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS13BuildBuffUseSelectView:onEffectBuffUpdate(dict)
	self:refreshUI()
end

function DragonBattleS13BuildBuffUseSelectView:onCrystalChange()
	self:refreshUI()
end

function DragonBattleS13BuildBuffUseSelectView:onEnter()
	gNotifierCenter:listen("msg_onClickDragonBattleS13BuildBuffUseSelect", self.selectBack, self)
	registerScriptObserver(self, self.onEffectBuffUpdate, "msg_EffectBuff_update")
	registerScriptObserver(self, self.onCrystalChange, "msg_DBS13UpdateCrystal")
	registerScriptObserver(self, self.getServerData, "MsgDragonBattleFightRankBack")
end

function DragonBattleS13BuildBuffUseSelectView:onExit()
	gNotifierCenter:ignore("msg_onClickDragonBattleS13BuildBuffUseSelect", self.selectBack, self)
	unregisterScriptObserver(self, "msg_EffectBuff_update")
	unregisterScriptObserver(self, "msg_DBS13UpdateCrystal")
	unregisterScriptObserver(self, "MsgDragonBattleFightRankBack")
end

function DragonBattleS13BuildBuffUseSelectView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS13BuildBuffUseSelectView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

----------------- DragonBattleS13BuildBuffUseSelectCell start-----------------------
function DragonBattleS13BuildBuffUseSelectCell:create()
    local cell = DragonBattleS13BuildBuffUseSelectCell.new()
    CCBLoadFile('DragonBattleS13BuildBuffUseSelectCell', cell)
    cell:initCell()
    return cell
end

function DragonBattleS13BuildBuffUseSelectCell:initCell()
	self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
	self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerNodeEventHandler(self)
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function DragonBattleS13BuildBuffUseSelectCell:refreshCell(info, idx, targetType)
    self.m_info = info
	self.m_idx = idx
	self.m_targetType = targetType
	self.showType = self.m_targetType == 1 and 1 or 2
    if table.isNilOrEmpty(info) then
        return
    end
	for index = 1, 2 do
		self["m_node"..index]:setVisible(index == self.showType)
	end

	if self.showType == 1 then
		local buffList = info.list
		for index = 1, 3 do
			local fixStr = self.showType.."_"..index
			local showState = index <= #buffList
			self["m_itemNode"..fixStr]:setVisible(showState)
			if showState then
				local buildId = buffList[index]
				local cfg = self.dbs13ctrl:getConfigModel():getDragonnBuildCfgById(buildId)
				local name = cfg and self.dbs8Ctrl:getBuildNameByType(atoi(cfg.type)) or ""
				local bType = cfg and atoi(cfg.type) or 0
				local pic = "dragon_b"..bType..".png"
				self["m_lbName"..fixStr]:setString(getLang(name))
				local frame = CCLoadSprite:call("getSF", pic)
				if frame then
					self["m_icon"..fixStr]:setSpriteFrame(frame)
					CCCommonUtilsForLua:call("setSpriteMaxSize", self["m_icon"..fixStr], 110, true)
				end
				local posStr = ""
				if cfg and cfg.location then
					local locationTbl = string.split(cfg.location, ";")
					posStr = cfg and string.format("(X:%d,Y:%d)", locationTbl[1],locationTbl[2]) or ""
				end
				self["m_lbPos"..fixStr]:setString(posStr)
				local campColor = cc.c3b(150,137,109)
				local pointIndex = self.dbs13ctrl:getBuildingIndex(buildId)
				if pointIndex then
					local buildData = self.dbs13ctrl:getDBFBuildDataByIndex(pointIndex)
					local ai = buildData and buildData.ai or ""
					local campType = self.dbs13ctrl:getCampTypeByAId(ai)
					if campType~=-1 then
						campColor = campType == 1 and cc.c3b(51, 174, 233) or cc.c3b(213, 43, 43)
					end
				end
				self["m_lbPos"..fixStr]:setColor(campColor)
			end
		end
	elseif self.showType == 2 then
		local _list = info.list
		for index = 1, 3 do
			local fixStr = "2_"..index
			local showState = index <= #_list
			self["m_itemNode"..fixStr]:setVisible(showState)
			if showState then
				local _info = _list[index]
				self["m_lbName"..fixStr]:setString(_info.name or "")
				self["m_lbScore"..index]:setString(_info.score or "0")
				local scoreIcon = self["m_scoreSpr"..index]
				local scoreLabel = self["m_lbScore"..index]
				local iconScale = scoreIcon:getScale()
				local iconSizeW = scoreIcon and scoreIcon:getContentSize().width * iconScale or 0
				local lbWidth = scoreLabel and scoreLabel:getContentSize().width or 0
				local totalWidth = iconSizeW + 10 + lbWidth
				local y = scoreLabel:getPositionY()
				scoreLabel:setPosition(75+totalWidth*0.5,y)
				scoreIcon:setPosition(75-totalWidth*0.5,y)

				self["m_headNode"..index]:removeAllChildren()
				local head = _info.pic or "g044"
				head = head .. ".png"
				local uid = _info.uid
				local picVer = _info.picVer
				local picfraId = _info.picfraId
				self["m_headNode"..index]:removeAllChildren()
				local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
				self["m_headNode"..index]:addChild(picSpr)
			end
		end
	end
	self:setSelectState(self.m_info.selectId)
end

function DragonBattleS13BuildBuffUseSelectCell:setSelectState(selectId)
    if not self.m_info then 
        return 
    end

    local selectState = false
	for index = 1, 3 do
		local cData = self.m_info.list[index]
		local id = self.m_info.list[index] or ""
		if self.showType == 2 then
			id = cData and cData.id or ""
		end
		selectState = not string.isNilOrEmpty(selectId) and selectId == id
		self["m_selectSpr"..self.showType.."_"..index]:setVisible(selectState)
	end
end

function DragonBattleS13BuildBuffUseSelectCell:onTouchBegan(x, y)
	for index = 1, 3 do
		local bg = self["m_itemBg"..self.showType.."_"..index]
		if isTouchInside(bg, x, y) then
			self.m_touchPoint = ccp(x, y)
			self.touchIndex = index
			return true
		end
	end
    return false
end

function DragonBattleS13BuildBuffUseSelectCell:onTouchEnded(x, y)
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    local cData = self.m_info.list[self.touchIndex]
	if cData then
		local id = self.showType == 1 and self.m_info.list[self.touchIndex] or cData.id
		gNotifierCenter:trigger("msg_onClickDragonBattleS13BuildBuffUseSelect", id)
	end
	self.touchIndex = -1
end
----------------- DragonBattleS13BuildBuffUseSelectCell end-----------------------

return DragonBattleS13BuildBuffUseSelectView
