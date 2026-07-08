-- 巨龙S10 编辑小队界面
local DragonBattleTeamView = class("DragonBattleTeamView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleTeamView.__index = DragonBattleTeamView

local showType = {
	{640, 85},
	{640, 140},
}

local cell1Height = 85
local cell2Height = 140

function DragonBattleTeamView:create()
	local view = DragonBattleTeamView.new()
	Drequire("game.dragonBattle.S10.command.DragonBattleTeamView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function DragonBattleTeamView:initView()
    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.showIndex = 0
	self.teamNum = self.dbs10Ctrl.commandTeamNum
	self.totalHeight = self.ui.m_layerTab:getContentSize().height
	self.openCellHeight = self.totalHeight - cell1Height * self.teamNum
	self.cells = {}
	self:createTableView()

	self.dbs10Ctrl:reqTeamMember()
	return true
end

function DragonBattleTeamView:createTableView()
	self.openLayer = cc.Layer:create()
	self.openLayer:setContentSize(cc.size(640,self.openCellHeight))
	self.ui.m_layerTab:addChild(self.openLayer)
	self.openLayer:setPositionY(0)

	self.showData = {}
	local viewSize = self.openLayer:getContentSize()
	local cellSizeForTable = function(tab, idx) return self:cellSizeForTable(tab, idx) end
    local tableCellAtIndex = function(tab, idx) return self:tableCellAtIndex(tab, idx) end
    local tableCellTouched = function(tab, cell) self:tableCellTouched(tab, cell) end
    local numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    
    self.m_tabView = cc.TableView:create(viewSize)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(tableCellTouched, cc.TABLECELL_TOUCHED)
    self.openLayer:addChild(self.m_tabView)
end

function DragonBattleTeamView:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgDragonBattleS10GetTeamMember", self.getMemberData, self)
	gNotifierCenter:listen("MsgDragonBattleS10RestrictedR4", self.updatePermission, self)
	gNotifierCenter:listen("MsgDragonBattleTeamCellSelected", self.updateIndex, self)
	gNotifierCenter:listen("MsgDragonBattleChooseTeamFinish", self.showChooseTeamAni, self)
end

function DragonBattleTeamView:onExit()
	gNotifierCenter:ignoreScope(self)
end

function DragonBattleTeamView:showChooseTeamAni(tbl)
	self.dbs10Ctrl.isInSetTeamAni = true
	local originPos = tbl.originPos
	local toIndex = tbl.toIndex
	local targetPos = self.cells[toIndex]:convertToWorldSpace(cc.p(320, 30))
	local delayTime = 0
	self:runAction(utils.getDelayAction(delayTime,function (  )
        local moveNode = self:createParticle()
        moveNode:setPosition(ccp(originPos.x, originPos.y))
        self.ui.m_particle:addChild(moveNode)
        local function callback()
            moveNode:removeFromParent()
			self.dbs10Ctrl:reqTeamMember(self.dbs10Ctrl.playoff)
        end
        local moveTo = cc.MoveTo:create(0.75, ccp(targetPos.x, targetPos.y))
        local func = cc.CallFunc:create(callback)
        moveNode:runAction(cc.Sequence:create(moveTo, func))
    end))
end

function DragonBattleTeamView:createParticle( )
    local tempNode = cc.Node:create()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    local plistPath = rootPath.."skinparticle/jiesuo_tuoweilizi.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    tempNode:addChild(particle)
    return tempNode
end

function DragonBattleTeamView:updateIndex(tbl)
	self.showIndex = atoi(tbl)
	self:updateAllView()
end

function DragonBattleTeamView:updateAllView()
	self.showData = {}
	local posY = self.totalHeight - cell1Height
	for k=1, self.teamNum do
		local cellOpen = false
		if k == self.showIndex then
			cellOpen = true
		end
		local insertData1 = {type=1, title=k, open=cellOpen, teamId=k, index=k}

		local cell = nil
		if not self.cells[k] then
			cell = Drequire("game.dragonBattle.S10.command.DragonBattleTeamCell"):create()
			self.cells[k] = cell
			self.ui.m_layerTab:addChild(cell)
		else
			cell = self.cells[k]
		end
		cell:refreshCell(insertData1, k)
		cell:setPositionY(posY)
		posY = posY - cell1Height
		
		if cellOpen then
			self.openLayer:setPositionY(self.totalHeight - self.openCellHeight - cell1Height*k)
			local teamData = self.listData[k]
			if not table.isNilOrEmpty(teamData) then
				table.sort(teamData, function (a, b)
					if atoi(a.commandTroopType) == atoi(b.commandTroopType) then
						return atoi(a.power) > atoi(b.power)
					else
						return atoi(a.commandTroopType) > atoi(b.commandTroopType)
					end
				end)
				for key, value in ipairs(teamData) do
					local insertData2 = {type=2, title=value.uid, data = value, index=k}
					table.insert(self.showData, insertData2)
				end
			end
			self.m_tabView:reloadData()
			posY = posY - self.openCellHeight
		end
	end
end

function DragonBattleTeamView:getMemberData(tbl)
	self:updatePermission(tbl)
	self.listData = {}
	for k, v in ipairs(tbl.list or {}) do
		if atoi(v.fight) > 0 then
			if v.uid == utils.getSelfUid() 
			and v.commandTeamId 
			and self.showIndex == 0 then
				self.showIndex = atoi(v.commandTeamId)
			end
	
			local teamId = atoi(v.commandTeamId)
			if teamId > 0 then
				if table.isNilOrEmpty(self.listData[teamId]) then
					self.listData[teamId] = {}
				end
				table.insert(self.listData[teamId], v)
			else
				if table.isNilOrEmpty(self.listData[1]) then
					self.listData[1] = {}
				end
				table.insert(self.listData[1], v)
			end
		end
	end
	self:updateAllView()
end

function DragonBattleTeamView:updatePermission(tbl)
	self.ui.m_sprYes:setVisible(atoi(tbl.commandPermissions) == 0)
end

function DragonBattleTeamView:cellSizeForTable(tab, idx)
    if self.showData[idx + 1] then
		local type = self.showData[idx + 1].type
		
		local width, height = unpack(showType[type] or {0, 0})
		return width, height
    end
    return 0, 0
end

function DragonBattleTeamView:numberOfCellsInTableView(tab)
    return #self.showData
end

function DragonBattleTeamView:tableCellAtIndex(tab, idx)
    if idx >= #self.showData then return end

    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S10.command.DragonBattleTeamCell"):create()
    end
    cell:refreshCell(self.showData[idx + 1], idx)
    return cell
end

function DragonBattleTeamView:tableCellTouched(tab, cell)
	
end

function DragonBattleTeamView:onClickChooseBtn()
	local rank = self.dbs10Ctrl:getSelfAllianceRank()
	if rank == 5 then
		if self.dbs10Ctrl.commandPermissions ~=1 then
			local function confirm()
				self.dbs10Ctrl:reqRestrictedR4()
			end
			YesNoDialog:show(getLang("52525403"), confirm)
		else
			self.dbs10Ctrl:reqRestrictedR4()
		end
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200383"), 3, 0, true)
	end
end

function DragonBattleTeamView:onClickBtnBack()
    PopupViewController:call("removePopupView", self)
end

return DragonBattleTeamView
