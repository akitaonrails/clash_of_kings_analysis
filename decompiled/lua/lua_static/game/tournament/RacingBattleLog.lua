local TournamentControllerInst = TournamentControllerInst
local RacingBattleLog = class("RacingBattleLog", function()
    return PopupBaseView:create()
end)

function RacingBattleLog:ctor()
end
   

function RacingBattleLog:create(switchIdx,data,ctr)
	TournamentControllerInst = ctr
    local view = RacingBattleLog.new()
    Drequire("game.tournament.RacingBattleLog_ui"):create(view, 1)
    if view:initView(switchIdx,data) then return view end
end

function RacingBattleLog:onEnter()
	UIComponent:call("showPopupView", 1)
	self:setTitleName(getLang(TournamentControllerInst:getStringTbl().RiZhi))
	TournamentControllerInst:getBattleLogEvent():add(self.openBattleReport,self)
end

function RacingBattleLog:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function RacingBattleLog:onExit()
	TournamentControllerInst:getBattleLogEvent():remove(self.openBattleReport,self)
end

function RacingBattleLog:initView(switchIdx,data)
	dump("RacingBattleLog:initView",debug.traceback())
	switchIdx = switchIdx or 1
	local btnNum = 2
	--content root
	local contentNodes = {}
	local content_key = "m_contentTable"
	for i=1,btnNum do
		table.insert(contentNodes,self.ui[content_key .. i])
	end
	self.m_contentNodes = contentNodes

	local siwthUis = {}
	local names_spr = {"m_grey","m_highspr"}
	for i=1,btnNum do
		assert(self.ui[names_spr[1] .. i])
		assert(self.ui[names_spr[2] .. i])
		table.insert(siwthUis,{self.ui[names_spr[1] .. i],self.ui[names_spr[2] .. i]})
	end
	
	local touchClass = Drequire("utils.switchGroup")
	self.m_touchGroup = touchClass.create(siwthUis,handler(self,self.toggleIdx),switchIdx)

	--switch title
	local stringTbl = TournamentControllerInst:getStringTbl()
	local staticTextArr = {
		{self.ui.m_sTitle1,stringTbl.JingGongRiZi},
		{self.ui.m_sTitle2,stringTbl.FangShouRiZi},
		{self.ui.m_titleTxt,stringTbl.RiZhi},
	}

	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end

	local attack_repo = table.findAll(data.ary,function ( cur )
		return cur.type == "0" or cur.type == "1"
	end)

	local defend_repo = table.findAll(data.ary,function ( cur )
		return cur.type == "2" or cur.type == "3"
	end)

	dump(attack_repo,"attack_repo is ")
	dump(defend_repo,"defend_repo is ")

	local function sortByCTime(log1, log2)
		return atoi(log1.cTime) > atoi(log2.cTime)
	end
	table.sort(attack_repo, sortByCTime)
	table.sort(defend_repo, sortByCTime)
	self.ui.m_contentTable1._ctr = TournamentControllerInst
	self.ui.m_contentTable2._ctr = TournamentControllerInst
	self.ui:setTableViewDataSource("m_contentTable1", attack_repo)
	self.ui:setTableViewDataSource("m_contentTable2", defend_repo)
	utils.adaptTableSize(self.ui.m_contentTable1,self.ui.m_topFlag)
	utils.adaptTableSize(self.ui.m_contentTable2,self.ui.m_topFlag)
	
	self:registerTouchFuncs()
    return true
end

function RacingBattleLog:toggleIdx( idx )
	for i,v in ipairs(self.m_contentNodes) do
		self.m_contentNodes[i]:setVisible( i == idx )
	end
end

function RacingBattleLog:openBattleReport(param)
	if param then
		local result = param:objectForKey("result")
		result = tolua.cast(result, "CCArray")
		if result then
			local count = result:count()
			if count > 0 then
				local info = result:objectAtIndex(0)
				MailController:call("getInstance"):call("openMailByData", info, false)
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("115282"))
			end
		end
	end
end

function RacingBattleLog:onTouchBegan( x, y )
	return self.m_touchGroup:onTouchBegan(x,y)
end

function RacingBattleLog:onTouchMoved( x, y )
end


function RacingBattleLog:onTouchEnded( x, y )
	self.m_touchGroup:onTouchEnded(x,y)
end

return RacingBattleLog