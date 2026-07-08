----显示armyType各等级属性加成
local TacticalDepPreView = class("TacticalDepPreView")
local TacticalDepPreView = class("TacticalDepPreView",function ( )
    return PopupBaseView:create()
end)

function TacticalDepPreView:create(itemId,armyType,level)
    local view = TacticalDepPreView.new()
    Drequire("game.TacticalDeploy.TacticalDepPreView_ui"):create(view)
    if view:initView(itemId,armyType,level) then
        return view
    end
end

function TacticalDepPreView:initView( itemId, armyType,level)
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
    local name
    if nil ~= armyType then
        self.m_armyType = armyType
        local key = self.m_itemId.."_"..tostring(self.m_armyType).."_"..level
        local info = self.ctl.TacticalPropInfo[key]
        name = info.science_name
    else
       return false
    end
    
    self.ui.m_Title:setString(getLang(name))
    self:setPropInfo()
    return true
end


function TacticalDepPreView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function TacticalDepPreView:onTouchMoved(x,y)
    
end

function TacticalDepPreView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end 

function TacticalDepPreView:onClickBack( )
    self:call("closeSelf")
end

function TacticalDepPreView:setPropInfo(  )        
    local propDat = self.ctl.TacticalPropInfo
    local TblData = {}  
    local base_key = self.m_itemId.."_"..self.m_armyType.."_"
    local max_level = tonumber(propDat[base_key.."1"].max_level)
    for i=0, max_level do
        local key = base_key..i
        local data = propDat[key]
        local effect_name = propDat[key].effect_name or ""
        local effect_value = propDat[key].effect_value or ""
        local eff_description = propDat[key].description or ""
        local color = propDat[key].color or ""
        TblData[#TblData + 1] = {data = data,title = 2, type=2} 
        if effect_value ~= "" and effect_name ~= "" then
            local Names = string.split(effect_name,"|")
            local Values = string.split(effect_value,"|")
            local colors = string.split(color,"|")
            local desc = string.split(eff_description,"|")                
            for i=1,#Names do
                TblData[#TblData + 1] = {data = data,effect_name=Names[i],effect_value=Values[i],color = colors[i],desc = desc[i],type=3}
            end
        end
    end
    self.ui:setTableViewDataSource("m_propTbl",TblData)
end

function TacticalDepPreView:cellSizeForTable( tab,idx )
    return 580,35
end

return TacticalDepPreView
