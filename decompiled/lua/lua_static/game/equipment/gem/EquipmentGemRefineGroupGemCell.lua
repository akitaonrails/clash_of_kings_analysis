--[[ 
    装备宝石：选取精炼组宝石单元格
    @author: Awen
    @date: 2021-03-24
 ]]
local EquipmentGemRefineGroupGemCell = class("EquipmentGemRefineGroupGemCell", function() return cc.Layer:create() end)

function EquipmentGemRefineGroupGemCell:create()
    local view = EquipmentGemRefineGroupGemCell.new()
    Drequire("game.equipment.gem.EquipmentGemRefineGroupGemCell_ui"):create(view)
    view:initView()
    return view
end

function EquipmentGemRefineGroupGemCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function EquipmentGemRefineGroupGemCell:refreshCell(info, idx)
    self.data = info
    local itemData = {
        type = RewardTypeConfig.R_EQUIPMENT_GEM,
        value = {id = info.id}
    }
    LibaoCommonFunc.createRewardItemInfo(itemData, self.ui.m_nodeIcon, 80, nil, nil, nil, true)
    self.ui.m_sprSel:setVisible(false)

    CCCommonUtilsForLua:call("createGoodsIcon", 36007478, self.ui.m_nodeGoods, CCSizeMake(25, 25))
    if info.consume then
        self.ui.m_labelGoods:setString(info.consume)

        if isFunOpenByKey("gem_refine_effect") then
            local base = atoi(info.consume)
            local effect = math.floor((base + info.effect6323) * (1 - info.effect6324 / 100))
            if effect < base then
                local x = self.ui.m_labelGoods:getPositionX() - 5
                local width = self.ui.m_labelGoods:getContentSize().width + 10
                self.ui.m_layerLine:setPositionX(x)
                self.ui.m_layerLine:setContentSize(cc.size(width, 3))
    
                self.ui.m_labelGoods2:setString(effect)
            else
                self.ui.m_layerLine:setContentSize(cc.size(0, 3))
                self.ui.m_labelGoods2:setString("")
            end
        end
    end
end

function EquipmentGemRefineGroupGemCell:refresh(data)
    if data then
        local gemId = tolua.cast(data, "CCString"):getCString()
        self.ui.m_sprSel:setVisible(self.data.id == gemId)
    end
end

function EquipmentGemRefineGroupGemCell:onEnter()
    registerScriptObserver(self, self.refresh, "EquipmentGemRefineGroupGemCell:setGem")
end

function EquipmentGemRefineGroupGemCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineGroupGemCell:setGem")
end

function EquipmentGemRefineGroupGemCell:onTouchBegan(x, y)
    return isTouchInsideVis(self.ui.m_sprBg, x, y) and isTouchInside(self.data.view.ui.m_tableView, x, y)
end
function EquipmentGemRefineGroupGemCell:onTouchMoved(x, y)

end
function EquipmentGemRefineGroupGemCell:onTouchEnded(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) and isTouchInside(self.data.view.ui.m_tableView, x, y) then
        self.data.view:setGem(self.data.id, self.data.rate, self.data.consume)
        CCSafeNotificationCenter:postNotification("EquipmentGemRefineGroupGemCell:setGem", CCString:create(self.data.id))
    end
end

return EquipmentGemRefineGroupGemCell