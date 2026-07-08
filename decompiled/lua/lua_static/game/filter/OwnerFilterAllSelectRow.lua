local OwnerFilterRow = Drequire("game.filter.OwnerFilterRow")
local OwnerFilterAllSelectRow = class("OwnerFilterAllSelectRow", OwnerFilterRow)

function OwnerFilterAllSelectRow:create()
    local ret = OwnerFilterAllSelectRow.new()
    Drequire("game.filter.OwnerFilterRow_ui"):create(ret)
    return ret
end

function OwnerFilterAllSelectRow:refreshRow(column, select)
    self.m_select = select
    self.m_column = column
    self.ui.m_labelGemSite:setString(_lang("102145"))
    self:setSelect(true)
    self.ui.m_btnGemSite:setSwallowsTouches(false)
end

function OwnerFilterAllSelectRow:onClickBtnGemSite()
    self.m_select = not self.m_select
    self:setSelect(self.m_select)
    self.m_column:onClickAll(self.m_select)
end

function OwnerFilterAllSelectRow:setSelectWithData(select)
    self.m_select = select
    self:setSelect(self.m_select)
end

return OwnerFilterAllSelectRow