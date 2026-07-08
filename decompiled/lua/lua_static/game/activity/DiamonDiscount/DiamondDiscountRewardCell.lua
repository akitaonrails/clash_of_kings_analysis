
DiamondDiscountRewardOwner = DiamondDiscountRewardOwner or {}
ccb["DiamondDiscountRewardOwner"] = DiamondDiscountRewardOwner

local DiamondDiscountRewardCell = class("DiamondDiscountRewardCell",
    function()
        return cc.Layer:create()
    end
)
DiamondDiscountRewardCell.__index = DiamondDiscountRewardCell

function DiamondDiscountRewardCell:create(idx)
    local ret = DiamondDiscountRewardCell.new()
    Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardCell_ui"):create(ret)
    ret.animationManager = ccb["DiamondDiscountRewardOwner"]["mAnimationManager"]
    return ret
end

 -- 5 = {
 --     1 = {
 --         "display"  = "21"
 --         "goods_id" = "203061
 --         "id"       = "307020
 --         "num"      = "1"
 --         "price"    = "10"
 --         "rate"     = "100"
 --     }
 --     2 = {
 --         "display"  = "22"
 --         "goods_id" = "203062
 --         "id"       = "307020
 --         "num"      = "1"
 --         "price"    = "10"
 --         "rate"     = "100"
 --     }
 --     3 = {
 --         "display"  = "23"
 --         "goods_id" = "203063
 --         "id"       = "307020
 --         "num"      = "1"
 --         "price"    = "10"
 --         "rate"     = "100"
 --     }
 --     4 = {
 --         "display"  = "24"
 --         "goods_id" = "203064
 --         "id"       = "307020
 --         "num"      = "1"
 --         "price"    = "10"
 --         "rate"     = "100"
 --     }
 -- }
function DiamondDiscountRewardCell:refreshCell(info , idx)
	-- dump(info,"DiamondDiscountRewardCell:refreshCell+++")
    self.animationManager:runAnimationsForSequenceNamed("loop")
    self.info = info
    for k=1, #info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        local picNode = self.ui["m_itemNode"..k]
        local numLabel = self.ui["m_itemNumLabel"..k]
        if rewardNode and picNode and numLabel then
            rewardNode:setVisible(true)
            picNode:removeAllChildren() 
            local itemData = { type = 0, itemId = info[k].goods_id, num=info[k].num }
            -- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
            LibaoCommonFunc.createItemInfoShow(itemData, picNode, 90, nil, numLabel, nil, true)
        end
        local receiveGlow = self.ui["m_receiveGlow"..k]
        local newIconNode = self.ui["m_newIconNode"..k]
        if newIconNode and receiveGlow then 
            newIconNode:removeAllChildren()      
            if info[k].new == "1" then 
                receiveGlow:setVisible(true)
                createGoodsNewIcon(newIconNode,0,0,0.7)
            else
                receiveGlow:setVisible(false) 
            end
        end
    end
    for k=#info+1, 4 do
        local rewardNode = self.ui["m_rewardNode"..k]
        if rewardNode then 
            rewardNode:setVisible(false)
        end
        local receiveGlow = self.ui["m_receiveGlow"..k]
        if receiveGlow then 
            receiveGlow:setVisible(false)
        end
        local newIconNode = self.ui["m_newIconNode"..k]
        if newIconNode then 
            newIconNode:setVisible(false)
        end
    end
end

function DiamondDiscountRewardCell:onEnter()

end

function DiamondDiscountRewardCell:onExit()

end


return DiamondDiscountRewardCell