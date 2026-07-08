-- 联盟锦标赛对阵图
local ConferenceTournamentAgainstView = class("ConferenceTournamentAgainstView",
	function()
		return PopupBaseView:create()
	end
)
ConferenceTournamentAgainstView.__index = ConferenceTournamentAgainstView

function ConferenceTournamentAgainstView:create(params)
	local view = ConferenceTournamentAgainstView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentAgainstView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function ConferenceTournamentAgainstView:initView(params)
	self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self.lineConfig = {
		{type=1, dir=0, num=4, pX=80, eX=160, eY=-110},
		{type=2, dir=0, num=2, pX=160, eX=320, eY=-115},
		{type=3, dir=0, num=1, pX=320, eX=0, eY=-115},
		{type=3, dir=1, num=1, pX=320, eX=0, eY=-280},
		{type=2, dir=1, num=2, pX=160, eX=320, eY=-115},
		{type=1, dir=1, num=4, pX=80, eX=160, eY=-115},
	}
	self.allianceConfig = {
		{num=8, pX=40, eX=80, eY=-45},
		{num=4, pX=80, eX=160, eY=-125},
		{num=2, pX=160, eX=320, eY=-115},
		{num=1, pX=320, eX=0, eY=-115},
		{num=1, pX=320, eX=0, eY=-165},
		{num=2, pX=160, eX=320, eY=-115},
		{num=4, pX=80, eX=160, eY=-115},
		{num=8, pX=40, eX=80, eY=-125},
	}
	self.lineData = {}
	self.allianceData = {}
	self.battleBeginTime = atoi(params)*1000
	self.startTimeTbl = {}
	self.vsArray = {}
	self:onEnterFrame()
	self:createAgainstView()
	
	return true
end

function ConferenceTournamentAgainstView:sendCmdGetData()
	utils.requestServer('allianceTournament.getAgainstView', nil, nil, function ( tbl )
        -- dump( tbl, 'allianceTournament.getAgainstView,,,' , 10)
		self:setData(tbl)
    end )
end

function ConferenceTournamentAgainstView:createAgainstView()
	local postionYNow = self.ui.m_layerContent:getContentSize().height

	for k, v in ipairs(self.lineConfig) do
		v.info = {}
		self:createLineNode(v, postionYNow)
		postionYNow = postionYNow + v.eY
		if k == 3 then
			self:createVsNode(postionYNow)
		end
	end

	postionYNow = self.ui.m_layerContent:getContentSize().height
	for k, v in ipairs(self.allianceConfig) do
		v.info = {}
		self:createAllianceNode(v, postionYNow)
		postionYNow = postionYNow + v.eY
	end
end

function ConferenceTournamentAgainstView:createLineNode(data, basePos)
	if table.isNilOrEmpty(self.lineData[data.num])  then
		self.lineData[data.num] = {}
	end
	for k =1, data.num do
		local node = Drequire("game.ConferenceTournament.ConferenceTournamentAgainstLine"):create(data)
		node:setPositionX(data.pX+ (k-1)*data.eX)
		node:setPositionY(basePos + data.eY)
		self.ui.m_layerContent:addChild(node)
		table.insert(self.lineData[data.num], node)
	end
end

function ConferenceTournamentAgainstView:createAllianceNode(data, basePos)
	if table.isNilOrEmpty(self.allianceData[data.num])  then
		self.allianceData[data.num] = {}
	end
	for k =1, data.num do
		local node = Drequire("game.ConferenceTournament.ConferenceTournamentAgainstCell"):create(data)
		node:setPositionX(data.pX + (k-1)*data.eX)
		node:setPositionY(basePos + data.eY)
		self.ui.m_layerContent:addChild(node)
		table.insert(self.allianceData[data.num], node)
	end
end

function ConferenceTournamentAgainstView:createVsNode(basePos)
	local node = cc.Node:create()
	local spr = CCLoadSprite:createSprite("CTF_04.png")
	node:addChild(spr)
	spr:setScale(0.8)
	node:setPosition(ccp(320, basePos - 140))
	self.ui.m_layerContent:addChild(node)

	self.lblLastResult =  CCLabelIF:call("create","")
	self.lblLastResult:call("setFontSize",20)
	self.lblLastResult:setPositionX(-70)
	node:addChild(self.lblLastResult)
end

function ConferenceTournamentAgainstView:setData(tbl)
	self.vsArray = tbl.array or {}
	self:getRoundStartTime()
	self:refreshView()
end

function ConferenceTournamentAgainstView:getRoundStartTime()
	self.startTimeTbl = {}
	if #self.vsArray > 1 then 
		for k, v in ipairs(self.vsArray) do
			if v[1] then
				table.insert(self.startTimeTbl, atoi(v[1].startTime))
			end
		end
	end
end

function ConferenceTournamentAgainstView:getBattleStartTime(now)
	local battleStartTime = 0 
	for k, v in ipairs(self.startTimeTbl) do
		if v > now and v - now <= 60 * 1000 then
			battleStartTime = v
			break
		end
	end
	return battleStartTime
end

function ConferenceTournamentAgainstView:refreshView()
	local now = WorldController:call("getInstance"):call("getTime")
	local index = 0 -- 战斗index
	local lastEndTime = 0 -- 上一轮结束后，下一轮开始显示布阵
	for k, v in ipairs(self.vsArray) do
		local tempTime = lastEndTime
		for t=1, #v do
			-- 特殊情况，服务器未计算出所有战斗阶段
			if k==1 and #self.vsArray == 1 then
				v[t].startTime = self.battleBeginTime
			end
			index = index + 1
			if not table.isNilOrEmpty(v[t]) then
				local winIndex = 1
				if v[t].name1 ~= "" and v[t].name2 ~= "" then
					if atoi(v[t].score1) == atoi(v[t].score2) then
						winIndex = v[t].winnerTeamId == v[t].teamId2 and 2 or 1
					else
						winIndex = atoi(v[t].score1) > atoi(v[t].score2) and 1 or 2
					end
				elseif v[t].name1 == "" and v[t].name2 ~= "" then
					winIndex = 2
				elseif v[t].name2 == "" and v[t].name1 ~= "" then
					winIndex = 1
				end

				local cell1Data = {
					winIndex = winIndex,
					isWin = winIndex == 1,
					name = v[t].name1,
					icon = v[t].icon1,
					serverId = v[t].serverId1,
					startTime = v[t].startTime,
					endTime = v[t].endTime,
					lastEndTime = tempTime,
					teamId = v[t].teamId1,
					isKing = #v == 1 and winIndex == 1,
					index = index,
					score1 = v[t].score1,
					score2 = v[t].score2,
					noPlay = v[t].name2 == "",
				}
				local cell2Data = {
					winIndex = winIndex,
					isWin = winIndex == 2,
					name = v[t].name2,
					icon = v[t].icon2,
					serverId = v[t].serverId2,
					startTime = v[t].startTime,
					endTime = v[t].endTime,
					lastEndTime = tempTime,
					teamId = v[t].teamId2,
					isKing = #v == 1 and winIndex == 2,
					index = index,
					score1 = v[t].score1,
					score2 = v[t].score2,
					noPlay = v[t].name1 == "",
				}
				self.allianceData[#v][2*t-1]:refreshCell(cell1Data, 2*t-1)
				self.allianceData[#v][2*t]:refreshCell(cell2Data, 2*t)
				lastEndTime = math.max(atoi(v[t].endTime), lastEndTime)

				if #v ~= 1 then -- 最后一轮没有线条
					local tmp = {
						isWin = winIndex,
						des = string.format("%d-%d", atoi(v[t].score1), atoi(v[t].score2)),
						startTime = v[t].startTime,
						endTime = v[t].endTime,
						lastEndTime = lastEndTime,
					}
					self.lineData[#v/2][t]:refreshCell(tmp)
				else -- 决赛比分
					if now > atoi(v[t].endTime) then
						self.lblLastResult:call("setString",tostring(string.format("%d-%d", atoi(v[t].score1), atoi(v[t].score2))))
					end
				end
			end
		end
	end
end

function ConferenceTournamentAgainstView:onEnter()
	UIComponent:call("showPopupView", 1)  
	local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
	self:sendCmdGetData()
end

function ConferenceTournamentAgainstView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function ConferenceTournamentAgainstView:onClickBtnBack()
	self:call("closeSelf")
end

function ConferenceTournamentAgainstView:onEnterFrame(dt)
	local now = WorldController:call("getInstance"):call("getTime")
	if self.battleBeginTime and self.battleBeginTime > now then
		local remain = math.max(self.battleBeginTime - now, 0)/1000
		-- self.ui.m_lblTitle1:setString(getLang("52248357", format_time(remain)))
		self.ctCtrl:createColorText(self.ui.m_lblTitle1, cc.size(300, 0), getLang("52248357", format_time(remain)))
		if remain > 60 and remain <= 61 then -- 进场前一分钟刷新下数据
			self:sendCmdGetData()
		end
	else
		local battleStartTime = self:getBattleStartTime(now)
		if battleStartTime > 0 then
			local remain = math.max(battleStartTime - now, 0)/1000
			-- self.ui.m_lblTitle1:setString(getLang("52248357", format_time(remain)))
			self.ctCtrl:createColorText(self.ui.m_lblTitle1, cc.size(300, 0), getLang("52248357", format_time(remain)))
			if remain > 58 and remain <= 59 then -- 每场比赛开始前刷新数据
				self:refreshView()
			end
		else
			self.ui.m_lblTitle1:setString("")
		end
	end
end

return ConferenceTournamentAgainstView
