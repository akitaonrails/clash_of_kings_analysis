HolyLandCityInfo = class("HolyLandCityInfo", cc.Node)

function HolyLandCityInfo:create()
    local node = HolyLandCityInfo.new()
    Drequire("game.holyland.ui.HolyLandCityInfo_ui"):create(node, 0)
    node:initNode()
    return node
end

function HolyLandCityInfo:initNode()
    tolua.cast(self.ui.m_pHPProgress, "cc.ProgressTimer")
    self.ui.m_pProgressBG:setSpriteFrame(CCLoadSprite:call("loadResource", "shengyu_zhujiemian_chengchi_xuetiaodi.png"))
    self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao.png"))
    self.ui.m_pArmyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "shengyu_zhujiemian_icon_renshu.png"))
    self.ui.m_pTipBG:setSpriteFrame(CCLoadSprite:call("loadResource", "qipao1.png"))
    self.ui.m_pTipBG:setInsetBottom(40)
	self.ui.m_pTipBG:setInsetLeft(10)
	self.ui.m_pTipBG:setInsetRight(10)
	self.ui.m_pTipBG:setInsetTop(10)
    self.ui.m_pCampLabel:enableOutline(cc.c4b(0, 0, 0, 255),2)
    self.ui.m_pEditTipsNode:setVisible(false)
  
    --self.ui.m_pLevelLabel:enableShadow(cc.c4b(0,0,0,255), cc.size(2, -2), 3)
    --self.ui.m_pCityNameLabel:enableShadow(cc.c4b(0,0,0,255), cc.size(2, -2), 3)
    --self.ui.m_pArmyInfoLabel:enableShadow(cc.c4b(0,0,0,255), cc.size(2, -2), 3)
    --self.ui.m_pHP:enableShadow(cc.c4b(0,0,0,255), cc.size(2, -2), 3)

    self:updateData()
    self:setBattleState(false)

    local function onNodeEvent( event )
		if event == "enter" then
			self:registerEvents()
	    elseif event == "exit" then
			self:unregisterEvents()
	    end
	end

	self:registerScriptHandler(onNodeEvent)
end

function HolyLandCityInfo:registerEvents()
    gNotifierCenter:listen("tip_id.changed", self.refreshTips, self)
    gNotifierCenter:listen("receive.lord_data", self.updateEditTipsState, self)
    registerScriptObserver(self, self.updateEditTipsState, "push.sanctuary.fight.state")
    gNotifierCenter:listen("push.sanctuary.node.change", self.updateArmy, self)
    gNotifierCenter:listen("def_num_changed_for_fight", self.updateArmyNumForBattle, self)
   
    registerScriptObserver(self, self.onGuideShowFlag, "Msg_SanBattle_Flag_Show")
    registerScriptObserver(self, self.onGuideFlagHide, "Msg_SanBattle_Flag_Hide")
    registerScriptObserver(self, self.onGuideCastleInfoShow, "Msg_SanBattle_CastleInf_Show")
    registerScriptObserver(self, self.onGuideCastleInfoHide, "Msg_SanBattle_CastleInf_Hide")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function HolyLandCityInfo:unregisterEvents()
    gNotifierCenter:ignore("tip_id.changed", self.refreshTips, self)
    gNotifierCenter:ignore("receive.lord_data", self.updateEditTipsState, self)
    gNotifierCenter:ignore("push.sanctuary.node.change", self.updateArmy, self)
    unregisterScriptObserver(self, "push.sanctuary.fight.state")
    gNotifierCenter:ignore("def_num_changed_for_fight", self.updateArmyNumForBattle, self)

    registerScriptObserver(self, self.onGuideShowFlag, "Msg_SanBattle_Flag_Show")
    registerScriptObserver(self, self.onGuideFlagHide, "Msg_SanBattle_Flag_Hide")
    registerScriptObserver(self, self.onGuideCastleInfoShow, "Msg_SanBattle_CastleInf_Show")
    registerScriptObserver(self, self.onGuideCastleInfoHide, "Msg_SanBattle_CastleInf_Hide")

    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function HolyLandCityInfo:onGuideShowFlag()
    self.ui.m_guideFlag:setVisible(true)
    self.m_flagAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideFlag)
end

function HolyLandCityInfo:onGuideFlagHide()
    self.ui.m_guideFlag:setVisible(false)
    if self.m_flagAct then
         self.ui.m_guideFlag:stopAction(self.m_flagAct)
    end
   
end

function HolyLandCityInfo:onGuideCastleInfoShow()
    self.ui.m_guideCastleInfo:setVisible(true)
    self.m_castleAct = HolyLandController:getInstance():startBreathEffect(self.ui.m_guideCastleInfo)
end

function HolyLandCityInfo:onGuideCastleInfoHide()
    self.ui.m_guideCastleInfo:setVisible(false)
    if self.m_castleAct then
     self.ui.m_guideCastleInfo:stopAction(self.m_castleAct)
    end
end

function HolyLandCityInfo:update()
    if not self.hasInit then
        --self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.ui.m_timeNode:setVisible(false)
        return
    end
    local curTime = getTimeStamp()    
    if curTime >= self.m_endTime then
        -- 结束
        self.hasInit = false
        --
		-- HolyLandController:getInstance():getCmdManager():requsetSanctuaryArmy()
        self.ui.m_timeLab:setString("")
        self.ui.m_pBubbleNode:setPositionY(self.ui.m_timeNode:getPositionY() + 40)
        return
    elseif curTime < self.m_endTime then
        -- 剩余时间
        self.ui.m_timeLab:setString(format_time(self.m_endTime - curTime))
        self.ui.m_timeNode:setVisible(true)
    end
end


function HolyLandCityInfo:updateArmy(data)
    local cityIndex = HolyLandMapView:call("instance").centered_city
    local cityDetailData = HolyLandController:getInstance():getCityDetail()
    if data.nodeId ~= cityIndex  then
        return
    end
   
    local lordData = HolyLandController.getInstance():getLordData()
    if not cityDetailData then
        return
    end
    if  lordData.stateInfo.subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE or (cityDetailData and cityDetailData.info.camp == 0) then
        local armyNum = cityDetailData.defNum + #cityDetailData.defHelpArray + #cityDetailData.defNpcArray
        data.armyInfo = tostring(armyNum)
    end
end

function HolyLandCityInfo:updateArmyNumForBattle(data)
    print("updateArmyNumForBattle log 1")
    local cityIndex = HolyLandMapView:call("instance").centered_city
    if data.node == cityIndex then
        print("updateArmyNumForBattle log 2", data.num)
        self.ui.m_pArmyInfoLabel:setString(data.num)
    end
end

function HolyLandCityInfo:updateEditTipsState()
    local lordData = HolyLandController.getInstance():getLordData()

    local validStage = {[NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD]=true,
                         [NB_BATTLE_SUB_STAGE.NB_SUB_WAGEWAR_READY]=true, 
                         [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR]=true, 
                         [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE]=true,
                         [NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD]=true}
    local visible = lordData.user.kingdomGroup < 2 and validStage[lordData.stateInfo.subState]
    if self.currLockedNode then
        local model = HolyLandController.getInstance():getConfigModel()
        if not model:isOwnNode(self.currLockedNode) then
            visible = visible and model:hasMyNodeConnectTo(self.currLockedNode)
        end
    end
    self.ui.m_pEditTipsNode:setVisible(visible)
end

function HolyLandCityInfo:refreshTips(params)
    if params.nodeId == HolyLandMapView:call("instance").centered_city then
        self.ui.m_pBubbleNode:setVisible(true)
        self:initView({tipsId=params.tipsId})
    end
end

function HolyLandCityInfo:refreshCityDetail(params)
    if params.nodeId == HolyLandMapView:call("instance").centered_city then
        self:initView({maxHP=params.info.maxCityDefValue, hp=params.info.cityDefValue})
    end
end

function HolyLandCityInfo:setBattleState(state)
    local image = state and "shengyu_zhujiemian_icon_gongji.png" or "shengyu_zhujiemian_icon_renshu.png"
    self.ui.m_pArmyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", image))
end

-- 视角锁定到node,更新一下静态数据
function HolyLandCityInfo:lockToNode(node)
    self.currLockedNode = node
    self:updateEditTipsState()
    local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(node)
    local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(node)
    local data = {cityName=getLang(nodeCfg.name)}
    if cityStaticData then
        local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
        data.level = buildingConfig.level
    end
    local cityServerData = HolyLandController.getInstance():getCitySDataById(node)
    if cityServerData then
        local lordData = HolyLandController.getInstance():getLordData()
        if lordData.user.camp == cityServerData.camp then
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_lan.png")
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao.png"))
        else
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao2.png"))
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_hong.png")
        end
        data.camp = data.camp == 0 and " " or data.camp
    end
    self:staticView(data)
end

function HolyLandCityInfo:updateData()
    self.ui.m_timeNode:setVisible(false)
    local cityIndex = HolyLandMapView:call("instance").centered_city
    if cityIndex == nil or cityIndex == -1 then
        return
    end
    local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(cityIndex)
    local data = {cityName=getLang(nodeCfg.name), hp=0, maxHP=0,level=0,firstNode=false,first_reward=""}
    local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(cityIndex)
    local userMax = 0
    if cityStaticData then
        local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
        if buildingConfig then
            data.level = buildingConfig.level
            userMax = buildingConfig.userMax
            data.first_reward = buildingConfig.reward
        end
    end
    self.hasInit = false
    local lordNum = 0
    local armyNum = 0
    local cityDetailData = HolyLandController:getInstance():getCityDetail()
    if cityDetailData then
        lordNum = cityDetailData.info.userNum
        armyNum = cityDetailData.defNum + #cityDetailData.defHelpArray + #cityDetailData.defNpcArray
        data.maxHP = cityDetailData.info.maxCityDefValue
        data.hp = cityDetailData.info.cityDefValue
        data.camp = cityDetailData.info.camp
        data.firstNode = cityDetailData.info.firstNode
        local lordData = HolyLandController.getInstance():getLordData()
        if lordData.user.camp == data.camp then
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_lan.png")
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao.png"))
        else
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao2.png"))
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_hong.png")
        end
        data.camp = data.camp == 0 and " " or data.camp
    end

    local cityServerData = HolyLandController.getInstance():getCitySDataById(cityIndex)
    if cityServerData and not string.isNilOrEmpty(cityServerData.tipsId) then
        data.tipsId = cityServerData.tipsId
        self.ui.m_pBubbleNode:setVisible(true)
    else
        self.ui.m_pBubbleNode:setVisible(false)
    end

    local lordData = HolyLandController.getInstance():getLordData()
    if lordData then
       
        -- 战斗阶段或者是没有被任何阵营占领的城,就显示部队数量,其余情况显示领主数量
        if lordData.stateInfo.subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE or (cityDetailData and cityDetailData.info.camp == 0) then
            data.armyInfo = tostring(armyNum)
 
        else
            data.armyInfo = string.format("%d/%d", lordNum, userMax)
        end
    end

    if cityDetailData and cityDetailData.info.declareWar == "" and cityDetailData.info.camp ~= 0 then
        data.armyInfo = string.format("%d/%d", lordNum, userMax)
    end
    
    self.ui.m_pArmyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "shengyu_zhujiemian_icon_renshu.png"))
    self.ui.m_pLevelLabel:setVisible(true)
    if HolyLandController:getInstance():getConfigModel():isRespawnNode(cityIndex) then
        data.armyInfo =  string.format("%d /∞", lordNum)
        self.ui.m_pArmyIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "zhujiemian_icon_lingzhu.png"))
        self.ui.m_pLevelLabel:setVisible(false)
    end

    local nowTime = getTimeStamp()
    if cityDetailData and cityDetailData.canWarCityTime and nowTime > tonumber(cityDetailData.canWarCityTime)/1000  and lordData.stateInfo.subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
        local battleTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k8")) * 60
        self.m_endTime = tonumber(cityDetailData.canWarCityTime)/1000 + battleTime
        self.hasInit = true
        self.ui.m_pBubbleNode:setPositionY(self.ui.m_timeNode:getPositionY() + 72)
        self:update()
    end

     self:initView(data)
end

function HolyLandCityInfo:upCampAndCityDefValue()
    local cityDetailData = HolyLandController:getInstance():getCityDetail()
    if cityDetailData then
        local lordData = HolyLandController.getInstance():getLordData()
        if lordData.user.camp == cityDetailData.info.camp then
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_lan.png")
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao.png"))
        else
            self.ui.m_pHPProgress:setSprite(CCLoadSprite:createSprite("shengyu_zhujiemian_chengchi_xuetiao2.png"))
            self.ui.m_pCampSprite:setSpriteFrame("shengyu_icon_guishu_hong.png")
        end
        local camp = cityDetailData.info.camp == 0 and " " or cityDetailData.info.camp 
        self.ui.m_pCampLabel:setString(tostring(camp))
        self.ui.m_pCampSprite:setVisible(camp ~= " ")
        if cityDetailData.info.cityDefValue and cityDetailData.info.maxCityDefValue then
            self.ui.m_pHP:setString(tostring(cityDetailData.info.cityDefValue).."/"..tostring(cityDetailData.info.maxCityDefValue))
            self.ui.m_pHPProgress:setPercentage(cityDetailData.info.cityDefValue * 100.0/cityDetailData.info.maxCityDefValue)
        end
        self.ui.m_rewardNode:setVisible( cityDetailData.info.firstNode )
    end
   

end

function HolyLandCityInfo:staticView(data)

    if data.level then
        self.ui.m_pLevelLabel:setString("Lv."..data.level)
    end

    if data.cityName then
        self.ui.m_pCityNameLabel:setString(data.cityName)
    end

    if data.camp then
        self.ui.m_pCampLabel:setString(tostring(data.camp))
        self.ui.m_pCampSprite:setVisible(data.camp ~= " ")
    end
    Dprint("HolyLandCityInfo:staticView")
end

function HolyLandCityInfo:initView(data)
     Dprint("HolyLandCityInfo:initView")
    self:staticView(data)

    if data.hp and data.maxHP then
        self.ui.m_pHP:setString(tostring(data.hp).."/"..tostring(data.maxHP))
       self.ui.m_pHPProgress:setPercentage(data.hp * 100.0/data.maxHP)
    end


    if not string.isNilOrEmpty(data.tipsId) then
        local tipsData = HolyLandController.getInstance():getConfigModel():getTipsDataById(data.tipsId)
         self.ui.m_pTipLabel:setString(getLang(tipsData.dialogID))
        local lsize = self.ui.m_pTipLabel:getContentSize()
        self.ui.m_pTipBG:setContentSize(cc.size(lsize.width + 50,70))
    else
        self.ui.m_pBubbleNode:setVisible(false)
    end

    if data.camp then
        self.ui.m_pCampLabel:setString(tostring(data.camp))
        self.ui.m_pCampSprite:setVisible(data.camp ~= " ")
    end

    if data.armyInfo then
        self.ui.m_pArmyInfoLabel:setString(data.armyInfo)
    end
    if data.firstNode ~= nil then
         self.ui.m_rewardNode:setVisible( data.firstNode)
    end
   
    if data.first_reward then
        local paramsTbl = string.split(data.first_reward,";")
        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",paramsTbl[1],"icon")
        if iconName ~= "" then
             self.ui.m_firstRewardIcon:setSpriteFrame(iconName..".png")
        end
        self.ui.m_rewardCountLab:setString("X"..paramsTbl[2])
    end
end

function HolyLandCityInfo:onEditTipsClicked()
    print("onEditTipsClicked")
    HolyLandMapView:call("instance"):smoothGotoCityWithMapScale(HolyLandMapView:call("instance").centered_city, 0.9, 0.5)

    local cityIndex = HolyLandMapView:call("instance").centered_city
    local cityServerData = HolyLandController.getInstance():getCitySDataById(cityIndex)
    local tipsId = nil
    if cityServerData and not string.isNilOrEmpty(cityServerData.tipsId) then
        tipsId = tonumber(cityServerData.tipsId)
    end
    local view = Drequire("game.holyland.ui.HolyLandSelectTips"):create(tipsId, function(selectedId)
        print("HolyLandSelectTips selectedId="..selectedId)
        if selectedId == -1 then
            -- 未做选择,直接关闭界面
        elseif selectedId == -2 then
            -- 取消气泡
            HolyLandController.getInstance():getCmdManager():reqSetTips(HolyLandMapView:call("instance").centered_city, "")
        else
            HolyLandController.getInstance():getCmdManager():reqSetTips(HolyLandMapView:call("instance").centered_city, selectedId)
        end
    end)
	PopupViewController:addPopupView(view)
end

return HolyLandCityInfo