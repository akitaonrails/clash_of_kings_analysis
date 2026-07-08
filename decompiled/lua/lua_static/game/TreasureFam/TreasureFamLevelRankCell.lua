local TreasureFamLevelRankCell = class("TreasureFamLevelRankCell", function()
    return cc.Layer:create()
end)

local TreasureFamChangePageCmd = class("TreasureFamChangePageCmd", LuaCommandBase)
function TreasureFamChangePageCmd.create(page)
    MyPrint("TreasureFamChangePageCmd.create", page)
    local ret = TreasureFamChangePageCmd.new()
    ret:initWithName("get.treasureFam.mineArea.info")
    ret:putParam("page", CCInteger:create(page))
    return ret
end

function TreasureFamChangePageCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamChangePageCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    return true
end
----------
local GetTreasureMineInfoCmd = class("GetTreasureMineInfoCmd", LuaCommandBase)
function GetTreasureMineInfoCmd.create( mineId )
    MyPrint("GetTreasureMineInfoCmd.create", mineId)
    local ret = GetTreasureMineInfoCmd.new()
    ret:initWithName("get.treasureFam.mine.info")
    ret:putParam("mineID", CCInteger:create(mineId))
    return ret
end

function GetTreasureMineInfoCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureMineInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("set_treasure_mine_info", params)
    return true
end

-----
function TreasureFamLevelRankCell:create(idx)
    local ret = TreasureFamLevelRankCell.new()
    Drequire("game.TreasureFam.TreasureFamLevelRankCell_ui"):create(ret)
    if ret:initCell(idx) == false then
      return nil
    end
    return ret
end

function TreasureFamLevelRankCell:initCell( idx )
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then

		else
			return self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false) 
	return true
end

function TreasureFamLevelRankCell:refreshCell(info , idx)
	dump(info,"dsfsfdgghgdh")
	self.m_info = info	
	idx = idx+1
	self.m_speed = 0
	self.m_endTime = self.m_info.start/1000 + tonumber(CCCommonUtilsForLua:getPropById(self.m_info.mineItemId, "collection_time"))
    local yieldStr = CCCommonUtilsForLua:getPropById(self.m_info.mineItemId, "yield")
    local yieldVec = string.split(yieldStr, ";")
    self.m_yieldCount = #yieldVec
    if #yieldVec > 1 then
        self.m_speed = tonumber(yieldVec[2])
    end 
	self.ui.m_nameLabel:setString(self.m_info.name.." ".."#"..self.m_info.serverId)
	self.ui.m_numText:setString(idx)
	if idx == 1 then 
		self.ui.m_numspr1:setVisible(true)
		self.ui.m_numspr2:setVisible(false)
		self.ui.m_numspr3:setVisible(false)
		self.ui.m_numText:setVisible(false)
	elseif idx == 2 then
		self.ui.m_numspr1:setVisible(false)
		self.ui.m_numspr2:setVisible(true)
		self.ui.m_numspr3:setVisible(false)
		self.ui.m_numText:setVisible(false)
	elseif idx == 3 then 
		self.ui.m_numspr1:setVisible(false)
		self.ui.m_numspr2:setVisible(false)
		self.ui.m_numspr3:setVisible(true)
		self.ui.m_numText:setVisible(false)
	else
		self.ui.m_numspr1:setVisible(false)
		self.ui.m_numspr2:setVisible(false)
		self.ui.m_numspr3:setVisible(false)
		self.ui.m_numText:setVisible(true)
	end
end

function TreasureFamLevelRankCell:onEnter(  )
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:onEnterFrame(dt) end, 1, false)
end

function TreasureFamLevelRankCell:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function TreasureFamLevelRankCell:onEnterFrame(dt)
	local now = getTimeStamp() 
	-- local curCollecttion = math.floor((now - self.m_info.start/1000) * (self.m_speed/3600))
	self.ui.m_numLabel:setString(math.floor((now - self.m_info.start/1000) * (self.m_speed/3600)))
	if self.m_endTime-now > 0 then
		self.ui.m_timeLabel:setString(CC_SECTOA(self.m_endTime - now))
	end
end

function TreasureFamLevelRankCell:onTouchBegan( x,y )
	self.m_touchPoint = ccp(x,y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
		return true
	end
end
function TreasureFamLevelRankCell:onTouchEnded( x,y )
	if math.abs(self.m_touchPoint.y - y) < 20 and math.abs(self.m_touchPoint.x - x) < 20 and isTouchInside(self.ui.m_touchNode, x, y)  then
		local cmd = GetTreasureMineInfoCmd.create(self.m_info.mineId)
		cmd:send()
	end
end

return TreasureFamLevelRankCell