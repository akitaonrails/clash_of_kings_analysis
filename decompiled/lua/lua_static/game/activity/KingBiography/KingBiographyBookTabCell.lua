--[[
    KingBiographyBookTabCell
    列王传 - 切换按钮 Cell
]]

local KingBiographyBookTabCell = class("KingBiographyBookTabCell", function()
    return cc.Layer:create()
end)

KingBiographyBookTabCell.__index = KingBiographyBookTabCell
function KingBiographyBookTabCell:create(idx)
    local ret = KingBiographyBookTabCell.new()
    Drequire("game.activity.KingBiography.KingBiographyBookTabCell_ui"):create(ret)
    if ret:initView() then
        return ret
    end
end

function KingBiographyBookTabCell:initView()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return true
end

function KingBiographyBookTabCell:refreshCell(info, idx)
    if nil == info or info.bookData == nil then 
        return
    end
    self.m_info = info.bookData
    self.m_parent = info.parent
    self.ui.m_name:setString(getLang(self.m_info.page_name))
end

function KingBiographyBookTabCell:onEnter()

end

function KingBiographyBookTabCell:onExit()
    
end

function KingBiographyBookTabCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if self.m_parent:isVisible() and touchInside(self.ui.m_touchNode, x, y) then
        return true
    end

    return false
end

function KingBiographyBookTabCell:onTouchMoved(x, y)

end

function KingBiographyBookTabCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if self.m_parent:isVisible() and touchInside(self.ui.m_touchNode, x, y) then
        -- 点击区域
        self:onClickTabBtn()
    end
end

function KingBiographyBookTabCell:onClickTabBtn()
    CCSafeNotificationCenter:postNotification("KingBiographyBookTabCell:onTabClicked", CCString:create(self.m_info.type)) 
end

return KingBiographyBookTabCell