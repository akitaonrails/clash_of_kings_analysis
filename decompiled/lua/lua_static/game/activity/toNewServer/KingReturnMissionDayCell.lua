local KingReturnMissionDayCell = class("KingReturnMissionDayCell", cc.TableViewCell)

function KingReturnMissionDayCell:create(idx)
	local view = KingReturnMissionDayCell.new()
	Drequire("game.activity.toNewServer.KingReturnMissionDayCell_ui"):create(view, 0)
	return view
end

function KingReturnMissionDayCell:refreshCell(info, idx)
	self.m_info = info 
	self.m_idx = idx
	self.ui.m_dayLabel:setString(getLang(info.dialog))
	self.ui.m_closeBg:setVisible(false)

	self:cellTouched()
	self:setTips()
	-- if not self.touchLayer then
	-- 	self.touchLayer = cc.Layer:create()
	-- 	self:addChild(self.touchLayer,-1)
	-- 	local function touchHandle( eventType, x, y )
	-- 		if eventType == "began" then
	-- 			return self:onTouchBegan(x, y)
	--         elseif eventType == "moved" then  
	--             return self:onTouchMoved(x, y)  
	--         else  
	--             return self:onTouchEnded(x, y)  
	-- 		end
	-- 	end
	-- 	self.touchLayer:registerScriptTouchHandler(touchHandle)
	-- 	self.touchLayer:setTouchEnabled(true)
	-- 	self.touchLayer:setSwallowsTouches(false)
	-- end
end


function KingReturnMissionDayCell:cellTouched()
    if self.m_info.selectCb(self) then
		self.ui.m_selectSp:setVisible(false)
		self.ui.m_selectSp2:setVisible(true)
    else
        self.ui.m_selectSp:setVisible(true)
		self.ui.m_selectSp2:setVisible(false)
    end
end

function KingReturnMissionDayCell:getEnum()
	return self.m_info.dialog
end

-- function KingReturnMissionDayCell:onTouchBegan( x,y )
-- 	self.m_touchPoint = ccp(x,y)
-- 	return true
-- end

-- function KingReturnMissionDayCell:onTouchMoved( x,y )
	
-- end

-- function KingReturnMissionDayCell:onTouchEnded( x,y )
-- 	if math.abs(x-self.m_touchPoint.x) < 30 and math.abs(y-self.m_touchPoint.y) < 30 and isTouchInside(self.ui.m_selectSp, x ,y) then
-- 		self:onBtnClick()
-- 	end
-- end

function KingReturnMissionDayCell:onEnter( )
	registerScriptObserver(self, self.onRefreshTips, "return_cell_refresh_tip_count")
	registerScriptObserver(self, self.cellTouched, "KingReturnMissionDayCell:cellTouched")
	-- registerScriptObserver(self, self.onRefreshBtn, "kingReturnMissionDayCellTouched")
end

function KingReturnMissionDayCell:onExit( )
	unregisterScriptObserver(self, "return_cell_refresh_tip_count")
	unregisterScriptObserver(self, "KingReturnMissionDayCell:cellTouched")
	-- unregisterScriptObserver(self, "kingReturnMissionDayCellTouched")
end

-- function KingReturnMissionDayCell:onBtnClick(  )
-- 	local dict = CCDictionary:create()
-- 	dict:setObject(CCInteger:create(self.m_info.dialog), "clickedEnum")
-- 	CCSafeNotificationCenter:postNotification("kingReturnMissionDayCellTouched", dict)
-- end

function KingReturnMissionDayCell:onRefreshTips( ref )
	local tbl = dictToLuaTable(ref)
	if self.m_info.selectCb(self) then
		self.m_info.tipsNum = self.m_info.tipsNum - 1
		self:setTips()
	end
end

function KingReturnMissionDayCell:setTips(  )
	if self.m_info.tipsNum then -- 小红点tips显示
		if self.m_info.tipsNum > 0 then 
			self.ui.m_redDotNode:setVisible(true)
			self.ui.m_redDotLabel:setString(tostring(self.m_info.tipsNum))
		else
			self.ui.m_redDotNode:setVisible(false)
		end
	else
		self.ui.m_redDotNode:setVisible(false)
	end
end

-- function KingReturnMissionDayCell:onRefreshBtn( ref )
-- 	local tbl = dictToLuaTable(ref)
-- 	self.m_clickedEnum = tbl.clickedEnum
-- 	if self.m_clickedEnum == self.m_info.dialog then
-- 		self.ui.m_selectSp:setVisible(false)
-- 		self.ui.m_selectSp2:setVisible(true)
-- 	else
-- 		self.ui.m_selectSp:setVisible(true)
-- 		self.ui.m_selectSp2:setVisible(false)
-- 	end
-- end

return KingReturnMissionDayCell