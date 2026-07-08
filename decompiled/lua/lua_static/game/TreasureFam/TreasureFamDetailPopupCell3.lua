local TreasureFamDetailPopupCell3 = class("TreasureFamDetailPopupCell3", function()
    return cc.Layer:create()
end)


function TreasureFamDetailPopupCell3:create(idx)
    local ret = TreasureFamDetailPopupCell3.new()
    Drequire("game.TreasureFam.TreasureFamDetailPopupCell3_ui"):create(ret)
    return ret
end

function TreasureFamDetailPopupCell3:refreshCell(info , idx)
    CCLoadSprite:call('doResourceByCommonIndex', 204, true)
	self.m_idx = idx
    self.m_info = info

    self.ui.m_armyIconNode:removeAllChildren()
    local pic = CCCommonUtilsForLua:getPropById(self.m_info.armyId, "icon").."_small.png"
    local star = tonumber(self.m_info.star) or 0
    local icon = SoldierIconCell:call("create", pic, 110, self.m_info.armyId, true, star)
    if nil ~= icon then
        self.ui.m_armyIconNode:addChild(icon)
    end    
    -- local spr = CCLoadSprite:call("createSprite", pic)
    -- spr:setScaleX(0.5)
    -- spr:setScaleY(0.5)    
    -- self.ui.m_armyIconNode:addChild(spr)
    local name = CCCommonUtilsForLua:getPropById(self.m_info.armyId, "name") --.."_"..CivilizationController:getCivilizationType()
    self.ui.m_armyNameLabel:setString(getLang(name))

    self.ui.m_armyNumLabel:setString(self.m_info.count)
    local num = CCCommonUtilsForLua:getPropById(self.m_info.armyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode:removeAllChildren()
    self.ui.m_levelNode:addChild(pic1)
    -- if tonumber(self.m_info.star) and tonumber(self.m_info.star) > 0 then
    --     local pic2 = CCLoadSprite:call("createSprite", "soldier_star_lv.png")
    --     local labelBm = cc.LabelBMFont:create(self.m_info.star, "pve_fnt_title.fnt")
    --     if (labelBm) then
    --         labelBm:setScale(0.4)
    --         -- labelBm:call("setFontSize", 8)
    --         -- tolua.cast(labelBm, "cc.Node"):setPosition(pic2:getPosition())
    --         self.ui.m_starNode:removeAllChildren()
    --         self.ui.m_starNode:addChild(pic2)
    --         self.ui.m_starNode:addChild(tolua.cast(labelBm, "cc.Node"),2)

    --     end
    -- end
end

function TreasureFamDetailPopupCell3:onEnter(  )
end

function TreasureFamDetailPopupCell3:onExit( )
end

function TreasureFamDetailPopupCell3:onEnterFrame()

end

return TreasureFamDetailPopupCell3