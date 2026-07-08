local DragonBattleOBDownNode = class("DragonBattleOBDownNode", cc.Layer)

function DragonBattleOBDownNode:create()
    local node = DragonBattleOBDownNode.new()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    if CCCommonUtilsForLua:isIosAndroidPad() then
        Drequire("game.dragonBattle.DragonBattleOBDownNode_HD_ui"):create(node, 0)
    else
        Drequire("game.dragonBattle.DragonBattleOBDownNode_ui"):create(node, 0)
    end
    node:initNode()
    return node
end

function DragonBattleOBDownNode:ctor()
    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
end

function DragonBattleOBDownNode:initNode()
    self.ui.m_redCampRally:setString(getLang("140064"))
    self.ui.m_blueCampRally:setString(getLang("140063"))
    self.ui.m_battleReport:setString(getLang("140375"))

    self:setAnchorPoint(ccp(0, 0))
    if CCCommonUtilsForLua:isIosAndroidPad() then 
        self.ui.m_redNode:setScale(2.4) 
        self.ui.m_blueNode:setScale(2.4)
    end
end

function DragonBattleOBDownNode:updateBottomPos()
    local posY = 0
    if CCCommonUtilsForLua:call("checkBeIphoneX")  then
        posY = Cocos_iPhoneXBottomSpace
	end
    self.ui.m_bottomNode:setPositionY(posY)
end

function DragonBattleOBDownNode:onEnter()
    
end

function DragonBattleOBDownNode:onExit()

end

function DragonBattleOBDownNode:onClickRed()
    if self.redRallyNode then
        self.redRallyNode:removeFromParent()
        self.redRallyNode = nil
    else
        local function callback() 
            self.redRallyNode:removeFromParent()
            self.redRallyNode = nil 
        end
        self.redRallyNode = Drequire("game.dragonBattle.DragonBattleOBRallyNode"):create(self.redAID, callback)
        self.ui.m_redNode:addChild(self.redRallyNode)
    end
end

function DragonBattleOBDownNode:onClickBlue()
    if self.blueRallyNode then
        self.blueRallyNode:removeFromParent()
        self.blueRallyNode = nil
    else
        local function callback() 
            self.blueRallyNode:removeFromParent()
            self.blueRallyNode = nil 
        end
        self.blueRallyNode = Drequire("game.dragonBattle.DragonBattleOBRallyNode"):create(self.blueAID, callback)
        self.ui.m_blueNode:addChild(self.blueRallyNode)
    end
end

function DragonBattleOBDownNode:onClickReport()
    Dprint("onClickReport")
	local view = Drequire("game.dragonBattle.DragonOBReportView"):create()
	PopupViewController:addPopupInView(view)
end

return DragonBattleOBDownNode