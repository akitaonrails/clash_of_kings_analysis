-- @Author:fenghaibin 
-- @Date: 2020-08-18
-- @Description: 超级福利抽奖node

local SuperBenefitsNode = class("SuperBenefitsView", cc.Layer)

function SuperBenefitsNode:ctor(ctl)
    self.ctl = ctl
    utils.getExtendClass( "Template_ui" ):create(self,"SuperBenefitsNode.ccbi",0,nil,true,nil)
end

function SuperBenefitsNode:refreshCell(rwdTbl)
    if table.isNilOrEmpty(rwdTbl) then
        return
    end

    self:doLighting(false)
    self:doSelected(self.ctl:isHadReceive(rwdTbl.id))

    local itemData = rwdTbl.data[1]
    local icon_node = CCNode:create()
    local iconSize = 90
    local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
    LibaoCommonFunc.createRewardItemInfo(itemData, icon_node, iconSize, nil, self.ui.m_pItemLabel, nil, true)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon_node)
    self.ui.m_xiyouNode:setVisible(false)
end

function SuperBenefitsNode:doLighting(is)
    self.ui.m_nodeLight:setVisible(is)
end

function SuperBenefitsNode:doSelected(is)
    self.ui.m_hasGotSign:setVisible(is)
    self.ui.m_hasGotSignBg:setVisible(is)
end

function SuperBenefitsNode:setCountLabel(count)
    self.m_count = count
    if count <= 1 then
        self.ui.m_countLabel:setVisible(false)
    else
        self.ui.m_countLabel:setVisible(true)
        self.ui.m_countLabel:setString("X"..count)
    end
end

return SuperBenefitsNode