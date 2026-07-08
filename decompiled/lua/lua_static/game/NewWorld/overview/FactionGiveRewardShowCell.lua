-- @Description: 纷争战场 封赏页面展示cell
local FactionGiveRewardShowCell = class("FactionGiveRewardShowCell", function()
    return cc.Layer:create()
end)

function FactionGiveRewardShowCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"FactionGiveRewardShowCell.ccbi",0,nil,true,{
    })
end

function FactionGiveRewardShowCell:refreshCell(info , idx)
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 62, self.ui.m_nameLabel, self.ui.m_numLabel, nil, true)
end

return FactionGiveRewardShowCell