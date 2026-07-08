--阵法属性总览
local TacticalDepTotalPreView = class("TacticalDepTotalPreView",function ( )
    return PopupBaseView:create()
end)


function TacticalDepTotalPreView:create(itemId)
    local view = TacticalDepTotalPreView.new()
    Drequire("game.TacticalDeploy.TacticalDepTotalPreView_ui"):create(view)
    if view:initView(itemId) then
        return view
    end
end

function TacticalDepTotalPreView:initView(itemId)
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
    self.ctl = TacticalDepController.getInstance()
    self.m_itemId = itemId
    local name = self.ctl.TacticalActData[self.m_itemId].name
    self.ui.m_Title:setString(getLang(name))
    self:setPropInfo()
    return true
end


function TacticalDepTotalPreView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function TacticalDepTotalPreView:onTouchMoved(x,y)
    
end

function TacticalDepTotalPreView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end 

function TacticalDepTotalPreView:onClickBack( )
    self:call("closeSelf")
end

function TacticalDepTotalPreView:setPropInfo(  )            
    self.TblData = {}
    local XMLData = CCCommonUtilsForLua:getGroupByKey("Aormation_Arms_Dialog")    
    for k,v in pairs(XMLData or {}) do
        if v.aormationid and v.aormationid == self.m_itemId then
            table.insert(self.TblData,v)
        end
    end
    table.sort( self.TblData, function(a,b) return tonumber(a.index) < tonumber(b.index) end )    
    self.ui:setTableViewDataSource("m_propTbl",self.TblData)
end

function TacticalDepTotalPreView:cellSizeForTable( tab,idx )
    local wid = 580
    local hei = 35
    local type = self.TblData[idx+1].dialog_type
    if type == "1" then
        hei = 50
    elseif type == "2" then
        hei = 45
    elseif type == "3" then
        hei = 40
    elseif type == "5" then
        hei = 60
    end
    return wid,hei
end

return TacticalDepTotalPreView
