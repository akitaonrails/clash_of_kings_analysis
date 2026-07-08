local EquipmentGemBonusViewCell_New = class("EquipmentGemBonusViewCell_New",
    function()
        return cc.Layer:create()
    end
)
EquipmentGemBonusViewCell_New.__index = EquipmentGemBonusViewCell_New

function EquipmentGemBonusViewCell_New:create()
    local ret = EquipmentGemBonusViewCell_New.new()
	Drequire("game.equipment.gem.EquipmentGemBonusViewCell_New_ui"):create(ret)
	if ret:initView() then
		return ret
    end
    return nil
end

function EquipmentGemBonusViewCell_New:initView()
    
    return true
end

function EquipmentGemBonusViewCell_New:refreshCell(data, idx)
    self.m_data = data
    self.ui.m_lbEffectName:setPositionX(27)
    self.ui.m_lbEffectValue:setPositionX(500)
    if data.type == 1 then
        self.ui.m_nodeTitle:setVisible(true)
        self.ui.m_nodeContent:setVisible(false)
        self.ui.m_lbSuitName:setString(getLang("52660706", getLang(data.name)))
        local x = self.ui.m_lbSuitName:getPositionX()
        local size = self.ui.m_lbSuitName:getContentSize()
        self.ui.m_lbSuitNameNum:setPositionX(x + size.width/2 + 10)
        self.ui.m_lbSuitNameNum:setString(data.num)
        self.ui.m_spSuit:setSpriteFrame(CCLoadSprite:call("loadResource", data.texture..".png"))
        self.ui.m_spSuit:setPositionX(x - size.width/2 - 5)
    elseif data.type == 2 then
        self.ui.m_lbEffectName:setPositionX(17)
        self.ui.m_lbEffectValue:setPositionX(510)
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeContent:setVisible(true)
        self.ui.m_lbEffectName:setString(getLang("52660707", getLang(data.name), data.num))
        self.ui.m_lbEffectValue:setString("")
        if data.isOn then
            self.ui.m_lbEffectName:setColor(cc.c3b(246, 232, 154))
        else
            self.ui.m_lbEffectName:setColor(cc.c3b(255, 255, 255))
        end
    elseif data.type == 3 then
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeContent:setVisible(true)
        local desc = getLang(DataController.LuaEffectController:getEffectDescStr(data.effect))
        self.ui.m_lbEffectName:setString(desc)
        local value = DataController.LuaEffectController:getEffectFormatStr(data.effect, data.value)
        self.ui.m_lbEffectValue:setString(value)

        if data.isOn then
            self.ui.m_lbEffectName:setColor(cc.c3b(182, 158, 119))
            self.ui.m_lbEffectValue:setColor(cc.c3b(182, 158, 119))
        else
            self.ui.m_lbEffectName:setColor(cc.c3b(89, 89, 89))
            self.ui.m_lbEffectValue:setColor(cc.c3b(89, 89, 89))
        end
    else
        self.ui.m_nodeTitle:setVisible(false)
        self.ui.m_nodeContent:setVisible(true)
        self.ui.m_lbEffectName:setString(getLang(data.key))
        self.ui.m_lbEffectValue:setString("")
        self.ui.m_lbEffectName:setColor(cc.c3b(89, 89, 89))
        self.ui.m_lbEffectValue:setColor(cc.c3b(89, 89, 89))
    end
    if data.type ~= 1 then
        self.ui.m_bg:setVisible(data.index % 2 ~= 0)
    end
end

function EquipmentGemBonusViewCell_New:getCellHeight()
    if self.m_data.type == 1 then
        return 50
    end
    return 40
end

return EquipmentGemBonusViewCell_New
