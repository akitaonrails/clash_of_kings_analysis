local superClass = require("game.LiBao.LuaGoldExchangeMoreListView")
local DiamondLibaoInfo = class("DiamondLibaoInfo",superClass)

function DiamondLibaoInfo:initView( itemData, isSmallType )
    superClass.initView(self,itemData, isSmallType)

    local preve_ui = {
        self.m_getLabel,
        self.m_newPriceLabel,
        self.m_oldPriceLabel,
        self.m_arrowSpr,
        self.m_soleOutSpr1,
        self.m_soleOutSpr,
    }

    for _,v in ipairs(preve_ui) do
        v:setVisible( false )
    end

    local diamondNode = self:getDiamondNode()
    if diamondNode and self.m_adaptCenterCp then
        self.m_diamondTxt:setString('x' .. (itemData.diamondPayCost or ''))
        self.m_adaptCenterCp:refreshLayout()
    end
end

function DiamondLibaoInfo:getDiamondNode(  )
    local diamondNode = self.m_diamondNode
    if not diamondNode then
        diamondNode = cc.Node:create()
        self.m_costBtn:addChild(diamondNode)
        local t_size = self.m_costBtn:getContentSize(  )
        diamondNode:setPosition( cc.p( 0, t_size.height/2 ))

        diamondSpr = utils.getSafeSprite( "diamond.png", "blankFrame.png" )
        diamondNode:addChild(diamondSpr)
        diamondSpr:setScale(0.55)

        diamondTxt = cc.LabelTTF:create('', "Helvetica", 24)
        diamondNode:addChild(diamondTxt)

        self.m_diamondSpr = diamondSpr
        self.m_diamondTxt = diamondTxt
        self.m_diamondNode = diamondNode

        local pClass = Drequire("utils.arrangeHorrizenCenter")
        self.m_adaptCenterCp = pClass.create(diamondNode,6,t_size.width,2)
    end
    return diamondNode
end

return DiamondLibaoInfo



