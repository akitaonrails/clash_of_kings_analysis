-- s11抽签页
local DragonBattleS11DrawView = class("DragonBattleS11DrawView",
	function()
		return PopupBaseView:create()
	end
)
DragonBattleS11DrawView.__index = DragonBattleS11DrawView

function DragonBattleS11DrawView:create(params)
	local view = DragonBattleS11DrawView.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11DrawView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function DragonBattleS11DrawView:initView(params)
	self.params = params
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()

	self.chooseIdx = -1
	local selfAllianceId = ""
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local allianceInfo = playerInfo:getProperty("allianceInfo")
	if playerInfo and playerInfo:call("isInAlliance") then
        selfAllianceId = playerInfo:call("getAllianceId")
    end
	self.selfAllianceId = selfAllianceId

	self.rank = allianceInfo:getProperty('rank')
	self.m_s8Rank = -1
	local battleInfo = self.dbs11Ctrl:getBattleInfo()
	if battleInfo then
		self.m_s8Rank = atoi(battleInfo.rank)
	end

	self:setData()
	self:addCells()
	return true
end

function DragonBattleS11DrawView:setData()
	local areaInfo = self.params.areaInfo
	
	self.myRowIdx = -1
	self.showData = {}
	if not table.isNilOrEmpty(areaInfo.teams) then
		local teams = areaInfo.teams
		local teamsArr= table.shuffle(teams)
		local count = 4 
		local tempTeam = {}
		for k=1, #(teamsArr or {}) do
			local rowIdx = math.floor((k - 1) / count) + 1
			local cowCellIdx = (k % count) ==0 and count or (k % count)
			local teamData = teamsArr[k] or {}
			table.insert(tempTeam, cowCellIdx, teamData)
			if k % count == 0 then
				table.insert(self.showData, #self.showData+1, tempTeam)
				tempTeam = {}
			end
			if teamData and self.selfAllianceId == teamData.allianceId then
				self.myRowIdx = atoi(teamData.sign) > 0 and rowIdx or -1
			end
		end
	end
end

function DragonBattleS11DrawView:addCells()
	self.ui.m_listNode:removeAllChildren()
	self.ui.m_listNode:setVisible(false)
	local x,y = self.ui.m_listNode:getPosition()
    self.cardCellList = {}
	self.cardRowPosList = {}
	local scaleNum = 1
	local rowNum = #self.showData 

	local startX = -350
	local startY = y - 90 - 200 * 0.5
	-- local cWidth = 640 * scaleNum
	local rHeight = 200 * scaleNum * 0.6
	local offSetY = 200 * 0.8
	for row = 1, rowNum do
		local cell = Drequire("game.dragonBattle.S11.DragonBattleS11DrawCell"):create()
		-- local tmpX = startX + (col - 1) * cWidth
		local tmpY = startY - (row - 1) * rHeight - offSetY
		cell.myDelegate = self
		cell:setScale(scaleNum)
		cell:setPosition(-320, tmpY)
		cell:refreshCell(self.showData[row], row)
		self.ui.m_listNode:addChild(cell)
		table.insert(self.cardCellList, cell)
		table.insert(self.cardRowPosList, tmpY)
	end
end

function DragonBattleS11DrawView:onEnter()
	if #self.showData > 0 then
		local function dCbfun()
			local function finishCb(event)
				self.ui.m_listNode:setVisible(true)
				self.ui.m_listNode:setScale(0)
				self.ui.m_listNode:runAction(cc.ScaleTo:create(0.2,1))
				self.ui.m_drawAniNode:setVisible(false)
			end
			local jsonName = "dbS11_face_draw"
			self:playAniByName(self.ui.m_drawAniNode, jsonName, "sk_"..jsonName, "animation", false, nil, 5, finishCb)
		end
		
		runTimeDelayFunc(self, dCbfun, 0.1)
	end
	registerScriptObserver(self, self.updateSign, "MsgDragonBattleS8LotResult")
end

function DragonBattleS11DrawView:onExit()
	unregisterScriptObserver(self, "MsgDragonBattleS8LotResult")
end

function DragonBattleS11DrawView:onClickChoose(cell,tag,rowIdx)
	local dragonBattleState = ActivityController.getInstance():getProperty("dragonBattleState")
	if dragonBattleState ~= DragonBattleState.champion_draw then
		return
	end

	if self.m_s8Rank > 0 then return end
	if self.rank < 5 then return end	
	if self.myRowIdx > 0 then return end

	local function drawFun()
		for _, cnode in pairs(self.cardCellList) do
			cnode:updChoose(tag,rowIdx)
		end

		utils.requestServer('dragonBattle8.sign', 
		nil, nil, function ( tbl )
			-- dump(tbl, "dragonBattle8.sign", 10)
			self:playDraw(cell,tag,rowIdx)
		end )
	end
	YesNoDialogExp(nil, getLang("52525603"), drawFun, {ccbi="DragonBattleS11YesNoDialog.ccbi",oneBtnOK = true})
end

function DragonBattleS11DrawView:onClickBtnBack()
	self:call("closeSelf")
end

function DragonBattleS11DrawView:playDraw(cell,tag,rowIdx)
	self.myRowIdx = rowIdx
	local cData = {}
	for index = 1, #self.showData do
		for key, v in pairs(self.showData[index]) do
			if v and self.selfAllianceId == v.allianceId then
				cData = v
				break
			end
		end
	end
	
	local function finishCb(event)
		self.ui.m_showMoveNode:stopAllActions()
		self.ui.m_showMoveNode:setScale(1)
		self.ui.m_showMoveNode:setPosition(ccp(0,0))

		local cPos = cell:getCardPosByIdx(tag)
		local x = cPos.x-320
		local y = self.cardRowPosList[rowIdx]+ 200 * 0.5
		local spa = cc.Spawn:create(cc.ScaleTo:create(0.3,0),cc.MoveTo:create(0.3,ccp(x,y)))
		local func1 = cc.CallFunc:create(function() 
			self.ui.m_fanpaiNode:setVisible(false)
			if cell and self.sign then
				cell:updSign(tag, cData, self.sign)
			end
		end)
		local seq = cc.Sequence:create(spa, func1)
		self.ui.m_showMoveNode:runAction(seq)
	end

	local function showCardDescCb(event)
		if not table.isNilOrEmpty(cData) then
			self.ui.m_drawDesc:setVisible(true)
			local childTable = self.ui.m_drawDesc:getChildren()
			for _, node in pairs(childTable) do
				node:setOpacity(0)
				local fadeIn   = cc.FadeIn:create(0.3)
				node:runAction(fadeIn)
			end
			self.ui.m_drawNum:setVisible(not string.isNilOrEmpty(self.sign))
			if self.sign then
				self.ui.m_drawNum:setString(self.sign)
			end
			local abbr = cData.abbr or ""
			local serverId = cData.serverId or ""
			self.ui.m_abbr:setString(string.format( "#%s %s",serverId, abbr))
		end
	end
	self.ui.m_fanpaiNode:setVisible(true)
	self.ui.m_drawDesc:setVisible(false)
	local jsonName = "dbS11_face_fanpai"
	self:playAniByName(self.ui.m_fanpaiAniNode, jsonName, "sk_"..jsonName, "animation", false, finishCb, 1.5, showCardDescCb)
end

function DragonBattleS11DrawView:updateSign(dict)
	local tbl = dictToLuaTable(dict)
	self.sign = tbl.sign
end

function DragonBattleS11DrawView:playAniByName(pNode, jsonName, atlasName, aniName, loopState, compledCb, dTime, dCbfun)
	pNode:removeAllChildren()
	local atlasfile    = atlasName..".atlas"
    local jsonfile     = jsonName..".json"
    local animationObj = utils.createSpineAnimation(atlasfile, jsonfile)
    if animationObj then
		pNode:addChild(animationObj)
        animationObj:setAnimation(0, aniName, loopState)
		if compledCb then
			animationObj:registerSpineEventHandler(compledCb, spEventType.SP_ANIMATION_COMPLETE)
		end
		if dTime and dCbfun then
			runTimeDelayFunc(self, dCbfun, dTime)
		end
	end
end

return DragonBattleS11DrawView
