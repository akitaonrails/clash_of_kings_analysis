local DragonWarmUpTimeCell = class("DragonWarmUpTimeCell",function ( )
    return cc.Layer:create()
end
)

function DragonWarmUpTimeCell:create()
    local cell = DragonWarmUpTimeCell.new()
    Drequire("game.dragonWarmUpBattle.DragonWarmUpTimeCell_ui"):create(cell)
    cell:initCell()
    return cell
end

function DragonWarmUpTimeCell:initCell()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(TouchEvent)
    self:setSwallowsTouches(false)
end

function DragonWarmUpTimeCell:refreshCell(info,idx)
    -- dump(info,"hxq info ")
    
    local beginTime = (tonumber(info.beginTime )or 0)/1000 --m_time1
    local endTime = (tonumber(info.endTime) or 0)/1000 --m_time2
    self.index = tonumber(info.index) or -1
    self.parView = info.parent
    self.num = info.num
    self.state = (info.state and info.state == "1")
    self.selected = info.selected
    self.applyState = info.applyState
    self.ui.m_signNode:setVisible(self.state)
    self.ui.m_selectNode:setVisible(self.selected)    
    self.ui.m_txt4:setString(self.index+1)
    self.ui.m_txt3:setString(getLang("140168",tostring(self.index+1)))
    self.ui.m_txt1:setString(getLang("140016"))
    self.ui.m_txt2:setString(getLang("140017",self.num))

    local time1 = CCCommonUtilsForLua:call("timeStampToUTCDate", tonumber(beginTime))
	local time2 = CCCommonUtilsForLua:call("timeStampToUTCDate", tonumber(endTime))
	self.ui.m_time1:setString(time1)
	self.ui.m_time2:setString(time2)
end

function DragonWarmUpTimeCell:onTouchBegan(x, y)
    if self.applyState then
        return false
    end
	self.touchPoint = ccp(x, y)
	if isTouchInside(self.ui.m_clickNode, x, y) then return true end

	return false
end

function DragonWarmUpTimeCell:onTouchMoved(x,y)

end

function DragonWarmUpTimeCell:onTouchEnded(x, y)
    if (ccpDistance(self.touchPoint, ccp(x, y)) > 30) then return end
    self.selected = not self.selected
	self.parView:clickSelect(self.index,self.selected)
end


return DragonWarmUpTimeCell