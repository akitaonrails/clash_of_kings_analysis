---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔Cell
---------------------------------------------------------------------------------------------
local FuMoNewCell = class("FuMoNewCell", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function FuMoNewCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"FuMoNewCell.ccbi",0,viewSize,true,{})
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function FuMoNewCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self.ui.m_title:setString('')
    self.ui.m_content:setString(getLang(info.id, info.value))
end
return FuMoNewCell

