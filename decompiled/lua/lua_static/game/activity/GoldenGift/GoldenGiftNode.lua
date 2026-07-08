-- @Author:fenghaibin 
-- @Date: 2021-05-26
-- @Description: 金币献宝活动 node

local GoldenGiftNode = class("SuperBenefitsView", cc.Layer)

function GoldenGiftNode:ctor(ctl)
    self.ctl = ctl
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenGiftNode.ccbi",0,nil,true,nil)
    self:initCell()
end

function GoldenGiftNode:initCell()
    self:initParticle()
end

function GoldenGiftNode:refreshCell(rwdTbl)
    if table.isNilOrEmpty(rwdTbl) then
        return
    end
    self.ui.m_rwdBg1:setVisible(false)
    self.ui.m_rwdBg2:setVisible(false)
    self.ui.m_iconSpr:setVisible(false)

    self:doLighting(false)
    self:doSelected(self.ctl:isHadReceive(rwdTbl.id))

    local itemData = rwdTbl.data[1]
    local icon_node = CCNode:create()
    local iconSize = 90
    itemData.isBling = false
    LibaoCommonFunc.createRewardItemInfo(itemData, icon_node, iconSize, nil, self.ui.m_pItemLabel, nil, true)
    icon_node:getChildByTag(GOODS_BG_TAG):setRotation(45)
    local rareIdx = self.ctl:isRwdRare(rwdTbl.id)
    if not string.isNilOrEmpty(rareIdx) then
        self.ui.m_iconSpr:setVisible(true)
        self.ui.m_rwdBg1:setVisible(rareIdx == '0')
        self.ui.m_rwdBg2:setVisible(rareIdx ~= '0')
        icon_node:getChildByTag(GOODS_BG_TAG):setVisible(false) 
    end
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(icon_node)
end

function GoldenGiftNode:doLighting(is)
    self.ui.m_nodeLight:setVisible(is)
end

function GoldenGiftNode:doSelected(is)
    self.ui.m_hasGotNode:setVisible(is)
end

function GoldenGiftNode:setCountLabel(count)
    self.m_count = count
    if count <= 1 then
        self.ui.m_countLabel:setVisible(false)
    else
        self.ui.m_countLabel:setVisible(true)
        self.ui.m_countLabel:setString("X"..count)
    end
end

function GoldenGiftNode:initParticle( )
    self.ui.m_iconSpr:removeAllChildren()
    for i = 0, 1 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        particle:setScale(2)
        self.ui.m_iconSpr:addChild(particle)
        particle:setContentSize(cc.size(9999, 9999))
    end
end

return GoldenGiftNode