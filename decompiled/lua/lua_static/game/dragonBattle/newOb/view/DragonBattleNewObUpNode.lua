local DragonBattleNewObUpNode = class("DragonBattleNewObUpNode", cc.Layer)

function DragonBattleNewObUpNode:create()
    local node = DragonBattleNewObUpNode.new()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
    Drequire("game.dragonBattle.DragonBattleOBUpNode_ui"):create(node, 0)
    node:initNode()
    return node
end

function DragonBattleNewObUpNode:ctor()
    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
end

function DragonBattleNewObUpNode:initNode()
    self.ctl = require("game.dragonBattle.newOb.DragonBattleOBController").getInstance()
    self.ctl:requestOBData()

    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(ccp(0, 1))
    self:ignoreAnchorPointForPosition(false)
    self:setPositionY(winSize.height)

    if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.4) end

    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("WCS4_icon_enter_big.png")
        if frame then self.ui.m_logoIcon:setSpriteFrame(frame) end
    end
end

function DragonBattleNewObUpNode:updateNode()
    self:updateMember()
    self:updateName()
    self:updateScore()
    self:updateTrans()
    self:updateBuild()
    self:updateMass()
end

function DragonBattleNewObUpNode:updateName()
    local redCampName = self.ctl:getCampName(self.redAID)
    local blueCampName = self.ctl:getCampName(self.blueAID)
    self.ui.m_redName:setString(redCampName)
    self.ui.m_blueName:setString(blueCampName)
end

function DragonBattleNewObUpNode:updateMember()
    local redNum = self.ctl:getCampNum(self.redAID)
    local blueNum = self.ctl:getCampNum(self.blueAID)
    self.ui.m_redNum:setString(tostring(redNum))
    self.ui.m_blueNum:setString(tostring(blueNum))
end

function DragonBattleNewObUpNode:updateScore()
    local redScore = self.ctl:getCampScore(self.redAID)
    local blueScore = self.ctl:getCampScore(self.blueAID)
    self.ui.m_redScore:setString(CC_CMDITOA(atoi(redScore)))
    self.ui.m_blueScore:setString(CC_CMDITOA(atoi(blueScore)))
end

function DragonBattleNewObUpNode:updateTrans()
    local redTrans = self.ctl:getCampTrans(self.redAID)
    local blueTrans = self.ctl:getCampTrans(self.blueAID)
    self.ui.m_redTrans:setString(redTrans)
    self.ui.m_blueTrans:setString(blueTrans)
end

function DragonBattleNewObUpNode:updateBuild()
    local redBuildOccupy= self.ctl:getCampOccupy(self.redAID)
    local blueBuildOccupy = self.ctl:getCampOccupy(self.blueAID)
    self.ui.m_redOccupy:setString(redBuildOccupy)
    self.ui.m_blueOccupy:setString(blueBuildOccupy)

    local redOccupyRate = self.ctl:getOccupyRate(self.redAID)
    local blueOccupyRate = self.ctl:getOccupyRate(self.blueAID)
    self.ui.m_redScoreRate:setString(getLang("9711001", redOccupyRate))
    self.ui.m_blueScoreRate:setString(getLang("9711001", blueOccupyRate))
end

function DragonBattleNewObUpNode:updateMass()
    local redMass = self.ctl:getCampMass(self.redAID)
    local blueMass = self.ctl:getCampMass(self.blueAID)
    self.ui.m_redRally:setString(redMass)
    self.ui.m_blueRally:setString(blueMass)
end

function DragonBattleNewObUpNode:onEnterFrame()
    local worldTime = GlobalData:call("getWorldTime")
    local dbFightEndTime = GlobalData:call("shared"):getProperty("dbFightEndTime")
    local remain = dbFightEndTime - worldTime
    if remain > 0 then
        self.ui.m_timeTxt:setVisible(true)
        self.ui.m_timeTxt:setString(format_time(remain))
    else
        self.ui.m_timeTxt:setVisible(false)
    end
    self:updateBuild()
end

function DragonBattleNewObUpNode:onEnter()
    self:updateNode()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)

    registerScriptObserver(self, self.updateNode, "DRAGON_OB_REFRESH")
    registerScriptObserver(self, self.updateScore, "DRAGON_OB_REFRESH_SCORE") 
    registerScriptObserver(self, self.updateMember, "DRAGON_OB_REFRESH_POINT")
    registerScriptObserver(self, self.updateTrans, "DRAGON_OB_REFRESH_TRANS")
    registerScriptObserver(self, self.updateBuild, "DRAGON_OB_REFRESH_BUILD")
    registerScriptObserver(self, self.updateMass, "DRAGON_OB_REFRESH_SUPERMASS")    
end

function DragonBattleNewObUpNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_SCORE")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_POINT")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_TRANS")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_BUILD")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_SUPERMASS")
end

function DragonBattleNewObUpNode:onClickIntro()
    local view = Drequire("game.dragonBattle.newOb.view.DragonBattleNewObIntroView"):create()
    if view then PopupViewController:addPopupView(view) end
end

function DragonBattleNewObUpNode:showMarchSelect(show)
    self.ui.m_nodeShowMarch:setVisible(show)
    self.ui.m_sprShowMarchYes:setVisible(self.ctl.showPersonMarch)
end

function DragonBattleNewObUpNode:onClickShowMarch()
    self.ctl:updatePersonMarchTag()
    self.ui.m_sprShowMarchYes:setVisible(self.ctl.showPersonMarch)
	CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_MARCH")
end

return DragonBattleNewObUpNode