local DuoBaoActivityRewardCell = class("DuoBaoActivityRewardCell",
    function()
        return cc.Layer:create()
    end
)
DuoBaoActivityRewardCell.__index = DuoBaoActivityRewardCell

function DuoBaoActivityRewardCell:create(idx)
    local ret = DuoBaoActivityRewardCell.new()
    Drequire("game.activity.DuoBaoActivity.DuoBaoActivityRewardCell_ui"):create(ret)
    return ret
end

   -- 1 = {
   --     "id"  = "212068"
   --     "num" = "5"
   -- }
   -- 2 = {
   --     "id"  = "200301"
   --     "num" = "25"
   -- }
   -- 3 = {
   --     "id"  = "200331"
   --     "num" = "25"
   -- }
   -- 4 = {
   --     "id"  = "200311"
   --     "num" = "25"
   -- }
function DuoBaoActivityRewardCell:refreshCell(info , idx)
	-- dump(info,"DuoBaoActivityRewardCell:refreshCell+++")
	if not info then 
		return
	end
    self.info = info
    for k=1, #info do 
        local rewardNode = self.ui["m_rewardNode"..k]
        local picNode = self.ui["m_itemNode"..k]
        local numLabel = self.ui["m_itemNumLabel"..k]
        if rewardNode and picNode and numLabel then
            rewardNode:setVisible(true)
            picNode:removeAllChildren() 
            local itemData = { type = 0, itemId = info[k].id, num=info[k].num }
            -- itemData, iconNode, iconSize, nameLabel, numLabel, nameWithNum, beTouch, touchParentNode
            LibaoCommonFunc.createItemInfoShow(itemData, picNode, 90, nil, numLabel, nil, true)

            for i = 1, 2 do
              local particle = ParticleController:call("createParticle", "DragonCristal_5_"..i)
              if particle then
                  particle:setStartColor(cc.c4f(1, 1, 0, 1))
                  picNode:addChild(particle)
              end
          end
        end
    end
    for k=#info+1, 4 do
        local rewardNode = self.ui["m_rewardNode"..k]
        if rewardNode then 
            rewardNode:setVisible(false)
        end
    end
end

function DuoBaoActivityRewardCell:onEnter()

end

function DuoBaoActivityRewardCell:onExit()

end


return DuoBaoActivityRewardCell