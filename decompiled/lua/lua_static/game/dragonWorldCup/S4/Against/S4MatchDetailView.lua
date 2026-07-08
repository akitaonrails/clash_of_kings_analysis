-- 世界杯S4匹配信息
local S4MatchDetailView = class("S4MatchDetailView",
	function()
		return PopupBaseView:create()
	end
)

function S4MatchDetailView:create(matchUuid, index)
	local view = S4MatchDetailView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4MatchDetailView_ui"):create(view, 1)
	if view:initView(matchUuid, index) then
		return view
	end
end

function S4MatchDetailView:initView(matchUuid, index)
	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self.matchUuid = matchUuid
	self.index = index 

	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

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

	self:getData()
	return true
end

function S4MatchDetailView:getData()
	local paramSet = {"matchUuid", CCString:create(self.matchUuid)}
	if self.matchUuid == "" then
		paramSet = {"index", CCInteger:create(self.index)}
	end
	utils.requestServer('worldcup.matchDetail', {paramSet}, nil, function ( tbl )
		-- dump( tbl, 'worldcup.matchDetail,,,' , 10)
		self.ui.m_lblVs1:setString(string.format( "%s VS %s",tbl.teams[1].abbr, tbl.teams[2].abbr))
		self.ui.m_lblVs2:setString(string.format( "%s : %s",CC_CMDITOA(atoi(tbl.teams[1].score)), CC_CMDITOA(atoi(tbl.teams[2].score))))
		self.dwcs4Ctrl:setAllianceFlag(tbl.teams[1].icon, self.ui.m_nodeFlag1, 120)
		self.dwcs4Ctrl:setAllianceFlag(tbl.teams[2].icon, self.ui.m_nodeFlag2, 120)
		self.ui.m_camp1:setString(string.format( "%s", tbl.teams[1].abbr))
		self.ui.m_camp2:setString(string.format( "%s", tbl.teams[2].abbr))

		self.ui.m_sprLose1:setVisible(tbl.teams[1].win ~= "1")
		self.ui.m_sprWin1:setVisible(tbl.teams[1].win == "1")
		self.ui.m_sprLose2:setVisible(tbl.teams[2].win ~= "1")
		self.ui.m_sprWin2:setVisible(tbl.teams[2].win == "1")

		local source_data = {}
		if tbl.time then
			local one_data = {des1=getLang("10200481"), des2=CCCommonUtilsForLua:call("timeStampToDate", tonumber(tbl.time)/1000)}
			table.insert( source_data, #source_data+1, one_data )
		end

		if tbl.crystalMine then
			local one_data = {des1=getLang("52133194"), des2=tbl.crystalMine}
			table.insert( source_data, #source_data+1, one_data )
		end

		if tbl.teamProperty then
			local one_data = {des1=getLang("10200483"), des2=tbl.teamProperty}
			table.insert( source_data, #source_data+1, one_data )
		end

		if tbl.mvp then
			local one_data = {des1=getLang("10200484"), des2=tbl.mvp }
			table.insert( source_data, #source_data+1, one_data )
		end

		self.ui:setTableViewDataSource("m_listTableView", source_data)
	end )
end

function S4MatchDetailView:onEnter( )
	
end

function S4MatchDetailView:onExit( )
	
end

function S4MatchDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function S4MatchDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

return S4MatchDetailView