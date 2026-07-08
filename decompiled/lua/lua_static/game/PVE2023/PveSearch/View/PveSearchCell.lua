---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 搜索视图Cell
---------------------------------------------------------------------------------------------
local PveSearchCell = class("PveSearchCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveSearchCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveSearchCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.ui.m_btnSelect:setSwallowsTouches(false)
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveSearchCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_selectNode:setVisible(self.m_info.parentView:checkSelectByIdx(self.m_idx+1))

    local spr = utils.getSafeSprite(info.icon,info.icon)
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_itemNode:addChild(spr)
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 点击领取按钮
---------------------------------------------------------------------------------------------
function PveSearchCell:onClickSelect()
    self.m_info.parentView:refreshSelect(self.m_idx+1)
    self.m_info.parentView:refreshView()
end
return PveSearchCell
