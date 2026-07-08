local TreasureFamLevelRankView = class("TreasureFamLevelRankView", function() return PopupBaseView:call("create") end)
TreasureFamLevelRankView.__index = TreasureFamLevelRankView

local TreasureFamLevelRankCmd = class("TreasureFamLevelRankCmd", LuaCommandBase)
function TreasureFamLevelRankCmd.create(  )
	MyPrint("TreasureFamLevelRankCmd.create")
    local ret = TreasureFamLevelRankCmd.new()
    ret:initWithName("get.treasureFam.mine.rich")
    return ret
end

function TreasureFamLevelRankCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    dump(dictToLuaTable(params), "TreasureFamLevelRankCmd:handleReceive~~~~")
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasurefam_level_rank", params)
    return true
end

-------

function TreasureFamLevelRankView:create(level)
    local view = TreasureFamLevelRankView.new()
    Drequire("game.TreasureFam.TreasureFamLevelRankView_ui"):create(view, 0)
	if view:initView(level) == false then
		return nil
	end
  	return view
end


function TreasureFamLevelRankView:initView(level )
	self.m_level = level
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y) 
		else  
			return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	local cmd = TreasureFamLevelRankCmd.create()
	cmd:send()
	
end

function TreasureFamLevelRankView:refreshView()
	
end

function TreasureFamLevelRankView:getCallback( params )
	local tbl = dictToLuaTable(params)
	if tbl.richRankArray then 
		for i=1,#tbl.richRankArray do
			tbl.richRankArray[i].mineItemId = TreasureFamManager:getMineIdByIndexAndLevel( tonumber(tbl.richRankArray[i].mineId), tonumber(self.m_level))
		end
		self.ui:setTableViewDataSource("m_rankList", tbl.richRankArray)
	end
end

function TreasureFamLevelRankView:getGotoCallback( params )
	self:call("closeSelf")
end

function TreasureFamLevelRankView:onEnter(  )
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 10, false)
	registerScriptObserver(self, self.getCallback, "treasurefam_level_rank")
	registerScriptObserver(self, self.getGotoCallback, "treasure_fam_main_refresh")
	registerScriptObserver(self, self.getGotoCallback, "set_treasure_mine_info")
end

function TreasureFamLevelRankView:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	unregisterScriptObserver(self, "treasurefam_level_rank")
	unregisterScriptObserver(self, "treasure_fam_main_refresh")
	unregisterScriptObserver(self, "set_treasure_mine_info")
end

function TreasureFamLevelRankView:onEnterFrame( dt )
	local cmd = TreasureFamLevelRankCmd.create()
	cmd:send()
end

function TreasureFamLevelRankView:onTouchBegan( x,y )
	return true
end

function TreasureFamLevelRankView:onTouchEnded( x,y )
	
end

function TreasureFamLevelRankView:onCloseButtonClick(  )
	self:call("closeSelf")
end

return TreasureFamLevelRankView