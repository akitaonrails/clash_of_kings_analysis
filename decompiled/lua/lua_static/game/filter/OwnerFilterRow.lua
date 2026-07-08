local OwnerFilterRow = class("OwnerFilterRow",
    function()
        return cc.Layer:create()
    end
)
OwnerFilterRow.__index = OwnerFilterRow

function OwnerFilterRow:create()
    local ret = OwnerFilterRow.new()
    Drequire("game.filter.OwnerFilterRow_ui"):create(ret)
    return ret
end

function OwnerFilterRow:refreshRow(data, modelCtrl)
    self.m_modelCtrl = modelCtrl
	self.m_data = data
    self.ui.m_labelGemSite:setString(_lang(data.des_key))
    self:setSelect(data.select)
    self.ui.m_btnGemSite:setSwallowsTouches(false)
    if data.iconNode then
        self.ui.m_picNode:addChild(data.iconNode)
    end
end

function OwnerFilterRow:onClickBtnGemSite()
    self.m_data:setSelect(not self.m_data.select)
    self:setSelect(self.m_data.select)
end

function OwnerFilterRow:setSelect(select)
    self.ui.m_gemSelectSite:setVisible(select)
end

return OwnerFilterRow