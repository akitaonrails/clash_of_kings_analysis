local DragonBattleNewObDownNode = class("DragonBattleNewObDownNode", cc.Layer)

function DragonBattleNewObDownNode:create()
    local node = DragonBattleNewObDownNode.new()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    if CCCommonUtilsForLua:isIosAndroidPad() then
        Drequire("game.dragonBattle.DragonBattleOBDownNode_HD_ui"):create(node, 0)
    else
        Drequire("game.dragonBattle.DragonBattleOBDownNode_ui"):create(node, 0)
    end
    node:initNode()
    return node
end

function DragonBattleNewObDownNode:ctor()
    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
end

function DragonBattleNewObDownNode:initNode()
    self.ui.m_redCampRally:setString(getLang("140064"))
    self.ui.m_blueCampRally:setString(getLang("140063"))
    self.ui.m_battleReport:setString(getLang("140375"))

    self:setAnchorPoint(ccp(0, 0))
    if CCCommonUtilsForLua:isIosAndroidPad() then 
        self.ui.m_redNode:setScale(2.4) 
        self.ui.m_blueNode:setScale(2.4)
    end
end

function DragonBattleNewObDownNode:onEnter()
    
end

function DragonBattleNewObDownNode:onExit()

end

function DragonBattleNewObDownNode:onClickRed()
    if self.redRallyNode then
        self.redRallyNode:removeFromParent()
        self.redRallyNode = nil
    else
        local function callback() 
            self.redRallyNode:removeFromParent()
            self.redRallyNode = nil 
        end
        self.redRallyNode = Drequire("game.dragonBattle.newOb.view.DragonBattleNewObRallyNode"):create(self.redAID, callback)
        self.ui.m_redNode:addChild(self.redRallyNode)
    end
end

function DragonBattleNewObDownNode:onClickBlue()
    if self.blueRallyNode then
        self.blueRallyNode:removeFromParent()
        self.blueRallyNode = nil
    else
        local function callback() 
            self.blueRallyNode:removeFromParent()
            self.blueRallyNode = nil 
        end
        self.blueRallyNode = Drequire("game.dragonBattle.newOb.view.DragonBattleNewObRallyNode"):create(self.blueAID, callback)
        self.ui.m_blueNode:addChild(self.blueRallyNode)
    end
end

function DragonBattleNewObDownNode:onClickReport()
    Dprint("onClickReport")
	local view = Drequire("game.dragonBattle.newOb.view.DragonNewObReportView"):create()
	PopupViewController:addPopupInView(view)
end

return DragonBattleNewObDownNode