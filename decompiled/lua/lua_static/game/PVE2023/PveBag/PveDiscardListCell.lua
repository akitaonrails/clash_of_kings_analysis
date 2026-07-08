---------------------------------------------------------------------------------------------
local PveDiscardListCell = class("PveDiscardListCell", cc.TableViewCell)
local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveDiscardListCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBagCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.ui.m_selectBaseNode:setVisible(false)
    self.ui.m_btnSelect:setSwallowsTouches(false)
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveDiscardListCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_perText:setString("")
    if info.type ==  0 then
        local itemData = {
        type = 0,
        itemId = info.data.itemId,
        num = info.data.num > 0 and info.data.num or utils.getItemNum(info.data.itemId),
        txtBg = true
       }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_itemNode, 90, nil, self.ui.m_perText)
    elseif  info.type ==  5 then
        local equipData = info.data
        self.ui.m_itemNode:removeAllChildren()
        local icon = EquipUitls.createPveEquipIcon(equipData.configId, 90,equipData.useTimes)
        self.ui.m_itemNode:addChild(icon)
       
    end
end

return PveDiscardListCell
