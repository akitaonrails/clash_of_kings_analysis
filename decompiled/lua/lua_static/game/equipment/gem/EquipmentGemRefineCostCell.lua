--[[ 
    装备宝石：精炼选择消耗宝石单元格
    2022.1.10   Awen
 ]]
local EquipmentGemRefineCostCell = class("EquipmentGemRefineCostCell", cc.TableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineCostCell:create(data)
    local ret = EquipmentGemRefineCostCell.new()
    Drequire("game.equipment.gem.EquipmentGemRefineCostCell_ui"):create(ret)
    ret:initView(data)
    return ret
end

function EquipmentGemRefineCostCell:initView(data)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_layerRoot:setTouchEnabled(true)
    self.ui.m_layerRoot:registerScriptTouchHandler(onTouch)
    self.ui.m_layerRoot:setSwallowsTouches(false)

    self:setData(data)
end

function EquipmentGemRefineCostCell:setData(data)
    self.data = data
    EquipmentGemController:addGemIcon(data, self.ui.m_nodeIcon, nil, self.ui.m_labelLevel)
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(data.color))
    local bg = CCLoadSprite:call("createSprite", bgPath)
    CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 78, true)
    self.ui.m_nodeIcon:addChild(bg, -1)

    self.ui.m_sprSel:setVisible(self.data.extra and self.data.extra.isSelect > 0)
end

function EquipmentGemRefineCostCell:setSelect(dict)
    local data = dictToLuaTable(dict)
    if data then
        if data.uuid == self.data.uuid then
            self.ui.m_sprSel:setVisible(self.data.extra.isSelect > 0)
        else
            self.data.extra.isSelect = 0
            self.ui.m_sprSel:setVisible(false)
        end
    end
end

function EquipmentGemRefineCostCell:onEnter()
    registerScriptObserver(self, self.setSelect, "EquipmentGemRefineCostCell:setSelect")
end

function EquipmentGemRefineCostCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineCostCell:setSelect")
end

function EquipmentGemRefineCostCell:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return isTouchInsideVis(self.ui.m_layerRoot, x, y)
end

function EquipmentGemRefineCostCell:onTouchMoved(x, y)
end

function EquipmentGemRefineCostCell:onTouchEnded(x, y)
    if type(x) ~= "number" then
        return
    end

    if isTouchInsideVis(self.ui.m_layerRoot, self.touchX, self.touchY) and isTouchInsideVis(self.ui.m_layerRoot, x, y) then
        if self.data.extra.isSelect == 0 then
            self.data.extra.isSelect = self.data.extra.index
        else
            self.data.extra.isSelect = 0
        end

        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self.data.extra.isSelect), "op")
        dict:setObject(CCString:create(self.data.uuid), "uuid")
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineCostCell:setSelect", dict)
    end
end

return EquipmentGemRefineCostCell