local armyUpgradeSelectCell_v2025 = class("armyUpgradeSelectCell_v2025", function()
    return cc.Layer:create()
end)

function armyUpgradeSelectCell_v2025:create(idx)
    local ret = armyUpgradeSelectCell_v2025.new()
    Drequire("game.armyUpgrade.armyUpgradeSelectCell_v2025_ui"):create(ret, 0)
    return ret
end

function armyUpgradeSelectCell_v2025:refreshCell(info, idx)
	self.m_nowArmyId = info.armyId
	local nowArmyInfo = GlobalData:call("getArmyInfoById", self.m_nowArmyId)
	local icon = nil;
    local star = ArmyController:call("getInstance"):call("getStarlvById",self.m_nowArmyId);
    icon = SoldierIconCell:call("create", nowArmyInfo:call("getHeadIcon"), 132,self.m_nowArmyId,false,0,false);
    if nil ~= icon then
    	self.ui.m_iconNode:removeAllChildren()
	    self.ui.m_iconNode:addChild(icon);
	end

    

	self.ui.m_nameLabel:setString(nowArmyInfo:call("getName"))
    self.ui.m_pLabelStart:setString(star)
	self.ui.m_numLabel:setString(CC_CMDITOA(tonumber(info.canTrainMaxNum)))

	local num = CCCommonUtilsForLua:call("getPropById", self.m_nowArmyId, "level")
    local pic1 = CCCommonUtilsForLua:call("getRomanSprite", tonumber(num))
    self.ui.m_levelNode:removeAllChildren()
    self.ui.m_levelNode:addChild(pic1)
end

function armyUpgradeSelectCell_v2025:onEnter(  )
    
end

function armyUpgradeSelectCell_v2025:onExit(  )
    
end

function armyUpgradeSelectCell_v2025:onReButtonClick(  )
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(self.m_nowArmyId), "m_nowArmyId")
    CCSafeNotificationCenter:call("postNotification", "ArmyUpgrade_select_back", dict)
end

return armyUpgradeSelectCell_v2025
