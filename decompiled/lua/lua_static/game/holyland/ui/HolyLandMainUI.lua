HolyLandMainUI = class("HolyLandMainUI", cc.Node)

function HolyLandMainUI:create()
    local node = HolyLandMainUI.new()
    Drequire("game.holyland.ui.HolyLandMainUI_ui"):create(node, 0)
    node:initNode()
    return node
end

function HolyLandMainUI:initNode()
    local winSize = cc.Director:getInstance():getIFWinSize()
    local x, y = self.ui.m_pNodeTop:getPosition()
    self.ui.m_pNodeTop:setPositionY(winSize.height)
    self.ui.m_pRewardLabel:setString(getLang("102278"))
    self.ui.m_pDivertLabel:setString(getLang("53107845"))

    self.ui.m_pChatMsg:setString(getLang("105310"))

    self.ui.m_pCommissionTipLabel:setString(getLang("53107844", ""))
    self.ui.m_pHPLabel:setString("0/0")

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("4512035"))

    local originSize = cc.Director:getInstance():getVisibleSize()
    self.ui.m_pQueueNode:setPositionY(originSize.height - 180)

    self.m_isHealing = true
    self.m_isFirst = true
    self.m_touchIndex = 0
    self.totalPower = 0
    self.lastDisplayPower = 0
    self.m_callback = function(data, queueCellWorldPos)
       self:showQueueInfo(data, queueCellWorldPos)
    end
    self:initTableView()

    self:initMilePointer()
    self:initPowerChangeAnim()
    self:initQueueDetail()
    self:createMapBG()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local pic = playerInfo:call("getPic")

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",playerInfo:getProperty("uid"), pic, playerInfo:getProperty("picfraId"),playerInfo:getProperty("picVer"), 70)
    self.ui.m_pic:addChild(head)


    self.m_moveNode = require("game.holyland.ui.HolyLandLordMoveNode"):create()
    self.ui.m_lordMoveNode:addChild(self.m_moveNode)

    local ActCtl = require("game.holyland.bp.HolyLandBPCtl").getInstance()

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_phoneXFitNode:setPositionY(Cocos_iPhoneXBottomSpace)
    end


    self.m_usedStage = {}
    self.m_stageCallback = function(index)
        self.m_usedStage[index] = index
        --table.insert(self.m_usedStage,index)
        self:createTips()
    end

    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/xiaoguangxiao.json"
    local _spineAtlas = _rootPath .. "sk_xiaoguangxiao.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        self.m_powerAni1 = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if self.m_powerAni1 then
           self.m_powerAni1:setToSetupPose()
           self.ui.m_campScoreLab:addChild(self.m_powerAni1)
           self.m_powerAni1:setPosition(ccp(0,0))
        end

        self.m_powerAni2 = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if self.m_powerAni2 then
           self.m_powerAni2:setToSetupPose()
            self.ui.m_nodeNumLab:addChild( self.m_powerAni2)
           self.m_powerAni2:setPosition(ccp(0,0))
        end
    end

    self:checkMailRed()
    UIComponent:call("setChatBg", "shengyu_zhujiemian_liaotiandi.png")
end

function HolyLandMainUI:onEnter()
    self:registerEvents()
     self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)

    if isAndroid() and HolyLandController:getInstance().m_firstEnter == true then
        HolyLandController:getInstance().m_firstEnter = false
        local function playResult ()
            self:playSnowAnim()
        end
        runTimeDelayFunc(self, playResult, 0.2)
    else
        self:playSnowAnim()
    end
     
    self:registerGuide()
    self:playMilitaryAnim()

    require("game.DropDownNotificationCenter.DropDownNotificationController").getInstance():blockAllNotification()
    DropDownNotificationController.getInstance():clearAllNotification()

    --隐藏跑马灯
    local chatNoticeContainer = LuaController:call("getChatNoticeContainer")
    if chatNoticeContainer then
        chatNoticeContainer:setVisible(false)
    end
  
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    registerScriptObserver(self, self.closeUI, "FestivalActHappyHitBallView_close")
    --registerScriptObserver(self, self.mailPush, "mail.push")
    registerScriptObserver(self, self.checkMailRed, "mailListChange")
end

function HolyLandMainUI:registerGuide()
	LuaScriptGuideController:getInstance():addUI("SanBattle_Army_Btn", self.ui.m_armyGuide)
    LuaScriptGuideController:getInstance():addUI("SanBattle_Camp_Btn", self.ui.m_pFactionGuide)
    LuaScriptGuideController:getInstance():addUI("SanBattle_Reward_Btn", self.ui.m_pRewardGuide)
    LuaScriptGuideController:getInstance():addUI("SanBattle_Map_Btn", self.ui.m_mapButton)
    LuaScriptGuideController:getInstance():addUI("SanBattle_Help_Btn", self.ui.m_guideHelp)
    
    registerScriptObserver(self, self.onGuideOpenArmyView, "Msg_SanBattle_SanBattle_Army")
    registerScriptObserver(self, self.onGuideOpenHelp, "Msg_SanBattle_SanBattle_Help")
    registerScriptObserver(self, self.onGuideOpenRewardView, "Msg_SanBattle_SanBattle_Reward")
    registerScriptObserver(self, self.onGuideOpenCampView, "Msg_SanBattle_SanBattle_Camp")

    registerScriptObserver(self, self.onGuideArmyEffect, "Msg_SanBattle_Army_Show")
    registerScriptObserver(self, self.onGuideRewardEffect, "Msg_SanBattle_Reward_Show")
    registerScriptObserver(self, self.onGuideLetterEffect, "Msg_SanBattle_Letter_Show")


    registerScriptObserver(self, self.onGuideShowCastleNum, "Msg_SanBattle_CastleNum_Show")
    registerScriptObserver(self, self.onGuideFCastleNumHide, "Msg_SanBattle_CastleNum_Hide")
    registerScriptObserver(self, self.onGuideForceNumShow, "Msg_SanBattle_ForceNum_Show")
    registerScriptObserver(self, self.onGuideForceNumHide, "Msg_SanBattle_ForceNum_Hide")
    registerScriptObserver(self, self.onGuideMapShow, "Msg_SanBattle_Map_Show")

    registerScriptObserver(self, self.onGuideStageShow, "Msg_SanBattle_Stage_Show")
    registerScriptObserver(self, self.onGuideSearchMap, "Msg_SanBattle_SearchMap")
    registerScriptObserver(self, self.onGuideMainCastleShow, "Msg_SanBattle_MainCastle_Show")
     registerScriptObserver(self, self.onGuideEnemyCastleShow, "Msg_SanBattle_EnemyCastle_Show")
    
    LuaScriptGuideController:getInstance():push("54073558")
end 

function HolyLandMainUI:onExit()
    self.mapBG:removeFromParent()
    self:unregisterEvents()
    unregisterScriptObserver(self, "Msg_SanBattle_MainCastle_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_EnemyCastle_Show")

    unregisterScriptObserver(self, "Msg_SanBattle_SearchMap")
    unregisterScriptObserver(self, "Msg_SanBattle_Stage_Show")

    unregisterScriptObserver(self, "Msg_SanBattle_SanBattle_Army")
    unregisterScriptObserver(self, "Msg_SanBattle_SanBattle_Help")
    unregisterScriptObserver(self, "Msg_SanBattle_SanBattle_Reward")
    unregisterScriptObserver(self, "Msg_SanBattle_SanBattle_Camp")
    unregisterScriptObserver(self, "Msg_SanBattle_Army_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Reward_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Letter_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_Map_Show")
  
    unregisterScriptObserver(self, "Msg_SanBattle_CastleNum_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_CastleNum_Hide")
    unregisterScriptObserver(self, "Msg_SanBattle_ForceNum_Show")
    unregisterScriptObserver(self, "Msg_SanBattle_ForceNum_Hide")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)

    DropDownNotificationController.getInstance():unblockAllNotification()
    
    unregisterScriptObserver(self, "mailListChange")
    --unregisterScriptObserver(self, "mail.push")
    unregisterScriptObserver(self, "FestivalActHappyHitBallView_close")
    unscheduleUpdate(self)
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    --出现跑马灯
    local chatNoticeContainer =  LuaController:call("getChatNoticeContainer")
    if chatNoticeContainer then
      chatNoticeContainer:setVisible(true)
    end
end

function HolyLandMainUI:onGuideShowCastleNum()
    --self.ui.m_guideCastleNum:setVisible(true)
    --self.m_castNumAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideCastleNum)
     self:showButtonGuideSpine(self.ui.m_guideCastleNode,ccp(0,0))
end

function HolyLandMainUI:onGuideFCastleNumHide()
    -- self.ui.m_guideCastleNum:setVisible(false)
    -- if self.m_castNumAct then
    --     self.ui.m_guideCastleNum:stopAction(self.m_castNumAct)
    -- end
end

function HolyLandMainUI:onGuideForceNumShow()
    --self.ui.m_guideForceNum:setVisible(true)
    --self.m_forceNumAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideForceNum)
       self:showButtonGuideSpine(self.ui.m_guideForceNode,ccp(0,0))
    
end

function HolyLandMainUI:onGuideForceNumHide()
    --self.ui.m_guideForceNum:setVisible(false)
    --if self.m_forceNumAct then
    --    self.ui.m_guideForceNum:stopAction(self.m_forceNumAct)
    --end
    
end

function HolyLandMainUI:onGuideEnemyCastleShow()
    
     local lordData = HolyLandController:getInstance():getLordData()
     local nodeId = HolyLandController.getInstance():getConfigModel():getNearestConnectCity(lordData.user.nodeId)
     if nodeId then
        local pos = HolyLandMapView:call("instance"):getCityPointInScreen(nodeId)
        self.ui.m_guideEnemyCastleBtn:setPosition(pos)
        self:showButtonGuideSpine(self.ui.m_guideEnemyCastleBtn,ccp(0,0))
     end
    
end

function HolyLandMainUI:onGuideMainCastleShow()
     local lordData = HolyLandController:getInstance():getLordData()
     if lordData then
        local pos = HolyLandMapView:call("instance"):getCityPointInScreen(lordData.user.nodeId)
        self.ui.m_guideMainCastleNode:setPosition(pos)
        self:showButtonGuideSpine(self.ui.m_guideMainCastleNode,ccp(0,0))
     end
end

function HolyLandMainUI:onGuideSearchMap()
     local lordData = HolyLandController:getInstance():getLordData()
    -- 自己的城
    if lordData.user.nodeId then
        HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(lordData.user.nodeId, 0.17, 0.3)
    end
    

end

function HolyLandMainUI:onGuideStageShow()
     self:showButtonGuideSpine(self.ui.m_timeLbl,ccp(100,0))
end

function HolyLandMainUI:onGuideMapShow()
     self:showButtonGuideSpine(self.ui.m_guideMap,ccp(0,0))
end

function HolyLandMainUI:onGuideLetterEffect()
     self:showButtonGuideSpine(self.ui.m_pMailButton)
end

function HolyLandMainUI:showButtonGuideSpine(node,pos)
    local p = pos or ccp(40,40)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/guideCircle.json"
    local _spineAtlas = _rootPath .. "sk_guideCircle.atlas"
    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", false)
           node:addChild(animationObj)
           animationObj:setPosition(p)
        --    local function playResult ()
        --         animationObj:removeFromParent()
        --    end
        --    runTimeDelayFunc(self, playResult, 3)
        end
    end

   
end

function HolyLandMainUI:onGuideArmyEffect()
    self:showButtonGuideSpine(self.ui.m_pArmyButton)
     --HolyLandController:getInstance():showEffect(self.m_pRewardButton,cc.size(60,60))
end

function HolyLandMainUI:onGuideRewardEffect()
     self:showButtonGuideSpine(self.ui.m_pRewardButton)
end


function HolyLandMainUI:onGuideOpenCampView()
    self:onFactionClicked()
end

function HolyLandMainUI:onGuideOpenRewardView()
    self:onRewardClicked()
end

function HolyLandMainUI:onGuideOpenHelp()
    self:onControlButton108()
end

function HolyLandMainUI:onGuideOpenArmyView()
    self:onArmyClicked()
end

function HolyLandMainUI:playSnowAnim()

    local params = {}
    params.tblParticles ={"Effect_0142.plist", "Effect_0025.plist"}
    params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
    params.isCreateNewParNode = true
    params.scale =1

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"
    for k,vp in pairs(params.tblParticles) do 
        local particle = ParticleController:call("createParticleForLua", rootPath..vp)
        if particle then 
            --particle:setContentSize(cc.size(9999, 9999))
            self.ui.m_pSnowNode:addChild(particle)
         
         
        end
    end
    
end

function HolyLandMainUI:playMilitaryAnim()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath.."dresource/skinparticle/sk_military.json"
    local atlas = _rootPath.."dresource/sk_military.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        local snow = IFSkeletonAnimation:call("create", json, atlas)
        snow:setAnimation(0, "animation", true)
        snow:setPosition(ccp(50,50))
        self.ui.m_pIntelligenceButton:addChild(snow)
    end
  
end

function HolyLandMainUI:createMapBG()
    local vs = "lua_static/shaders/common.vert"
	local fs = "lua_static/shaders/tile_repeat.frag"
	local commonVS = cc.FileUtils:getInstance():getStringFromFile(vs)
	local tilemapFS = cc.FileUtils:getInstance():getStringFromFile(fs)
	local glProgram = ccb.Device:getInstance():newProgram(commonVS, tilemapFS)

    local visibleSize = cc.Director:getInstance():getVisibleSize()
    local glState = ccb.ProgramState:new(glProgram)
	glState:setUniformFloat("ratio", visibleSize.width/visibleSize.height)
	glState:setUniformFloat("repeat_times", 4)

    local bg = nil
    if cc.FileUtils:getInstance():isFileExist("dresource/holyland_map/holyland_bg.png") then
        bg = cc.Sprite:create("dresource/holyland_map/holyland_bg.png")
    else
        bg = cc.Sprite:create()
    end
    bg:setProgramState(glState)
    bg:setAnchorPoint(0,0)
    local size = bg:getContentSize()

    bg:setPosition(0, 0)
    bg:setScaleX(visibleSize.width/size.width)
    bg:setScaleY(visibleSize.height/size.height)
    bg:setZOrder(-1)
    cc.Director:sharedDirector():getRunningScene():addChild(bg)
    self.mapBG = bg
end

function HolyLandMainUI:registerEvents()
    -- gNotifierCenter:listen("connection_created", self.refreshStage, self)
    gNotifierCenter:listen("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:listen("push.sanctuary.user.move", self.onUserMove, self)
    gNotifierCenter:listen("init.finish", self.onInitFinish, self)
    gNotifierCenter:listen("commision.state.changed", self.onCommissionStateChanged, self)
    gNotifierCenter:listen("commision.data.changed", self.updateCommissionData, self)
    gNotifierCenter:listen("queue_info.updated", self.onQueueInfoUpdated, self)
    gNotifierCenter:listen("screen_moved", self.updateBackToLordCityFlag, self)
    gNotifierCenter:listen("push.sanctuary.declare.war.red", self.checkIntelligenceRed, self)
    gNotifierCenter:listen("map_level_changed", self.updateMapLevel, self)
    gNotifierCenter:listen("sanctuaryCross.warSituation", self.onWarSituation, self)
    gNotifierCenter:listen("on_init_callback", self.onInitCallBack, self)
    gNotifierCenter:listen("push.sanctuary.user.head.change", self.onRefTopUI, self)
    gNotifierCenter:listen("sanctuary_milestone.get_san_milestone_task", self.onGetMileStoneData, self)
    gNotifierCenter:listen("push.sanctuary.milestone.red", self.setMileStoneRedDotVisible, self)
    gNotifierCenter:listen("push.sanctuary.camp.nodes", self.onFightCitySuccess, self)
    gNotifierCenter:listen("push.leave.ckf", self.onRequireLeave, self)
    registerScriptObserver(self, self.refreshStage, "push.sanctuary.fight.state")
    HolyLandController.getInstance():getCmdManager():reqWarSituation()
end

function HolyLandMainUI:unregisterEvents()
    -- gNotifierCenter:ignore("connection_created", self.refreshStage, self)
    gNotifierCenter:ignore("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:ignore("push.sanctuary.user.move", self.onUserMove, self)
    gNotifierCenter:ignore("init.finish", self.onInitFinish, self)
    gNotifierCenter:ignore("commision.state.changed", self.onCommissionStateChanged, self)
    gNotifierCenter:ignore("commision.data.changed", self.updateCommissionData, self)
    gNotifierCenter:ignore("queue_info.updated", self.onQueueInfoUpdated, self)
    gNotifierCenter:ignore("screen_moved", self.updateBackToLordCityFlag, self)
    gNotifierCenter:ignore("push.sanctuary.declare.war.red", self.checkIntelligenceRed, self)
    gNotifierCenter:ignore("map_level_changed", self.updateMapLevel, self)
    gNotifierCenter:ignore("sanctuaryCross.warSituation", self.onWarSituation, self)
    gNotifierCenter:ignore("on_init_callback", self.onInitCallBack, self)
    gNotifierCenter:ignore("push.sanctuary.user.head.change", self.onRefTopUI, self)
    gNotifierCenter:ignore("sanctuary_milestone.get_san_milestone_task", self.onGetMileStoneData, self)
    gNotifierCenter:ignore("push.sanctuary.milestone.red", self.setMileStoneRedDotVisible, self)
    gNotifierCenter:ignore("push.sanctuary.camp.nodes", self.onFightCitySuccess, self)
    gNotifierCenter:ignore("push.leave.ckf", self.onRequireLeave, self)
    unregisterScriptObserver(self, "push.sanctuary.fight.state")
end

function HolyLandMainUI:onInitCallBack(params)
     if params.userHead then
        params.userHead.isInit = true
        self:onRefTopUI(params.userHead)
     end
end

function HolyLandMainUI:onRequireLeave()
    local function confirmFunc()
        local cmdManager = HolyLandController:getInstance():getCmdManager()
        cmdManager:setAllowReconnect(false)
        self:doRealLeave()
    end
    local view = YesNoDialog:show(getLang("140112"), confirmFunc) -- 本赛季结束
end

function HolyLandMainUI:onRefTopUI(params)
    local cityConfigs = HolyLandController.getInstance():getConfigModel():getLandCityConfig()
    self.ui.m_nodeNumLab:setString(params.nodeNum.."/"..tostring(#cityConfigs))
    
    if self.m_nodeNum == nil then
        self.m_nodeNum = params.nodeNum
    end
    if self.m_oldScore == nil then
        self.m_oldScore = params.campScore
    end
  
    self.ui.m_campScoreLab:setString(CC_CMDITOA(params.campScore))
    self.totalPower = params.power

    if not  params.isInit then
        self:cityPowerChangeAni( self.m_oldScore,self.m_nodeNum,params)
    end
    self.m_nodeNum = params.nodeNum
    self.m_oldScore = params.campScore
end

-- 服务器传回来的是满编的战力,不会因为部队正在战斗或恢复而改变, 因此客户端需要自己根据部队状态算当前战力
function HolyLandMainUI:refreshPower()
    self.powerIncreaseAnim:setVisible(false)
    self.powerDecreaseAnim:setVisible(false)
    local controller = HolyLandController.getInstance()
    local armyTotalPower = controller:calcSelfQueueTotalArmyPower() -- 获取当前部队满编的兵的战力
    local remainingPower = self.totalPower - armyTotalPower -- 满编不对总战力减去满编兵的战力即英雄、龙、战技书的总战力
    local currArmyTotalPower = controller:calcSelfQueueCurrArmyPower()  -- 获取当前部队并的总战力,此战力不是满编战力,因为部队可能在恢复或战斗中,这个战力是部队当前兵的数量计算出的战力

    local power = remainingPower + currArmyTotalPower   -- 英雄、龙、战技书的总战力加上当前兵的总战力即为当前总战力
    if power < 0 then
        power = 0
    end
    if self.lastDisplayPower > 0 then
        if power > self.lastDisplayPower then
            self.powerIncreaseAnim:setVisible(true)
            self.powerIncreaseAnim:setAnimation(0, "animation", false)
        elseif power < self.lastDisplayPower then
            self.powerDecreaseAnim:setVisible(true)
            self.powerDecreaseAnim:setAnimation(0, "animation", false)
        end
    end
    self.lastDisplayPower = power
    self.ui.m_powerLab:setString(CC_CMDITOA(power))
end

function HolyLandMainUI:onGetMileStoneData(data)
    gNotifierCenter:ignore("sanctuary_milestone.get_san_milestone_task", self.onGetMileStoneData, self)
    if not data.array then return end
    for k,v in pairs(data.array) do
        if v.state == 1 then
            self:setMileStoneRedDotVisible(true)
            return
        end
    end
end

function HolyLandMainUI:setMileStoneRedDotVisible(visible)
    self.ui.m_pMileStoneRedDot:setVisible(visible)
end

function HolyLandMainUI:onQueueInfoUpdated(queueInfo)
    self:refreshQueueList()
    self:updateButtonText()
end

function HolyLandMainUI:refreshQueueList()
    self.m_tableView:reloadData()
end

function HolyLandMainUI:updateCommissionData(param)
    self.ui.m_pRemainingLabel:setString(string.format("%d/%d", param.remainingTimes, param.totalTimes))
    self.ui.m_pAddCommissionNode:setVisible(param.remainingTimes < param.totalTimes)
end

function HolyLandMainUI:updateMapLevel(level)
    self.ui.m_mapLevelLabel:setString(tostring(level))

    self.ui.m_powerNode:setVisible(level == 1)
    self.ui.m_timeLbl:setVisible(level ~=1 )
end

function HolyLandMainUI:initMilePointer()
    local mileSprite = CCLoadSprite:createSprite("milePointer.png")
    mileSprite:setAnchorPoint(0,0)
    local label = cc.Label:createWithSystemFont(getLang("52441237"), "Helvetica", 21, cc.size(0.0,0))   
    label:setAnchorPoint(cc.p(0.5,0.5))   
    label:setRotation(90)
    label:setPosition(cc.p(30,80))
    mileSprite:addChild(label)

    local sz = mileSprite:getContentSize()
    self.milePointer = cc.LayerColor:create(cc.c4b(0, 0, 0, 0), sz.width, sz.height)
	self.milePointer:addChild(mileSprite)
    self.milePointer:setAnchorPoint(0.5,0)
    self.milePointer:ignoreAnchorPointForPosition(false)
    self.milePointer.label = label
	self:addChild(self.milePointer)
    local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return isTouchInside(self.milePointer,x,y)
		elseif eventType == "ended" then
			if isTouchInside(self.milePointer,x,y) then
                HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(HolyLandController:getInstance():getLordData().user.nodeId, 0.9, 0.5)
			end
		end
        return false
    end
    self.milePointer:registerScriptTouchHandler(touchHandle)
    self.milePointer:setTouchEnabled(false)
    self.milePointer:setSwallowsTouches(false)
    self.milePointer:setVisible(false)
end

function HolyLandMainUI:initPowerChangeAnim()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local _spineJson = _rootPath .. "skinparticle/hanshuang_zhanlitisheng.json"
    local _spineAtlas = _rootPath .. "sk_HolylandAllSpine.atlas"
    self.powerIncreaseAnim = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
    self.powerIncreaseAnim:setVisible(false)

    _spineJson = _rootPath .. "skinparticle/hanshuang_zhanlixiajiang.json"
    self.powerDecreaseAnim = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
    self.powerDecreaseAnim:setVisible(false)

    self.ui.m_pPowerAnimNode:addChild(self.powerIncreaseAnim)
    self.ui.m_pPowerAnimNode:addChild(self.powerDecreaseAnim)
end

function HolyLandMainUI:initQueueDetail()
    self.ui.m_pQueueInfo:setVisible(false)
    local function touchHandle(eventType, x, y)
        if type(x) ~= "number" then return end
		if eventType == "began" and not isTouchInside(self.ui.m_pQueueBG, x, y) then
            self.ui.m_pQueueInfo:setVisible(false)
            self.ui.m_pQueueTouchLayer:setTouchEnabled(false)
            self.m_touchIndex = 0
		end
        return false
    end
    self.ui.m_pQueueTouchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_pQueueTouchLayer:setTouchEnabled(false)
    self.ui.m_pQueueTouchLayer:setSwallowsTouches(false)
end

function HolyLandMainUI:showQueueInfo(queueData, queueCellWorldPos)
    if self.m_touchIndex == queueData.index then
        self.m_touchIndex = 0
        self.ui.m_pQueueInfo:setVisible(false)
    else
        self.ui.m_pQueueTouchLayer:setTouchEnabled(true)
        self.ui.m_pQueueInfo:setVisible(true)
        self.ui.m_pQueueInfo:setPositionY(queueCellWorldPos.y + 40)
        self.m_touchIndex = queueData.index
        local visibleNodes = {}
        local heroInfo = HeroManager.getHeroInfoById(queueData.general.generalId)
        if not heroInfo then
            return
        end
    
        table.insert(visibleNodes, self.ui.m_pGeneralNode)
        self.ui.m_pGeneralIcon:setSpriteFrame(heroInfo.pic..".png")
    
        if not string.isNilOrEmpty(queueData.dragon.dragonId) then
            local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId",queueData.dragon.dragonId)
            if dragonInfo then
                local picName = dragonInfo:call("getHeadPic")
                self.ui.m_pDragonIcon:setSpriteFrame(picName)
                table.insert(visibleNodes, self.ui.m_pDragonNode)
            else
                self.ui.m_pDragonNode:setVisible(false)
            end
        end
    
        if not string.isNilOrEmpty(queueData.tacticsBook.tacticsBookId) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("set_book_name_pic"), "action")
            dict:setObject(CCString:create(queueData.tacticsBook.tacticsBookId), "battleBookUuid")
            dict:setObject(self.ui.m_pBookIcon, "bookSpr")
            BattleBookCtl.getInstance():todoBattleBook(dict)
            self.ui.m_pBookIcon:setScale(0.4)
            self.ui.m_pBookNode:setVisible(true)
            table.insert(visibleNodes, self.ui.m_pBookNode)
        else
            self.ui.m_pBookNode:setVisible(false)
        end

        local count, total = HolyLandController.getInstance():getCommissionInfo()
        self.ui.m_pRemainingLabel:setString(string.format("%d/%d", count, total))
        self.ui.m_pAddCommissionNode:setVisible(count < total)
    
        self.ui.m_pHPLabel:setString(queueData.curHp.."/"..queueData.maxHp)
        table.insert(visibleNodes, self.ui.m_pArmyNode)
    
        local vSpan = 150
        for k,v in pairs(visibleNodes) do
            v:setPositionX(vSpan * k - vSpan)
        end
        
        self:updateButtonText()
        self:goToPoint()
    end
end

function HolyLandMainUI:initTableView()
    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
end

function HolyLandMainUI:tableCellAtIndex(tab, idx)
    local queueData = HolyLandController:getInstance():getSelfQueueInfos()
    local index = 0
    for key, value in pairs(queueData) do
        if self:checkQueueStateForQueueList(value) then
            if index == idx then
                local cell = tab:dequeueCell()
                if not cell then
                    cell = Drequire("game.holyland.ui.HolyLandQueueCell"):create()
                    cell:setCallBack(self.m_callback)
                end
                cell:refreshQueueData(value)
                return cell
            else
                index = index + 1
            end
        end
    end
end

function HolyLandMainUI:cellSizeForTable(tabView, idx)
	return 90, 90
end

function HolyLandMainUI:numberOfCellsInTableView(tabView)
    local queueData = HolyLandController:getInstance():getSelfQueueInfos()
    local count = 0
    for key, value in pairs(queueData) do
        if self:checkQueueStateForQueueList(value) then
            count = count + 1
        end
    end
	return count
end

function HolyLandMainUI:checkQueueStateForQueueList(queueData)
    local validState = {NB_BATTLE_MARCH_STATE.PENDING, NB_BATTLE_MARCH_STATE.MARCH, NB_BATTLE_MARCH_STATE.HELP, NB_BATTLE_MARCH_STATE.BACK}
    for _, value in pairs(validState) do
        if queueData.armyState == value then
            return true
        end
    end
    if queueData.type == NB_BATTLE_MARCH_TYPE.DEF then return false end
    validState = {NB_BATTLE_MARCH_STATE.FIGHT_WAIT, NB_BATTLE_MARCH_STATE.FIGHT}
    for _, value in pairs(validState) do
        if queueData.armyState == value then
            return true
        end
    end
end

-- 根据队列的存活状态设置队列头像位置，存活的队列在前，其余的在后
function HolyLandMainUI:refreshQueueNodes()
    local queueData = HolyLandController:getInstance():getSelfQueueInfos()
    local aliveQueues = {}
    local deadQueues = {}
    for k,v in pairs(queueData) do
        if v.curHp > 0 then
            table.insert(aliveQueues, self.ui.m_pQueueNode:getChildByTag(k))
        else
            table.insert(deadQueues, self.ui.m_pQueueNode:getChildByTag(k))
        end
    end
    local currY = 0
    local vSpan = -100
    for k,v in pairs(aliveQueues) do
        v:setPositionY(currY)
        currY = currY + vSpan
    end

    for k,v in pairs(deadQueues) do
        v:setPositionY(currY)
        currY = currY + vSpan
    end
end

function HolyLandMainUI:goToPoint()
    local data = HolyLandController:getInstance():getSelfQueueByIndex(self.m_touchIndex)
    HolyLandMapView:call("instance"):smoothGotoQueueByUuid(data.uuid)
end

function HolyLandMainUI:updateBackToLordCityFlag()
    local visible = HolyLandMapView:call("instance"):isAnyCityLayerVisible()
    if visible then
        local size = cc.Director:getInstance():getVisibleSize()
        local lordData = HolyLandController:getInstance():getLordData()
        local pos = HolyLandMapView:call("instance"):getCityPointInScreen(lordData.user.nodeId)
        
        if cc.rectContainsPoint(cc.rect(0, 0, size.width, size.height), pos) then
            self.milePointer:setVisible(false)
            self.milePointer:setTouchEnabled(false)
        else
            local center = ccp(size.width/2, size.height/2)
            self.milePointer:setVisible(true)
            self.milePointer:setTouchEnabled(true)
            local angle = math.atan2(center.y - pos.y, center.x - pos.x) / math.pi * 180
            angle = angle + 270
            self.milePointer:setRotation(-angle)
            if angle > 180 and angle < 360 then
                self.milePointer.label:setScale(-1)
            else
                self.milePointer.label:setScale(1)
            end
            
            local scale0 = center.x/math.abs(pos.x-center.x)
            local scale1 = (center.y - 150)/math.abs(pos.y-center.y)
            local lerp = math.min(scale0, scale1)
            local delta = lerpForPoint(center, pos, lerp)
            self.milePointer:setPosition(delta)
        end
    else
        self.milePointer:setVisible(false)
    end
end

function HolyLandMainUI:refreshStage()
    local stateInfo = HolyLandController:getInstance():getStateInfo()
    if stateInfo.mainState == NB_BATTLE_STAGE.NB_STAGE_READY or stateInfo.mainState == NB_BATTLE_STAGE.NB_STAGE_SETTLEMENT then
        self.m_endTime = stateInfo.endTime/1000
    else
        self.m_endTime = stateInfo.subEndTime/1000
    end

    --if stateInfo.mainState == NB_BATTLE_STAGE.NB_STAGE_READY and self.m_isFirst == true then
         --self.m_isFirst = false
        
    --end

    local lord = HolyLandController:getInstance():getLordData()
    if lord then
        self.ui.m_searchId:setString(tostring(lord.user.nodeId));
    end

    local sub_stage = HolyLandController:getInstance():getCurSubStage()
    if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD then
        self.ui.m_campNode:setVisible(false)
    else
         self.ui.m_campNode:setVisible(false)
    end

    self.ui.m_timeLbl:setString(self:getStageDes().."-".."00:00:00")
    local icon_name = ""
    if sub_stage <= NB_BATTLE_SUB_STAGE.NB_SUB_WAGEWAR_READY then
        icon_name = "icon_shang_xiuxi"
    elseif sub_stage > NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD or sub_stage < NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
        icon_name = "icon_shang_jijie"
    elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
         icon_name = "icon_shang_zhandou"
    end
    self.ui.m_stageSp:setSpriteFrame(CCLoadSprite:call("loadResource", icon_name..".png"))
    self.ui.m_stageSp:setPositionX(self.ui.m_timeLbl:getPositionX() - self.ui.m_timeLbl:getContentSize().width/2 - 30)
    self.ui.m_pLabelTTF155:setString(self:getStageDes())
   
    
    local function playResult ()
        self.ui.m_stageNode:setVisible(false)
        self:checkShowStageTips()
    end
    runTimeDelayFunc(self, playResult, 2)
    
  
end

function HolyLandMainUI:getStageDes()
    local str = ""
    local main_stage = HolyLandController:getInstance():getCurMainStage()
    if main_stage == NB_BATTLE_STAGE.NB_STAGE_READY then
        return getLang("80000136")
    elseif main_stage == NB_BATTLE_STAGE.NB_STAGE_SETTLEMENT then
        return getLang("53107993")
    else
        local sub_stage = HolyLandController:getInstance():getCurSubStage()
        if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_CLOSE then
            str = str ..getLang("10010047")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_MATCH then
            str = str ..getLang("3200015")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READYDING then
            str = str ..getLang("53107814")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READY then
            str = str ..getLang("80000136")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD then
            str = str ..getLang("53107988")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_WAGEWAR_READY then
            str = str ..getLang("53107815")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR then
            str = str ..getLang("671961")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD then
            str = str ..getLang("53107816")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
            str = str ..getLang("52525482")
        elseif sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE then
            str = str ..getLang("4514073")
        end
        return str
    end
    return str
end

function HolyLandMainUI:onCancelClicked()
    print("onCancelClicked")

    function realCancel()
        local queueData = HolyLandController.getInstance():getSelfQueueByIndex(self.m_touchIndex)
        if queueData.armyState == NB_BATTLE_MARCH_STATE.PENDING then
            HolyLandController:getInstance():getCmdManager():reqCancelAssemble(self.m_touchIndex)
        else
            HolyLandController:getInstance():getCmdManager():reqArmyBack(self.m_touchIndex)
        end
    end

    local sub_stage = HolyLandController:getInstance():getCurSubStage()
    if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
        local dialog = YesNoDialog:call("show", getLang("53108016"), cc.CallFunc:create(function()  -- 战斗期委托次数无法返还，确定撤回出征部队吗？
            realCancel()
        end))
        dialog:call("showCancelButton")
        dialog:call("setYesButtonTitle", getLang("105260"))
        dialog:call("setNoButtonTitle", getLang("105690"))
    else
        realCancel()
    end
end

function HolyLandMainUI:onDelegateClicked()
    print("onDelegateClicked")
    if self.m_touchIndex > 0 then
        local queueData = HolyLandController:getInstance():getSelfQueueByIndex(self.m_touchIndex)
        if queueData then
            if queueData.commissionState == 1 then -- 如果已经委托了，则取消委托，否则发起委托
                local sub_stage = HolyLandController:getInstance():getCurSubStage()
                if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD then
                    -- 宣战和行动阶段可以主动取消委托
                else
                    -- 其他阶段不能主动取消委托
                    LuaController:flyHint("", "", getLang("53108017"))  -- 只有宣战期和行动期可取消委托。
                    return
                end
                local dialog = YesNoDialog:call("show", getLang("53107893"), cc.CallFunc:create(function()
                    HolyLandController:getInstance():getCmdManager():reqCancelCommission(self.m_touchIndex)
                end))
                dialog:call("showCancelButton")
                dialog:call("setYesButtonTitle", getLang("105260"))
                dialog:call("setNoButtonTitle", getLang("105690"))
            else
                self:reqCommission(self.m_touchIndex)
            end
        end
    end
end

function HolyLandMainUI:updateButtonText()
    if self.m_touchIndex > 0 then
        local queueData = HolyLandController:getInstance():getSelfQueueByIndex(self.m_touchIndex)
        if not self:checkQueueStateForQueueList(queueData) then
            -- 如果当前队伍不显示在队列中,则直接将详情界面隐藏
            self.m_touchIndex = 0
            self.ui.m_pQueueInfo:setVisible(false)
            return 
        end
        local text = getLang("53107811")
        if queueData and queueData.commissionState == 1 then
            text = getLang("53107812")
        end
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_delegateBtn, text)

        if queueData.armyState == NB_BATTLE_MARCH_STATE.MARCH or
        queueData.armyState == NB_BATTLE_MARCH_STATE.HELP or 
        queueData.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT or
        queueData.armyState == NB_BATTLE_MARCH_STATE.PENDING then
            self.ui.m_cancelBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn,getLang("4512035"))
        else
            self.ui.m_cancelBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("53107813"))
        end

        local text = ""
        if queueData.armyState == NB_BATTLE_MARCH_STATE.MARCH then
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(queueData.targetId)
	        local name = getLang(nodeCfg.name)
            -- self.ui.m_pMarchInfoLabel:setString(getLang("53107865", name))  -- 正在向城市{0}出征
            text = getLang("53107865", name)
        elseif queueData.armyState == NB_BATTLE_MARCH_STATE.HELP then
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(queueData.targetId)
	        local name = getLang(nodeCfg.name)
            -- self.ui.m_pMarchInfoLabel:setString(getLang("53107868", name))  -- 正在援助城市{0}
            text = getLang("53107868", name)
        elseif queueData.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT or queueData.armyState == NB_BATTLE_MARCH_STATE.FIGHT then
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(queueData.targetId)
	        local name = getLang(nodeCfg.name)
            -- self.ui.m_pMarchInfoLabel:setString(getLang("53107879", name))  -- 正在攻打城市{0}
            text = getLang("53107879", name)
        elseif queueData.armyState == NB_BATTLE_MARCH_STATE.PENDING then
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(queueData.targetId)
	        local name = getLang(nodeCfg.name)
            -- self.ui.m_pMarchInfoLabel:setString(getLang("53107865", name))  -- 正在向城市{0}出征
            text = getLang("53107865", name)
        elseif queueData.armyState == NB_BATTLE_MARCH_STATE.BACK then
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(queueData.nodeId)
	        local name = getLang(nodeCfg.name)
            -- self.ui.m_pMarchInfoLabel:setString(getLang("53107866", name))  -- 正在返回城市{0}
            text = getLang("53107866", name)
        else

        end
        self.ui.m_pMarchInfoLabel:removeAllChildren()
        local label = IFHyperlinkText:call("create", text,cc.size(300, 80), false, false)
        label:setAnchorPoint(ccp(0,1))
        self.ui.m_pMarchInfoLabel:addChild(label)
    end
end

function HolyLandMainUI:reqCommission(queueIndex)
    local queueData = HolyLandController:getInstance():getSelfQueueByIndex(queueIndex)
    if queueData.armyState ==  NB_BATTLE_MARCH_STATE.BACK then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(53107870))
        return
    end

    local function confirm()
        HolyLandController:getInstance():getCmdManager():reqCommission(queueIndex)
    end
    local remaining, total = HolyLandController:getInstance():getCommissionInfo()
    if remaining > 0 then
        local view = Drequire("game.holyland.ui.HolyLandConfirmDlg"):create(getLang("53107985"),    -- 委托次数每周刷新
                                                                            {count1=remaining, count2=remaining-1}, 
                                                                            confirm, 
                                                                            nil, 
                                                                            getLang("53107811"), 
                                                                            getLang("105260"))
        PopupViewController:addPopupView(view)
    else
        LuaController:flyHint("", "", getLang("53107892"))
    end
end

function HolyLandMainUI:onCommissionStateChanged(param)
    self:updateButtonText()
    self.m_tableView:reloadData()
end

function HolyLandMainUI:onHomeClicked()
    print("onHomeClicked")
    local function confirmFunc()
        self:doRealLeave()
    end
    local view = YesNoDialog:show(getLang("53108115"), confirmFunc) -- 确定离开寒霜战场，返回内城吗？
    YesNoDialog:showCancelButton(view)
end

function HolyLandMainUI:doRealLeave()
    local world = HolyLandMapView:call("instance")
    if world then
        world:call("leaveWorld")
        HolyLandController:getInstance():onLeaveMap()
    end
end

function HolyLandMainUI:onFClicked()
    print("onFactionClicked")
    
    local factionView = Drequire("game.holyland.ui.HolyLandFactionView"):create(1)
    PopupViewController:addPopupView(factionView)
end

function HolyLandMainUI:onFactionClicked()
    print("onFactionClicked")
    
    local factionView = Drequire("game.holyland.ui.HolyLandFactionView"):create()
    PopupViewController:addPopupView(factionView)
end

function HolyLandMainUI:onOpenFactionRankClicked()
    print("onOpenFactionRankClicked")
    local factionView = Drequire("game.holyland.ui.HolyLandFactionView"):create(1)
    PopupViewController:addPopupView(factionView)
end

-- 打开军情
function HolyLandMainUI:onIntelligenceClicked()
    print("onIntelligenceClicked")
    local view = Drequire("game.holyland.ui.HolyLandWarSituation"):create(function(nodeId, actionType)
        HolyLandMapView:call("instance"):locateToCityWithWarSituation(nodeId)

        if actionType == "look_over" then return end
        
     
        local marchOutType = nil -- 攻击
        local attactNodeId = nil
        local assmebllNodeId = nil
        if actionType == "assemblle" then
            assmebllNodeId = nodeId
        elseif actionType == "support" then
            attactNodeId = nodeId
            marchOutType = 2 -- 援助
        elseif actionType == "attack" then
            attactNodeId = nodeId
            marchOutType = 1 -- 攻击
        end
        local data = {
            attactNodeId = attactNodeId,
            assmebllNodeId = assmebllNodeId,
            marchOutType = marchOutType,
        }
        -- 因为编队界面上的一些数据用的是detail的数据 但是detail数据正常要滑动到中心才会请求 所以这里先去拉一下
        if marchOutType ~= nil then
           local cmd = HolyLandController:getInstance():getCmdManager()
	       cmd:reqBuildingDetail(nodeId)
        end

        local function playResult ()
           local teamsView = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
            PopupViewController:addPopupView(teamsView)
        end
        runTimeDelayFunc(self, playResult, 1)

       
    end)
    PopupViewController:addPopupView(view) 
end

function HolyLandMainUI:onMailClicked()
    local is_get = MailController:call("getInstance"):call("getIsMailRootListInit")
    if is_get == false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("9901102"))  
        return
    end
    if not self:checkCanTouch() then
        return
    end
    print("onMailClicked")
    -- local view = require("game.holyland.ui.HolyLandNewsView"):create()
    -- PopupViewController:addPopupView(view) 

    local dict = CCDictionary:create()
	dict:setObject(CCString:create("OnshowSecondChannelList"), "name")
	dict:setObject(CCString:create(35), "type")
    LuaController:call("openPopViewInLua", dict)
end

function HolyLandMainUI:onMileStoneClicked()
    print("onMileStoneClicked")
    local mileStoneView = Drequire("game.holyland.ui.HolyLandMileStone"):create(data)
    PopupViewController:addPopupView(mileStoneView)
end

function HolyLandMainUI:checkCanTouch()
    local count = PopupViewController:call("getCurrViewCount")
    local goback_count = PopupViewController:call("getGoBackViewCount")
    if count > 0 or goback_count > 0 then
        return false
    end
    return true
end

function HolyLandMainUI:onArmyClicked()
    if not self:checkCanTouch() then
        return
    end
    print("onArmyClicked")
    local lord = HolyLandController:getInstance():getLordData()
    local data = {
        type = 1, -- 编队
        selfNodeId = lord.user.nodeId,
    }
    local view = Drequire("game.holyland.ui.HolyLandTeamsView"):create(data)
	PopupViewController:addPopupView(view)
end

function HolyLandMainUI:onChatClicked()
    print("onChatClicked")
    -- gNotifierCenter:trigger("temp_test_attack_enemy")
end

function HolyLandMainUI:onRewardClicked()
    print("onRewardClicked")
    if not self:checkCanTouch() then
        return
    end
     HolyLandController.getInstance():getCmdManager():sendCmdGetData(ActivityType.BLESS_TYPE_1,0)
   

    -- gNotifierCenter:trigger("temp_test_attack_city")

end

function HolyLandMainUI:onControlButton108()
    local HolyLandFAQView = Drequire("game.holyland.ui.HolyLandFAQView")
    local view = HolyLandFAQView:create()
    PopupViewController:call("addPopupView", view)
end

function HolyLandMainUI:onDivertClicked()
    print("onDivertClicked")
    local view = Drequire("game.holyland.ui.HolyLandChangeCampView"):create()
    PopupViewController:addPopupView(view) 
end

function HolyLandMainUI:onAddCommissionClicked()
    print("onAddCommissionClicked")
    local remaining, total = HolyLandController:getInstance():getCommissionInfo()
    if remaining >= total then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(53107803))
        return
    end

    local info = ToolController:call("getToolInfoByIdForLua",36013647)
	local count = info ~= nil and info:call("getCNT") or 0
	if count < 1 then
		local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create(36013647)
        PopupViewController:call("addPopupView", view)
		return
	end
    
    local view = Drequire("game.holyland.ui.HolyLandConfirmDlg"):create(getLang("53107891"), {itemId=36013647}, function()  -- 是否消耗委托令增加1次委托次数
        print("confirmed")
        HolyLandController:getInstance():getCmdManager():reqAddCommissionTimes(1)
    end,
    nil,
    getLang("53107801"),
    getLang("105260"))
    PopupViewController:addPopupView(view)
   
end

function HolyLandMainUI:onSearchClicked()
     print("onSearchClicked")
    local view = Drequire("game.holyland.ui.HolyLandSearchViewNew"):create()
    PopupViewController:addPopupView(view) 
   
end

function HolyLandMainUI:onGoToClick()
    local searchViewTag = 136489
    local nodeId = tonumber(self.ui.m_searchId:getString())
    local view = Drequire("game.holyland.ui.HolyLandSearchView"):create(nodeId, function(node)
        if node then
            local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(node)
            if cityConfig then
                HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(node, 0.9, 2)
                self.ui.m_searchId:setString(node)
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107860"))
            end
        end
        self:removeChildByTag(searchViewTag)
    end)
    view:setTag(searchViewTag)
    self:addChild(view)
end

function HolyLandMainUI:onNextMapLevelClicked()
    gNotifierCenter:trigger("req_goto_next_map_level")
    HolyLandMapView:call("instance"):smoothGotoNextMapLevel()
    LuaScriptGuideController:getInstance():push("54073559")
end

function HolyLandMainUI:onInitFinish()
    local lord = HolyLandController.getInstance():getLordData()
    if lord and lord.user.state ~= 0 then
        self.ui.m_lordMoveNode:setVisible(true)
    end
    if self.m_moveNode then
         self.m_moveNode:onInitFinish()
    end
    
    self:checkShowStageTips()

    HolyLandController:getInstance():getCmdManager():reqMileStoneData()
end

function HolyLandMainUI:checkMileStoneRedDot()

end

function HolyLandMainUI:checkShowStageTips()
    self.m_usedStage = {}
    local sub_stage = HolyLandController:getInstance():getCurSubStage()
    local stage = CCUserDefault:sharedUserDefault():getIntegerForKey("holylandStage",0)
    if tonumber(sub_stage) ~= tonumber(stage) then
        self:showStageTips(sub_stage)
    end
end

function HolyLandMainUI:showStageTips(stage)
    self.m_stageTips = HolyLandController:getInstance():getConfigModel():getStageTipsDataByType(stage)
    if table.isNilOrEmpty(self.m_stageTips) then
        return
    end

    CCUserDefault:sharedUserDefault():setIntegerForKey("holylandStage",stage)
    if self.m_stageTips then
        table.sort( self.m_stageTips, function(a, b)
            return (tonumber(a.index) or 0) < (tonumber(b.index) or 0)
        end)
    end
    self:createTips()
	
end

function HolyLandMainUI:createTips()
    self.ui.m_stageTipsNode:removeAllChildren()
    local index = 1
    local showCount =   CCCommonUtilsForLua:getPropByIdGroup("data_config","san_cross_user","k4")
    for key, v in pairs(self.m_stageTips) do
        local s = true
        for key, value in pairs(self.m_usedStage) do
            if tonumber(v.index) == value then
                s = false
                break
            end
        end
        if index <= tonumber(showCount) then
            if s then
                local cell = Drequire("game.holyland.ui.HolyLandStageTipsCell"):create()
                cell:setData(v,key)
                --dump(key, "=createTips")
                cell:setCallBack(self.m_stageCallback)
                cell:setPosition(cc.p(-20,index* 120 * -1))
                self.ui.m_stageTipsNode:addChild(cell)
                index = index + 1
            end
        end
    end
end

function HolyLandMainUI:onFightCitySuccess(node)
    local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(node)
    local name = getLang(cityConfig.name)
    local cell = Drequire("game.holyland.ui.HolyLandTipsCell").new(nil, getLang("53108112"), getLang("53108113", name), 5)
    cell:setPosition(-20, -120)
    self.ui.m_stageTipsNode:addChild(cell)
end

function HolyLandMainUI:onUserMoveFinished(param)
    local lord = HolyLandController.getInstance():getLordData()
    if lord and param.uid == lord.user.uid then
        self.ui.m_lordMoveNode:setVisible(false)
        if param.push then  -- 主动的迁城
            local startCityCfg = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(param.startId)
            local targetCityCfg = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(param.targetId)
            LuaController:flyHint("", "", getLang("53108235", getLang(startCityCfg.name), getLang(targetCityCfg.name)))   --成功从{0}迁城到{1}。
        else
            LuaController:flyHint("", "", getLang("53108236"))   --领主所在城市已被其他阵营攻占，将返回出生地。
        end
        LuaController:flyHint("", "", getLang("53108237"))   --编队成功返回
    end
end

function HolyLandMainUI:onUserMove(param)
    local lord = HolyLandController.getInstance():getLordData()
    if lord and param.uid == lord.user.uid then
        self.ui.m_lordMoveNode:setVisible(true)

    end
end

function HolyLandMainUI:update()
    self:refreshPower()
    local curTime = getTimeStamp()  
    
    self:checkQueueState()
    

    if self.m_endTime == nil then
        return
    end
    local stage = self:getStageDes().."-"
    local time = math.floor(self.m_endTime - curTime)
    
    if time < 6 and time > 0 then
        local sub_stage = HolyLandController:getInstance():getCurSubStage()
        local main_stage =  HolyLandController:getInstance():getCurMainStage()
        if sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READY or  sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READYDING or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD
         or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE 
         or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD or sub_stage == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE 
         or main_stage == NB_BATTLE_STAGE.NB_STAGE_SETTLEMENT then
            dump("HolyLandMainUI:update()==111==",time)
         
            self.ui.m_countdownNode:setVisible(true)
           
            self.ui.m_countdownSpr:setSpriteFrame("hanshuang_daoshiji_"..time..".png")
            if time == 1 then
                local function playResult ()
                    if self.ui.m_countdownNode:isVisible() then
                        self:countdownEnd()
                    end
                end
                runTimeDelayFunc(self, playResult, 1)
            end
        end
    end

    if time <=0  then
        -- 结束
        self.m_endTime = nil
        self.ui.m_timeLbl:setString("")

        --延时1秒展示 怕服务器推送的时间跟本地有误差 导致展示的信息不对
        -- local function playResult ()
        --    self:countdownEnd()
        -- end
      
       
        dump("HolyLandMainUI:update()==222")
        self:countdownEnd()
 
        
        return
    elseif time > 0 then
        -- 剩余时间
        self.ui.m_timeLbl:setString(stage..format_time(self.m_endTime - curTime))
    end

    --self.ui.m_timeLbl:setString(string.format("%d-%d", curTime, self.m_endTime))
end

function HolyLandMainUI:checkQueueState()
    local isHealing = false
    for i = 1, 3, 1 do
        local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(i)
        if armyInfo and armyInfo.armyState == NB_BATTLE_MARCH_STATE.HEALING then
            local now = getTimeStamp()  
            local endTime = tonumber(armyInfo.endTime)/1000
            if endTime and now <= endTime then
                isHealing = true
               break
            end
        end
    end
   
    self.ui.m_qtimeNode:setVisible(isHealing)
end

function HolyLandMainUI:countdownEnd()
    self.ui.m_countdownNode:setVisible(false)
    
    -- --延时3s
    local function playResult ()
       self.ui.m_stageNode:setVisible(true)
    end
    runTimeDelayFunc(self, playResult, 1)
    
end

-- 军情红点
function HolyLandMainUI:checkIntelligenceRed(red)
    if red == 0 then
        self.ui.m_intelligenceRed:setVisible(false)
    else
        self.ui.m_pIntelligenceNode:setVisible(true)
        self.ui.m_intelligenceRed:setVisible(true)
    end
    
end

function HolyLandMainUI:onWarSituation(param)
    local data = dictToLuaTable(param)
    if data then
        if #data.own == 0 and #data.enemy == 0 then
            self.ui.m_pIntelligenceNode:setVisible(false)
        else
            self.ui.m_pIntelligenceNode:setVisible(true)
        end
    end

end
-- function HolyLandMainUI:mailPush()
--     local count = self.ui.m_mailCountLab:getString()
--     count = tonumber(count) + 1

--      if count > 99 then
--          self.ui.m_mailCountLab:setString(count.."+")
--     else
--          self.ui.m_mailCountLab:setString(count)
--     end
    
-- end

function HolyLandMainUI:checkMailRed()
    local mailUnreadCount = MailController:call("getInstance"):call("getMailUnreadCountByChannelType", 35)
	local redCount = mailUnreadCount
    local count = mailUnreadCount > 0 and tostring(mailUnreadCount) or ""
    if redCount > 99 then
         self.ui.m_mailCountLab:setString("99+")
    else
         self.ui.m_mailCountLab:setString(count)
    end
   
    self.ui.m_mailRedNode:setVisible(mailUnreadCount > 0)
end

function HolyLandMainUI:cityPowerChangeAni(old_score,old_nodeNum,params)
    local score =  tonumber(params.campScore) -  tonumber(old_score)
    local nodeNum =  tonumber(params.nodeNum) -  tonumber(old_nodeNum)

    if (score > 0) then
		local flyStr = "+"
		flyStr = flyStr .. tostring(score)
		CCCommonUtilsForLua:call("flyUiResText", flyStr, self.ui.m_campScoreLab, ccp(10, 0), cc.c3b(0, 255, 0), 2, 23)
	elseif (score < 0) then
		local flyStr = ""
		flyStr = flyStr .. tostring(score)
		CCCommonUtilsForLua:call("flyUiResText", flyStr, self.ui.m_campScoreLab, ccp(10, 10), cc.c3b(255, 0, 0), 3, 23)
	end

    if (nodeNum > 0) then
		local flyStr = "+"
		flyStr = flyStr .. tostring(nodeNum)
		CCCommonUtilsForLua:call("flyUiResText", flyStr, self.ui.m_nodeNumLab, ccp(10, 0), cc.c3b(0, 255, 0), 2, 23)
	elseif (nodeNum < 0) then
		local flyStr = ""
		flyStr = flyStr .. tostring(nodeNum)
		CCCommonUtilsForLua:call("flyUiResText", flyStr, self.ui.m_nodeNumLab, ccp(10, 10), cc.c3b(255, 0, 0), 3, 23)
	end

    if self.m_powerAni1 and score ~= 0 then
        local ani_name = score > 0 and "ani1_green" or "ani2_red"
        self.m_powerAni1:setAnimation(0, ani_name, false)
    end
     if self.m_powerAni2 and nodeNum ~= 0 then
        local ani_name = nodeNum > 0 and "ani1_green" or "ani2_red"
        self.m_powerAni2:setAnimation(0, ani_name, false)
    end
    
end

return HolyLandMainUI