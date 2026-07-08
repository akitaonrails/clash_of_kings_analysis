-------------------------------------------- NewbeeCastlePopupCell Start --------------------------------------------
local NewbeeCastlePopupCell = class("NewbeeCastlePopupCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function NewbeeCastlePopupCell:create(idx)
    local ret = NewbeeCastlePopupCell.new()
    Drequire("game.activity.NewbeeCastle.NewbeeCastlePopupCell_ui"):create(ret)
    ret.ui.nodeccb:setPositionY(-10)
    registerTouchHandler(ret)
    ret:setTouchEnabled(true)
    ret:setSwallowsTouches(false)

    return ret
end

function NewbeeCastlePopupCell:refreshCell(info , idx)
    self.m_info = info
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconNode, 58, self.ui.m_nameLabel, self.ui.m_numLabel)


end

function NewbeeCastlePopupCell:onEnter()
end

function NewbeeCastlePopupCell:onExit()
end

function NewbeeCastlePopupCell:onTouchBegan(x, y)
    -- dump(" NewbeeCastlePopupCell:onTouchBegan ~~~~~ ")
    self.touchMoved = true
    if self.m_info.touchFunc
        and touchInside(self.m_info.parent, x, y) 
        and touchInside(self.ui.m_contentNode, x, y) 
        then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        self.touchItem = self.m_info
        local newPos = self:convertToNodeSpace(cc.p(x, y))
        self.m_info.touchFunc(true, self.touchItem, x, y)
        return true
    end

    return false
end

function NewbeeCastlePopupCell:onTouchMoved(x, y)
    -- dump(" NewbeeCastlePopupCell:onTouchMoved ~~~~~ ")
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchMoved = true
        self.m_info.touchFunc(false)
        self.touchItem = false
    end
end

function NewbeeCastlePopupCell:onTouchEnded(x, y)
    -- dump(" NewbeeCastlePopupCell:onTouchEnded ~~~~~ ")
    if self.touchMoved == false then
        if self.touchItem then
            self.m_info.touchFunc(false)
            self.touchItem = false
        end
    end
end



-------------------------------------------- NewbeeCastlePopupCell End --------------------------------------------

return NewbeeCastlePopupCell