local NewWarBuildInfoTimeCell = class("NewWarBuildInfoTimeCell", function()
        return cc.Layer:create()
    end
)

NewWarBuildInfoTimeCell.__index = NewWarBuildInfoTimeCell


function NewWarBuildInfoTimeCell:create(idx)
	local cell = NewWarBuildInfoTimeCell.new()
	Drequire("game.NewKingdomWar.NewWarBuildInfoTimeCell_ui"):create(cell)
	if cell:initView(idx) == false then
      return nil
    end
	return cell 
end

function NewWarBuildInfoTimeCell:initView( idx )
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

function NewWarBuildInfoTimeCell:refreshCell( info, idx )
	self.m_idx = idx
	self.m_info = info 
	local tmp = string.split(self.m_info, "-")
	if #tmp == 2 then 
		self.ui.m_warTimeLabel:setString(getLang("110200", tmp[1], tmp[2]))
	end
end

function NewWarBuildInfoTimeCell:onTouchBegan( x,y )
	self.m_touchPoint = ccp(x,y)
	if isTouchInside(self.ui.m_timeTouchNode, x, y) then
		return true
	end
end

function NewWarBuildInfoTimeCell:onTouchEnded( x,y )
	if math.abs(self.m_touchPoint.y - y) < 30 and isTouchInside(self.ui.m_timeTouchNode, x, y) then
		local dict = CCDictionary:create()
		dict:setObject(CCInteger:create(self.m_idx), "selectIdx")
		CCSafeNotificationCenter:postNotification("new_war_time_select", dict)
	end
end

function NewWarBuildInfoTimeCell:updatePressStatus( params )
	local tbl = dictToLuaTable(params)
	if tbl.selectIdx then 
		if tonumber(tbl.selectIdx) == tonumber(self.m_idx) then 
			self.ui.m_timeBgScale:setVisible(false)
			self.ui.m_timeSelectScale:setVisible(true)
			self.ui.m_warTimeLabel:setColor(cc.c3b(222, 222, 222))
		else
			self.ui.m_timeBgScale:setVisible(true)
			self.ui.m_timeSelectScale:setVisible(false)
			self.ui.m_warTimeLabel:setColor(cc.c3b(151, 132, 97))
		end
	end
end

function NewWarBuildInfoTimeCell:onEnter()
	registerScriptObserver(self, self.updatePressStatus, "new_war_time_select")
end

function NewWarBuildInfoTimeCell:onExit()
	unregisterScriptObserver(self, "new_war_time_select")
end



return NewWarBuildInfoTimeCell