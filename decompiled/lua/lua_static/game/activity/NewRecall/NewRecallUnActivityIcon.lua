-------------------------------------------- NewRecallUnActivityIcon Start --------------------------------------------
local NewRecallUnActivityIcon = class("NewRecallUnActivityIcon", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewRecallUnActivityIcon:create(idx)
    local ret = NewRecallUnActivityIcon.new()
    Drequire("game.activity.NewRecall.NewRecallUnActivityIcon_ui"):create(ret)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)
    return ret
end

function NewRecallUnActivityIcon:refreshCell(info , idx)
    self.m_info = info
    LibaoCommonFunc.createItemInfoShow(info.reward, self.ui.m_iconNode, 58, nil, self.ui.m_numLabel)
end

function NewRecallUnActivityIcon:onEnter()
end

function NewRecallUnActivityIcon:onExit()
end

function NewRecallUnActivityIcon:onTouchBegan(x, y)
    self.touchMoved = true
    if self.m_info.touchFunc
        and self:isVisible(true)
        and tonumber(self.m_info.reward.type) == 0 
        and touchInside(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_contentNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self.touchItem = self.m_info.reward
        local newPos = self:convertToNodeSpace(cc.p(x, y))
        self.m_info.touchFunc(true, self.touchItem, x, y)
        return true
    end

    return false
end

function NewRecallUnActivityIcon:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchMoved = true
        self.m_info.touchFunc(false)
        self.touchItem = false
    end
end

function NewRecallUnActivityIcon:onTouchEnded(x, y)
    if self.touchMoved == false then
        if self.touchItem then
            self.m_info.touchFunc(false)
            self.touchItem = false
        end
    end
end



-------------------------------------------- NewRecallUnActivityIcon End --------------------------------------------

return NewRecallUnActivityIcon