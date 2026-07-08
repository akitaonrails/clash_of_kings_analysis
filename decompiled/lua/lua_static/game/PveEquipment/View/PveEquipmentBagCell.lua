---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包装备Cell视图类
---------------------------------------------------------------------------------------------
local PveEquipmentBagCell = class("PveEquipmentBagCell", cc.TableViewCell)
local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentBagCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBagCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.ui.m_btnSelect:setSwallowsTouches(false)
    self.m_equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEquipmentBagCell:refreshCell(info, idx)
    self:setVisible(info.equipData ~= 0)
    if info.equipData == 0 then
        return
    end
    self.m_info = info
    self.m_idx = idx
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_btnSelect:setEnabled(true)
    if info.equipData == -1 then
        self.ui.m_selectBaseNode:setVisible(false)
        self.ui.m_selectSpr:setVisible(false)
        self.ui.m_btnSelect:setEnabled(false)
        return
    end
    self.m_parentIns = info.parentIns
    self.m_equipData = info.equipData
    self.m_wearing = self.m_equipQuery:checkEquipWearingByUuid(info.equipData.uuid)
    self:setData(info.equipData)
   
end
---------------------------------------------------------------------------------------------
-- setData -- 设置函数
---------------------------------------------------------------------------------------------
function PveEquipmentBagCell:setData()
    local equipData = self.m_equipData
    self.ui.m_selectBaseNode:setVisible(not self.m_parentIns:checkInNormalMode())
    local icon = EquipUitls.createPveEquipIcon(equipData.configId, 90,equipData.useTimes)
    self.ui.m_itemNode:addChild(icon)
    self.ui.m_selectSpr:setVisible(self.m_parentIns:checkInSelect(equipData))
    
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 选中按钮点击
---------------------------------------------------------------------------------------------
function PveEquipmentBagCell:onClickSelect()
    if self.m_parentIns:checkInNormalMode() then
        local curPos = self:convertToWorldSpace(cc.p(0,0))
        if self.m_wearing then
            local param = {
                inEquipType = self.m_equipData._xmlData.type
            }
            self.m_parentIns:addInfoLayer(param, curPos)
        else
            self.m_parentIns:addInfoLayer(self.m_equipData, curPos)
        end
    else
        self.m_parentIns:addDiscardSelect(self.m_equipData)
        self:setData()
    end
end
return PveEquipmentBagCell
