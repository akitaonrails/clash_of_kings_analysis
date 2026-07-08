-- 巨龙s8对战详细信息
local DragonBattleS8RecordDetailView = class("DragonBattleS8RecordDetailView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS8RecordDetailView:create(params)
	local view = DragonBattleS8RecordDetailView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8RecordDetailView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS8RecordDetailView:initView(params)
	self.params = params
	self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()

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

function DragonBattleS8RecordDetailView:getData()
	utils.requestServer('dragonBattle8.groupTeamDetail', {{"group",CCInteger:create(self.params)}}, nil, function ( tbl )
		-- dump( tbl, 'dragonBattle8.groupTeamDetail,,,' , 10)
		local source_data = {{}}
		for k, v in ipairs(tbl.teams or {}) do
			table.insert( source_data, #source_data+1, v )
		end
		self.ui:setTableViewDataSource("m_listTableView", source_data)
	end )
end

function DragonBattleS8RecordDetailView:onEnter( )
	
end

function DragonBattleS8RecordDetailView:onExit( )
	
end

function DragonBattleS8RecordDetailView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS8RecordDetailView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

return DragonBattleS8RecordDetailView