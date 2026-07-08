--[[ 
    宝石图鉴顶部标签单元格
    @author: Awen
    @date: 2020-08-18
 ]]
local EquipmentGemBuffTabCell = class("EquipmentGemBuffTabCell", function() return cc.Layer:create() end)

function EquipmentGemBuffTabCell:create()
    local view = EquipmentGemBuffTabCell.new()
    Drequire("game.equipment.gem.EquipmentGemBuffTabCell_ui"):create(view)
    view:initView()
    return view
end

function EquipmentGemBuffTabCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function EquipmentGemBuffTabCell:refreshCell(info, idx)
    self.idx = idx + 1
    self.info = info
    -- 图标
    local icon = string.format("Roman_%d.png", self.idx)
    local frame = CCLoadSprite:call("getSF", icon)
    if frame then
        self.ui.m_sprIndex:setSpriteFrame(frame)
    end

    self.ui.m_sprLight:setVisible(info.parent.tabIndex == self.idx)
    self:refreshView()
end

function EquipmentGemBuffTabCell:refreshView()
    local point = require("game.equipment.gem.EquipmentGemController").getInstance():getQualityRedPoint(self.info.id)
    self.ui.m_sprRP:setVisible( point > 0 )
end

function EquipmentGemBuffTabCell:onEnter()
    registerScriptObserver(self, self.refreshView, "EquipmentGemBuffTabCell:refreshView")
end

function EquipmentGemBuffTabCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemBuffTabCell:refreshView")
end

function EquipmentGemBuffTabCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchX = x
        self.touchY = y
        return true
    end

    return false
end

function EquipmentGemBuffTabCell:onTouchMoved(x, y)
end

function EquipmentGemBuffTabCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_bg, x, y) then
        if ccpDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) < 10 then
            self.info.parent:selectTab(self.idx)
        end
    end
end

return EquipmentGemBuffTabCell