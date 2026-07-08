-- @Author:fenghaibin 
-- @Date: 2020-04-27
-- @Description: 幸运直购Cell
local LuckyDirectPurchaseCell = class("LuckyDirectPurchaseCell", cc.TableViewCell)

function LuckyDirectPurchaseCell:create()
    local view = LuckyDirectPurchaseCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"LuckyDirectPurchaseCell.ccbi",0,viewSize,true)
    return view
end

function LuckyDirectPurchaseCell:refreshCell(info, idx)
    self.ui.m_nodeIcon:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeIcon, 90, nil, self.ui.m_labelCount, nil, true)
end

return LuckyDirectPurchaseCell