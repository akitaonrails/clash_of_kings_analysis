
---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包装备Cell视图类
---------------------------------------------------------------------------------------------
local PveEquipmentBagSelectCell = class("PveEquipmentBagSelectCell", cc.TableViewCell)
local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentBagSelectCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBagSelectCell.ccbi",0,nil,true,{
        'onBtnSelectColor'
    })
    self.ui.m_btnSelect:setSwallowsTouches(false)
    self.query = PveEquipmentMgr.getInstance():getEquipQuery()
    self.command = PveEquipmentMgr.getInstance():getEquipCommod()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveEquipmentBagSelectCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_rootNode:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(cc.size(146, 35))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_rootNode:addChild(scrollView)
    local label,width = self.query:getSelectTxtByColor(idx, self.ui.m_txt)
    self.ui.m_txt:setVisible(false)
    scrollView:addChild(label)
    scrollView:setContentSize(cc.size(width, 35))
end
---------------------------------------------------------------------------------------------
-- setData -- 设置函数
---------------------------------------------------------------------------------------------
function PveEquipmentBagSelectCell:setData()
end
---------------------------------------------------------------------------------------------
-- onBtnSelectColor -- 选中按钮点击
---------------------------------------------------------------------------------------------
function PveEquipmentBagSelectCell:onBtnSelectColor()
    self.command:reqSelectDeleteColor(self.m_idx)
end
return PveEquipmentBagSelectCell
