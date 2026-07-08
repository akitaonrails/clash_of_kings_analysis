local DragonBattleOBUpNode = class("DragonBattleOBUpNode", cc.Layer)

function DragonBattleOBUpNode:create()
    local node = DragonBattleOBUpNode.new()
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ob_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_ui")
    CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    Drequire("game.dragonBattle.DragonBattleOBUpNode_ui"):create(node, 0)
    node:initNode()
    return node
end

function DragonBattleOBUpNode:ctor()
    self.ctl = require("game.dragonBattle.DragonBattleOBController").getInstance()
    self.dbs13Ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.blueAID = GlobalData:call("shared"):getProperty("obAId1") 
    self.redAID = GlobalData:call("shared"):getProperty("obAId2") 
    self.curStageEndTime = 0
end

function DragonBattleOBUpNode:initNode()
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

    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        self.ui.m_redRallyNode:setPositionX(self.ui.m_redTransNode:getPositionX())
        self.ui.m_blueRallyNode:setPositionX(self.ui.m_blueTransNode:getPositionX())
        self.ui.m_redTransNode:setVisible(false)
        self.ui.m_blueTransNode:setVisible(false)
    end
end

function DragonBattleOBUpNode:updateNode()
    self:updateMember()
    self:updateName()
    self:updateScore()
    self:updateTrans()
    self:updateBuild()
    self:updateMass()
    self:updateStage()
end

function DragonBattleOBUpNode:updateName()
    local redCampName = self.ctl:getCampName(self.redAID)
    local blueCampName = self.ctl:getCampName(self.blueAID)
    self.ui.m_redName:setString(redCampName)
    self.ui.m_blueName:setString(blueCampName)
end

function DragonBattleOBUpNode:updateMember()
    local redNum = self.ctl:getCampNum(self.redAID)
    local blueNum = self.ctl:getCampNum(self.blueAID)
    self.ui.m_redNum:setString(tostring(redNum))
    self.ui.m_blueNum:setString(tostring(blueNum))
end

function DragonBattleOBUpNode:updateScore()
    local redScore = self.ctl:getCampScore(self.redAID)
    local blueScore = self.ctl:getCampScore(self.blueAID)
    self.ui.m_redScore:setString(CC_CMDITOA(atoi(redScore)))
    self.ui.m_blueScore:setString(CC_CMDITOA(atoi(blueScore)))
end

function DragonBattleOBUpNode:updateTrans()
    if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        return
    end

    local redTrans = self.ctl:getCampTrans(self.redAID)
    local blueTrans = self.ctl:getCampTrans(self.blueAID)
    self.ui.m_redTrans:setString(redTrans)
    self.ui.m_blueTrans:setString(blueTrans)
end

function DragonBattleOBUpNode:updateBuild()
    local redBuildOccupy= self.ctl:getCampOccupy(self.redAID)
    local blueBuildOccupy = self.ctl:getCampOccupy(self.blueAID)
    self.ui.m_redOccupy:setString(redBuildOccupy)
    self.ui.m_blueOccupy:setString(blueBuildOccupy)

    local redOccupyRate = self.ctl:getOccupyRate(self.redAID)
    local blueOccupyRate = self.ctl:getOccupyRate(self.blueAID)
    local redCarrOccupyRate = self:getCarrOccupyRate(self.redAID)
    local blueCarrOccupyRate = self:getCarrOccupyRate(self.blueAID)
    local redRate = redOccupyRate + redCarrOccupyRate
    local blueRate = blueOccupyRate + blueCarrOccupyRate
    self.ui.m_redScoreRate:setString(getLang("9711001", redRate))
    self.ui.m_blueScoreRate:setString(getLang("9711001", blueRate))
end

function DragonBattleOBUpNode:updateMass()
    local redMass = self.ctl:getCampMass(self.redAID)
    local blueMass = self.ctl:getCampMass(self.blueAID)
    self.ui.m_redRally:setString(redMass)
    self.ui.m_blueRally:setString(blueMass)
end

function DragonBattleOBUpNode:updateStage()
    if GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE then
        return
    end
    local configModel =  self.dbs13Ctrl:getConfigModel()
    self.curStageEndTime = self.dbs13Ctrl.m_currentStageEndTime
    local leftTime = self.curStageEndTime - getWorldTime()
    self.ui.m_stageNode:setVisible(leftTime > 0)
    local cfg = configModel:getStageCfgByNum(self.dbs13Ctrl.m_currentStage)
    local stageName = cfg and cfg.name or ""
    self.ui.m_stageName:setString(getLang(stageName))
    self.ui.m_labelStageTime:setString(format_time(leftTime))

	local lbWidthName = self.ui.m_stageName and self.ui.m_stageName:getContentSize().width or 0
	local lbWidth = self.ui.m_labelStageTime and self.ui.m_labelStageTime:getContentSize().width or 0
	local totalWidth = lbWidthName + 10 + lbWidth
	self.ui.m_labelStageTime:setPosition(totalWidth*0.5,-20)
	self.ui.m_stageName:setPosition(-totalWidth*0.5,-20)
end

function DragonBattleOBUpNode:onEnterFrame()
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
    
    local leftTime = self.curStageEndTime - getWorldTime()
    self.ui.m_stageNode:setVisible(leftTime > 0)
    if leftTime > 0 then
        self.ui.m_labelStageTime:setString(format_time(leftTime))
    end
end

function DragonBattleOBUpNode:onEnter()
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
    registerScriptObserver(self, self.updateStage, "db.stage.change")
end

function DragonBattleOBUpNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    unregisterScriptObserver(self, "DRAGON_OB_REFRESH")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_SCORE")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_POINT")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_TRANS")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_BUILD")
    unregisterScriptObserver(self, "DRAGON_OB_REFRESH_SUPERMASS")
    unregisterScriptObserver(self, "db.stage.change")
end

function DragonBattleOBUpNode:onClickIntro()
    local view = Drequire("game.dragonBattle.DragonBattleOBIntroView"):create()
    if view then PopupViewController:addPopupView(view) end
end

function DragonBattleOBUpNode:showMarchSelect(show)
    self.ui.m_nodeShowMarch:setVisible(show)
    self.ui.m_sprShowMarchYes:setVisible(self.ctl.showPersonMarch)
end

function DragonBattleOBUpNode:onClickShowMarch()
    self.ctl:updatePersonMarchTag()
    self.ui.m_sprShowMarchYes:setVisible(self.ctl.showPersonMarch)
	CCSafeNotificationCenter:postNotification("DRAGON_OB_REFRESH_MARCH")
end

function DragonBattleOBUpNode:getCarrOccupyRate(allianceId)
    local carrInfo = DBTerritorialWarController.getInstance().carrCtl:getAllStationLists()
    local rate = 0
    for _, v in pairs(carrInfo) do
        if v.allianceId == allianceId then
            local scorePer = DBTerritorialWarController:getInstance().carrCtl:getCarriageScorePer(v.isBig)
            rate = rate + atoi(scorePer)
        end
    end
    return rate
end

return DragonBattleOBUpNode