-- s8冠军场界面
local DragonBattleS8ChampionView = class("DragonBattleS8ChampionView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS8ChampionView.__index = DragonBattleS8ChampionView

local DragonBattleS8ChampionPageCell = class("DragonBattleS8ChampionPageCell", function()
	return CCTableViewCell:new()
end)

function DragonBattleS8ChampionView:create(params)
	local view = DragonBattleS8ChampionView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChampionView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS8ChampionView:initView(params)
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
	if self.dbs8Ctrl.allPlayerNum == 8 then --测试赛
		self.ui.m_lblTitle1:setString(string.format( "%s   %s",getLang("10200416"),getLang("10200418", self.dbs8Ctrl.allPlayerNum)))
	else
		self.ui.m_lblTitle1:setString(string.format( "%s   %s",getLang("10200415"),getLang("10200418", self.dbs8Ctrl.allPlayerNum)))
	end
	
	self:setData(params)
    self:createPageTableView(1)
	return true
end

function DragonBattleS8ChampionView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "MsgDragonBattleS8ChooseGroup")
	if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))   
end

function DragonBattleS8ChampionView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8ChooseGroup")
	if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function DragonBattleS8ChampionView:setData(params)
	self.params = params
	self.state = atoi(params.state)
	self.nextRank = atoi(params.nextRank)
	self.nextTime = tonumber(params.nextTime) or 0
	self.selfRank = atoi(params.selfRank)
	self.selfTime = tonumber(params.selfTime) or 0
	self.areaStartTime = tonumber(params.areaStartTime) or 0
	self.fightBeginTime = tonumber(params.fightBeginTime) or 0
	self.dbFightEndTime = tonumber(params.dbFightEndTime) or 0
	self.selfGroup = atoi(params.selfGroup)
	local groupMemNum = self.dbs8Ctrl.allPlayerNum / self.dbs8Ctrl.groupNum
	self.m_data = {}
	for k=1, self.dbs8Ctrl.groupNum / 2 do
		local v = {}
		v.selfGroup = self.selfGroup
		v.group = 2*k - 1
		v.state = self.state
		v.showPlus = self.state == DragonBattleState.champion_choose_group and self.dbs8Ctrl.champion == 1
		v.canAdd = v.showPlus and self.selfGroup == 0 and ((self.nextTime == 0) or self.nextTime > self.selfTime)
		v.alliance = {}
		local tempTbl1 = {}
		local tempTbl2 = {}
		for i=1, groupMemNum do
			local vv1 = clone(v)
			local vv2 = clone(v)
			vv2.group = 2*k
			table.insert( tempTbl1, #tempTbl1+1, vv1)
			table.insert( tempTbl2, #tempTbl2+1, vv2)
		end 
		table.insert( self.m_data, #self.m_data+1, {tempTbl1,tempTbl2})
	end

	for k, v in ipairs(params.teams or {}) do
		local group = atoi(v.group)
		local index = atoi(v.index)
		local main_i = math.floor((group - 1)/2) + 1
		local sub_i = (group - 1) % 2 + 1
		local insertGroup = self.m_data[main_i]
		if insertGroup and insertGroup[sub_i] and insertGroup[sub_i][index] then
			insertGroup[sub_i][index].alliance = v
		end
	end
	self.ui.m_btnRecord:setVisible(self.state ~= DragonBattleState.champion_choose_group)
	self:setTxtView()
end

function DragonBattleS8ChampionView:setTxtView()
	if self.dbs8Ctrl.champion and self.selfGroup > 0 then
		self.ui.m_lblMyAlliance1:setVisible(true)
		self.ui.m_lblMyAlliance1:setString(getLang("10200401", self.dbs8Ctrl:getGroupStrByIndex(self.selfGroup),self.dbs8Ctrl:getMatchTimeStr(self.selfGroup)))
	end
	self:updateTime(0)
end

function DragonBattleS8ChampionView:updateView(dict)
	local dictTbl = dictToLuaTable(dict)
	utils.requestServer('dragonBattle8.championInfo', nil, nil, function ( tbl )
		-- dump( tbl, 'dragonBattle8.championInfo,,,' , 10)
		if not table.isNilOrEmpty(tbl.groupInfo) then
			local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
			local selfAllianceId = playerInfo:call("getAllianceId")
			if dictTbl.group and dictTbl.groupIndex then
				for k, v in ipairs(tbl.groupInfo.teams or {}) do
					if selfAllianceId == v.allianceId then
						v.group = dictTbl.group
						v.index = dictTbl.groupIndex
					end
				end
			end
			
			self:setData(tbl.groupInfo)
			self:createPageTableView(self.m_curIndex)
		end
    end )
end

function DragonBattleS8ChampionView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.state == DragonBattleState.champion_choose_group then --选分组
		if self.nextRank > 0 then
			local timeLeft = self.nextTime - now > 0 and self.nextTime - now or 0
			self.ui.m_lblTitle2:setVisible(true)
			self.ui.m_lblTitle2:setString(getLang("10200399", self.nextRank, CC_SECTOA(timeLeft/1000)))
		end

		if self.selfRank > 0 then
			local timeLeft = self.selfTime - now > 0 and self.selfTime - now or 0
			self.ui.m_lblTitle3:setVisible(true)
			local str = getLang("10200400", self.selfRank)
			if timeLeft > 0 then
				str = str .. "  " .. getLang("10200526", CC_SECTOA(timeLeft/1000))
			else
				if self.selfGroup > 0 then
					str = str .. "  " .. getLang("10200525")
				else
					str = str .. "  " .. getLang("10200527")
				end
			end
			self.ui.m_lblTitle3:setString(str)
		end

	elseif self.state == DragonBattleState.champion_group_end then --小组赛结束时间
		if self.areaStartTime > now then
			local timeLeft = self.areaStartTime - now
			self.ui.m_lblTitle2:setVisible(true)
			self.ui.m_lblTitle2:setString(getLang("5200102") .. CC_SECTOA(timeLeft/1000))
		end

	elseif self.state == DragonBattleState.prepare then --匹配阶段&比赛阶段（还没打）
		if self.fightBeginTime > now and self.dbs8Ctrl.champion then
			local timeLeft = self.fightBeginTime - now
			self.ui.m_lblTitle2:setVisible(true)
			self.ui.m_lblTitle2:setString(getLang("5200102") .. CC_SECTOA(timeLeft/1000))
		end
	elseif self.state == DragonBattleState.fight then --比赛阶段（比赛中）
		if self.dbFightEndTime > now and self.dbs8Ctrl.champion then
			local timeLeft = self.dbFightEndTime - now
			self.ui.m_lblTitle2:setVisible(true)
			self.ui.m_lblTitle2:setString(getLang("5200103") .. CC_SECTOA(timeLeft/1000))
		end
	end
end

function DragonBattleS8ChampionView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS8ChampionView:onClickRecordBtn()
	
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordView"):create(1)
	PopupViewController:addPopupInView(view)
end

function DragonBattleS8ChampionView:onBtnReward()
	self.dbs8Ctrl:openRoundRewardView()
end

function DragonBattleS8ChampionView:createPageTableView(index)
	local tempIndex = index
	self.m_curIndex = 1
	self.m_cellCount = #self.m_data
	self.pointArr = {}
	self.m_tableViewSize = self.ui.m_layerContent:getContentSize()
	local height = self.m_tableViewSize.height

	if self.m_tableView then
		self.m_tableView:removeFromParent()
		self.m_tableView = nil
	end

	local function createFunc(index)
		return DragonBattleS8ChampionPageCell.create(self.m_data[index + 1], height)
	end

	local function refreshFunc(cell, index)
		cell:refresh(self.m_data[index + 1], height)
	end

	local function cellMoveEvent(cell, index)
		self.m_curIndex = index + 1
		self:refresh()
	end

	self.m_tableView = Drequire("game.utility.TableViewCircle").new({
		size          = self.m_tableViewSize,
		direction     = kCCScrollViewDirectionHorizontal,
		createFunc    = createFunc,
		refreshFunc   = refreshFunc,
		cellMoveEvent = cellMoveEvent,
		cellNum       = self.m_cellCount,
		cellSize      = self.m_tableViewSize
	})

	self.ui.m_layerContent:addChild(self.m_tableView)
	self:setTabPoint()
	self:moveCellToIndex(tempIndex)
end

function DragonBattleS8ChampionView:setTabPoint()
	local basePosX = 50
	local firstPosX = - (self.m_cellCount - 1)/2 * basePosX
	for i=1, self.m_cellCount do 
		local pointSpr1 = CCLoadSprite:createSprite("DBSE_cp_07.png")
		local pointSpr2 = CCLoadSprite:createSprite("DBSE_cp_06.png")
		pointSpr1:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		pointSpr2:setPosition(cc.p(firstPosX + (i-1)*basePosX, 0))
		self.ui.m_nodePage:addChild(pointSpr2)
		self.ui.m_nodePage:addChild(pointSpr1)
		local data = {p1 = pointSpr1, p2 = pointSpr2}
		table.insert(self.pointArr, #self.pointArr+1, data)
	end
	self:updateTabPoint()
end

function DragonBattleS8ChampionView:updateTabPoint()
	for i=1, #self.pointArr do
		if self.m_curIndex == i then
			self.pointArr[i].p1:setVisible(true)
		else
			self.pointArr[i].p1:setVisible(false)
		end
	end
end

function DragonBattleS8ChampionView:refresh()
	self:updateTabPoint()
end

function DragonBattleS8ChampionView:moveCellToIndex(index, showAciton)
	-- self:refresh()

	if showAciton and showAciton == true then
		self.m_tableView:moveNextCell(index - 1, true)
	else
		self.m_tableView:moveNextCell(index - 1, false)
	end
end

--------------------------------------------------------------------------
function DragonBattleS8ChampionPageCell.create(data, height)
	local ret = DragonBattleS8ChampionPageCell.new()
    ret:initView(data, height)
    return ret
end

function DragonBattleS8ChampionPageCell:initView(data, height)
	self:refresh(data, height)
end

function DragonBattleS8ChampionPageCell:refresh(data, height)
	for k=1, #data do
		local node = self:getChildByTag(1000+k)
		if node == nil then
			node = Drequire("game.dragonBattle.S8.DragonBattleS8ChampionGroupCell"):create()
			node:setTag(1000+k)	
			node:setPosition(ccp(0, height - 420 * k))	
			self:addChild(node)
		end
		node:refreshCell(data[k], k)
	end
end

--------------------------------------------------------------------------

return DragonBattleS8ChampionView
