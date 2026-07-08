local SkyTreeTabCell = class("SkyTreeTabCell",
    function()
        return cc.Layer:create()
    end
)
SkyTreeTabCell.__index = SkyTreeTabCell

function SkyTreeTabCell:create(idx)
    local ret = SkyTreeTabCell.new()
    Drequire("game.WelfareIntegrate.SkyTree.SkyTreeTabCell_ui"):create(ret)
    ret:setUseTouchScale(true)
    ret:registerTouch()
    return ret
end

function SkyTreeTabCell:refreshCell(view, info , idx)
    self.m_view = view
    self.m_info = info
    self.m_idx = idx + 1
    local frame = CCLoadSprite:call("loadResource", info.icon)
    self.ui.m_tabIcon:setSpriteFrame(frame)
    self:setSelectState(info.isSelect)
    self.ui.m_tabLabel:setString(_lang(info.name))
end

function SkyTreeTabCell:setSelectState(selectState)
    self.ui.m_btnSelect:setVisible(selectState)
end

function SkyTreeTabCell:onClickBtn()
    self.m_info.isSelectTemp = not self.m_info.isSelectTemp
    local setState = self.m_view:setCurrentTree(self.m_idx, self.m_info.isSelectTemp)
    if setState then
        self:setSelectState(self.m_info.isSelectTemp)
    else
        self.m_info.isSelectTemp = not self.m_info.isSelectTemp
    end
end

function SkyTreeTabCell:registerTouch( ... )
    -- body
    local function touchHandle(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    
    self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:setSwallowsTouches(false)
end

function SkyTreeTabCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        local curView = PopupViewController:call("getCurrentPopupView")
        if not self.descNode then
            self.descNode = CommonItemDescNode:call("create", getLang(self.m_info.name), getLang(self.m_info.des), false)
            curView:addChild(self.descNode)
        end
        local size = self.descNode:getContentSize()
        local winSize = curView:getContentSize()
        local newPos = curView:convertToNodeSpace(cc.p(x, y))
        if newPos.x < size.width *0.5+10 then
            newPos.x = size.width *0.5+10
        elseif newPos.x > winSize.width - size.width *0.5-10 then
            newPos.x = winSize.width - size.width *0.5-10
        end
        newPos.y = newPos.y + size.height * 0.5
        self.descNode:setVisible(true)
        self.descNode:setPosition(newPos)
        return true
    end
    
    return false
end

function SkyTreeTabCell:onTouchMoved(x, y)
    if self.descNode then
       self.descNode:setVisible(false)
    end
end

function SkyTreeTabCell:onTouchEnded(x, y)
    if self.descNode then
        self.descNode:setVisible(false)
    end
    
end

return SkyTreeTabCell