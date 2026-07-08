local TacticalDepUnLockAorView
--升级解锁界面

local TacticalDepUnLockAorView = class("TacticalDepUnLockAorView",function ( )
    return PopupBaseView:create()
end)

function TacticalDepUnLockAorView:create(itemId)
    local view = TacticalDepUnLockAorView.new()
    Drequire("game.TacticalDeploy.TacticalDepUnLockAorView_ui"):create(view)
    if view:initView(itemId) then
        return view
    end
end

function TacticalDepUnLockAorView:initView( itemId )
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    self.m_itemId = itemId
    self.lock = false
    self.ctl = TacticalDepController.getInstance()
    local name = self.ctl.TacticalActData[self.m_itemId].name
    self.ui.m_titleLabel:setString(getLang(name))
    self:setLimitInfo()
    return true
end


function TacticalDepUnLockAorView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function TacticalDepUnLockAorView:onTouchMoved(x,y)
    
end

function TacticalDepUnLockAorView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end 

function TacticalDepUnLockAorView:onClickBack( )
    self:call("closeSelf")
end

--升级要求
function TacticalDepUnLockAorView:setLimitInfo(  )        
    local unLockStr = self.ctl.TacticalActData[self.m_itemId].Unlock_conditions or ""
    local conditionTbl = string.split(unLockStr,"|")
    local costTbl = {}
    local unLockLevel = tonumber(self.ctl.TacticalActData[self.m_itemId].unlock_level)
    --主城等级限制
    --180039=城堡等级达到{0}级
    table.insert( costTbl, {type = 3, itemId = "180039" ,cost = unLockLevel,parent=self})
    for k,v in pairs(conditionTbl or {}) do
        local condiction = string.split(v,";")
        local itemId = tonumber(condiction[1])
        local cost = tonumber(condiction[2])
        local type = 0
        if itemId > 34 then
            type = 1
        end
        table.insert( costTbl, {type = type, itemId = itemId ,cost = cost,parent=self})
    end
    self.ui:setTableViewDataSource("m_limitTbl",costTbl)

    if self.lock == true then
        self.ui.m_learnBtn:setEnabled(false)
    end
end

--解锁
function TacticalDepUnLockAorView:onClickLearn()
    self.ctl:unLockAormation(self.m_itemId)
    self:onClickBack()
end

return TacticalDepUnLockAorView
