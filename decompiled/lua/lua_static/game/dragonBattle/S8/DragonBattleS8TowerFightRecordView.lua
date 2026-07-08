
-- 巨龙s8 龙塔击杀记录view
local DragonBattleS8TowerFightRecordView = class("DragonBattleS8TowerFightRecordView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS8TowerFightRecordView:create(params)
	local view = DragonBattleS8TowerFightRecordView.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8TowerFightRecordView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function DragonBattleS8TowerFightRecordView:initView(params)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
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

	utils.requestServer('dragonBattle8.trebuchetKill', 
    {{"point",CCInteger:create(params.index)}}, nil, function ( tbl )
            -- dump(tbl, "dragonBattle8.trebuchetKill", 10)
            self:refreshView(tbl)
    end )

	return true
end

function DragonBattleS8TowerFightRecordView:refreshView(tbl)
    if tbl and tbl.kill then
		local sourceData = tbl.kill
		self.ui:setTableViewDataSource("m_listTableView", sourceData)
	end
end

function DragonBattleS8TowerFightRecordView:onEnter( )
	
end

function DragonBattleS8TowerFightRecordView:onExit( )
	
end

function DragonBattleS8TowerFightRecordView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS8TowerFightRecordView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS8TowerFightRecordView:onCloseButtonClick()
	self:call("closeSelf")
end

return DragonBattleS8TowerFightRecordView