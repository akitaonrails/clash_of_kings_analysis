-------------------------------------------- HeroTowerCleanCell Start --------------------------------------------
local HeroTowerCleanCell = class("HeroTowerCleanCell", function()
    return cc.Layer:create()
end)

function HeroTowerCleanCell:create(idx)
    local ret = HeroTowerCleanCell.new()
    Drequire("game.hero.NewHeroClean.HeroTowerCleanCell_ui"):create(ret)
    return ret
end

function HeroTowerCleanCell:refreshCell(info , idx)
    -- dump(info.reward , "cjy HeroTowerCleanCell info")
    local rewardData = info.reward

    local cellId = info.id
    local nowCellTitle = getLang(CCCommonUtilsForLua:call("getPropById", tostring(cellId), "name"))
    self.ui.txt_title:setString(nowCellTitle)

    self.ui.m_iconNode1:setVisible(false)
    self.ui.m_iconNode2:setVisible(false)
    self.ui.m_iconNode3:setVisible(false)
    self.ui.m_iconNode4:setVisible(false)
    local cellNum = #rewardData
    if cellNum >= 1 then
        self.ui.m_iconNode1:setVisible(true)
    end
    if cellNum >= 2 then
        self.ui.m_iconNode2:setVisible(true)
    end
    if cellNum >= 3 then
        self.ui.m_iconNode3:setVisible(true)
    end
    if cellNum >= 4 then
        self.ui.m_iconNode4:setVisible(true)
    end

    self.ui.node_spr1:removeAllChildren()
    self.ui.node_spr2:removeAllChildren()
    self.ui.node_spr3:removeAllChildren()
    self.ui.node_spr4:removeAllChildren()
    
    for k,v in pairs(rewardData) do
        local itemId = v.value.itemId
        local sprNode = self.ui.node_spr1
        local textLabel = self.ui.txt_rewardNum1
        if k == 1 then
            sprNode = self.ui.node_spr1
            textLabel = self.ui.txt_rewardNum1
        elseif k == 2 then
            sprNode = self.ui.node_spr2
            textLabel = self.ui.txt_rewardNum2
        elseif k == 3 then
            sprNode = self.ui.node_spr3
            textLabel = self.ui.txt_rewardNum3
        elseif k == 4 then
            sprNode = self.ui.node_spr4
            textLabel = self.ui.txt_rewardNum4
        end
        if v.type and v.type == RewardTypeConfig.R_GOODS then
            CCCommonUtilsForLua:createGoodsIcon(tonumber(itemId),sprNode , CCSizeMake(80, 80))
        else
            ActivityController:call("getInstance"):call("createEquipIcon", sprNode, tostring(itemId), 80)
        end
        if v.value.rewardAdd and tonumber(v.value.rewardAdd) > 0 then
            textLabel:setString("x" .. v.value.rewardAdd)
        end

    end

end

function HeroTowerCleanCell:onEnter()
end

function HeroTowerCleanCell:onExit()
end

-------------------------------------------- HeroTowerCleanCell End --------------------------------------------

return HeroTowerCleanCell