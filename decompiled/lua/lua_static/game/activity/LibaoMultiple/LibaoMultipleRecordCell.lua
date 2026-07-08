

local LibaoMultipleRecordCell = class("LibaoMultipleRecordCell",   function ()
    return cc.TableViewCell:create()
 end)

 function LibaoMultipleRecordCell:create()
    local node = LibaoMultipleRecordCell.new()
    Drequire("game.activity.LibaoMultiple.LibaoMultipleRecordCell_ui"):create(node, 0)
    return node
end

function LibaoMultipleRecordCell:refreshCell(info, idx)
    local str = LuaController:call("getDollarString", info.dollar, info.product_id)
    self.ui.m_conditionLabel:setString( getLang("380115",str) ) --380115=档位：{0}
    if info.state == "1" then
        self.ui.m_yesSpr:setVisible(true)
        self.ui.m_noSpr:setVisible(false)
    else
        self.ui.m_noSpr:setVisible(false)
        self.ui.m_yesSpr:setVisible(false)
    end
end

return LibaoMultipleRecordCell