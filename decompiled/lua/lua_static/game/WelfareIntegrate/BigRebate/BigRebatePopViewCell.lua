-- @Author:fenghaibin 
-- @Date: 2020-12-24
-- @Description: 钜惠返利 弹窗cell

local BigRebatePopViewCell = class("BigRebatePopViewCell", cc.TableViewCell)

function BigRebatePopViewCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"BigRebatePopViewCell.ccbi",0,nil,true)
end

function BigRebatePopViewCell:refreshCell( info, idx )
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 60, 
    self.ui.m_nameLabel, self.ui.m_numLabel, nil, true)
end

return BigRebatePopViewCell