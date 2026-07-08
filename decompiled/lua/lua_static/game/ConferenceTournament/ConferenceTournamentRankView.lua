-- 联盟锦标赛排行榜
local ConferenceTournamentRankView = class("ConferenceTournamentRankView",
	function()
		return PopupBaseView:create()
	end
)
ConferenceTournamentRankView.__index = ConferenceTournamentRankView

function ConferenceTournamentRankView:create(type, extpar)
	local view = ConferenceTournamentRankView.new()
	Drequire("game.ConferenceTournament.ConferenceTournamentRankView_ui"):create(view, 0)
	if view:initView(type, extpar) then
		return view
	else
		return nil
	end
end

function ConferenceTournamentRankView:initView(type, extpar)
	self.extpar = extpar
	self:sendCmdGetData(type)
	return true
end

function ConferenceTournamentRankView:sendCmdGetData(type)
	if type == 1 then -- 查看联盟成员列表
		utils.requestServer('allianceTournament.requestMemberList', nil, nil, function ( tbl )
			-- dump( tbl, 'allianceTournament.requestMemberList ,,,' , 10)
			self.ui.m_labelTitle:setString(getLang("52248335"))
			self.ui.m_nodeOwn:setVisible(true)
			self.ui.m_lblPower:setString(getLang("52248355", tbl.minePower or 0))
			self:setPlayerHead()
			local myTxt = ""
			local source_data = {}

			if tbl.memberList then
				table.sort(tbl.memberList, function (a ,b)
					if atoi(tbl.showSub) == 1 then
						return atoi(a.power) < atoi(b.power)
					else
						return atoi(a.power) > atoi(b.power)
					end
				end)

				for k, v in ipairs(tbl.memberList or {}) do
					if v.uid == utils.getSelfUid() then
						myTxt = atoi(tbl.showSub) == 1 and getLang("52248352", k) or k
					end
					v.type = type
					v.role = atoi(tbl.showSub) == 1 and 1 or 0
					v.index = k
					table.insert(source_data, v)
				end
			end
			
			if atoi(tbl.showSub) == 1 then 
				if tbl.subList then
					table.sort(tbl.subList, function (a ,b)
						return atoi(a.power) > atoi(b.power)
					end)
					for k, v in ipairs(tbl.subList or {}) do
						if v.uid == utils.getSelfUid() then
							myTxt = getLang("52248353", k)
						end
						v.type = type
						v.role = 2
						v.index = k
						table.insert(source_data, v)
					end
				end
			end

			if not table.isNilOrEmpty(self.extpar) then
				if self.extpar.state >=2 and tbl.canApplyTeam == "0" then
					self.ui.m_lblOwnTips:setString(getLang("52248412", #source_data))
				end
			end
			
			if myTxt == "" then
				myTxt = getLang("600115")
			end
			self.ui.m_lblName:setString(getLang("52248354", myTxt))
			self.ui:setTableViewDataSource("m_tableview", source_data)
		end )
	else -- 联盟排行界面
		utils.requestServer('allianceTournament.getTeamRankView', nil, nil, function ( tbl )
			-- dump( tbl, 'allianceTournament.getTeamRankView,,,' , 10)
			self.showRankTime = tonumber(tbl.showRankTime) or 0
			local now =  WorldController:call("getInstance"):call("getTime")
			self.ui.m_labelTitle:setString(getLang("52248336"))
			self.ui.m_nodeAll:setVisible(true)
			if now > self.showRankTime then
				local playerInfo = GlobalData:call("getPlayerInfo")
				local selfAllianceId = playerInfo:call("getAllianceId")
				local selfRank = 0
				local source_data = {}
				table.sort(tbl.teamArray, function (a ,b)
					if atoi(a.score) == atoi(b.score) then
						return atoi(a.power) > atoi(b.power)
					else
						return atoi(a.score) > atoi(b.score)
					end
				end)
				for k, v in ipairs(tbl.teamArray or {}) do
					if v.teamId == selfAllianceId then
						selfRank = k
					end
					v.type = type
					table.insert(source_data, v)
				end
				if selfRank > 0 then
					self.ui.m_lblSelfRank:setString(getLang("52248368", selfRank))
				else
					self.ui.m_lblSelfRank:setString(getLang("52248368", getLang("623952")))
				end
	
				self.ui:setTableViewDataSource("m_tableview", source_data)
			else
				self:onEnterFrame()
			end
		end )
	end
end

function ConferenceTournamentRankView:setPlayerHead() 
    self.ui.m_nodeHead:removeAllChildren()
	local head = GlobalData:call("getPlayerInfo"):getProperty("pic") or "g044"
	head = head .. ".png"
	local uid = utils.getSelfUid()
	local picVer = GlobalData:call("getPlayerInfo"):getProperty("picVer")
	local picfraId = GlobalData:call("getPlayerInfo"):getProperty("pic")
	local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
	self.ui.m_nodeHead:addChild(picSpr)
end

function ConferenceTournamentRankView:onEnterFrame(dt)
	local now =  WorldController:call("getInstance"):call("getTime")
	if self.showRankTime and self.showRankTime > now then
		local remain = math.max(self.showRankTime - now, 0)
		self.ui.m_lblSelfRank:setString(getLang("52248372", format_time(remain/1000) ))
	end
end

function ConferenceTournamentRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
end

function ConferenceTournamentRankView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

return ConferenceTournamentRankView
