

local HolyLandTeamsView = class("HolyLandTeamsView", PopupBaseView)
local HolyLandTeamCell = class("HolyLandTeamCell",cc.Layer)

function HolyLandTeamsView:create(parmas)
	CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face1")
    local view = HolyLandTeamsView.new()
    Drequire("game.holyland.ui.HolyLandTeamsView_ui"):create(view, 0)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end

function HolyLandTeamsView:ctor()
  
end

--miniMap
function HolyLandTeamsView:initView(params)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnFormation, getLang("53107875"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_attackBtn, getLang("105150"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_assembleBtn, getLang("108582"))

    self.m_params = params
    self.selectedState = {}
    self:updateSelectText()
    self.ui.m_labelTitle:setString(getLang("108557"))
    self.m_timeDes = "138106"
    self.ui.m_HhintLab:setString("")
    self.hasInit = false
    self.ui.m_btnFormation:setVisible(false)
    self.ui.m_btnFormation:setEnabled(false)
    self.ui.m_attackBtn:setVisible(false)
    self.ui.m_assembleBtn:setVisible(false)
    self.ui.m_timeNode:setVisible(false)

    self.singleSelect = false
   
    local subState =  HolyLandController:getInstance():getCurSubStage()
    if subState == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD or subState == NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE or subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READY or subState ==NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READYDING then
        self.ui.m_btnFormation:setVisible(true)
        self.ui.m_btnFormation:setEnabled(true)
        self.singleSelect = true
        self.hasInit = true
        local stateInfo = HolyLandController:getInstance():getStateInfo()
        self.m_endTime = stateInfo.subEndTime/1000
	    self:update()
        self.ui.m_timeNode:setVisible(true)
    -- elseif subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_BATTLE then
    --     self.ui.m_attackBtn:setVisible(true)
    -- elseif subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_WAGEWAR or subState == NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_ACTIONPERIOD then
    --     if params.marchOutType == 2 then
    --         self.ui.m_attackBtn:setVisible(true)
    --     else
    --         self.ui.m_assembleBtn:setVisible(true)
    --     end
    -- else
           
    end

	self:initTableView()

    -- 从底部的编队按钮进入，没有指定要攻打的城，需要吧出征和集结按钮隐藏
    if params.selfNodeId then
        self.ui.m_assembleBtn:setVisible(false)
        self.ui.m_attackBtn:setVisible(false)
        self.ui.m_btnFormation:setVisible(true)

        self.ui.m_iconSpr:setSpriteFrame("shengyu_icon_guishu_lan.png")
        local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(params.selfNodeId)
        if cityStaticData then
            local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(params.selfNodeId)
            if buildingConfig and nodeCfg then
                local level = buildingConfig.level
                self.ui.m_powerLab:setString(" LV."..level.."  "..getLang(nodeCfg.name))
            end
        end
        local userData = HolyLandController:getInstance():getLordData()
        local cityDetailData = HolyLandController:getInstance():getCityDetail()
        if userData then
            local camp = userData.user.camp == 0 and "" or userData.user.camp
            self.ui.m_pLabeCamp:setString(camp)
        end
        --self.ui.m_btnFormation:setPositionX(220)
    elseif params.attactNodeId then --攻击城堡
        self.ui.m_attackBtn:setVisible(true)
        if params.marchOutType == 2 then
            self.ui.m_iconSpr:setSpriteFrame("shengyu_icon_guishu_lan.png")
        else
            self.ui.m_iconSpr:setSpriteFrame("shengyu_icon_guishu_hong.png")
        end
       
        local cityStaticData = HolyLandController:getInstance():getCityStaticDataById(params.attactNodeId)
        if cityStaticData then
            local buildingConfig = HolyLandController:getInstance():getConfigModel():getBuildingConfigById(cityStaticData.b)
            local nodeCfg = HolyLandController.getInstance():getConfigModel():getCityConfigByIndex(params.attactNodeId)
            if buildingConfig and nodeCfg then
                local level = buildingConfig.level
                self.ui.m_powerLab:setString("LV."..level.."  "..getLang(nodeCfg.name))
            end
			
        end
        local cityDetailData = HolyLandController:getInstance():getCitySDataById(params.attactNodeId)
        if cityDetailData then
            local camp = cityDetailData.camp == 0 and "" or cityDetailData.camp
            self.ui.m_pLabeCamp:setString(camp)
        end
        self.ui.m_timeNode:setVisible(true)
        local cityDetailData = HolyLandController:getInstance():getCityDetail()
        if cityDetailData then
             self.hasInit = true
             local battleTime = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config","san_army","k8")) * 60
             self.m_endTime = tonumber(cityDetailData.canWarCityTime)/1000 + battleTime
             self:update()
        end
    elseif params.assmebllNodeId  then --马车集结
        self.ui.m_assembleBtn:setVisible(true)
        self.m_timeDes = "53107872"
        self.ui.m_labelTitle:setString(getLang("53107873"))
        self.ui.m_soldier:setVisible(true)
        self.ui.m_timeNode:setVisible(true)
        -- self.ui.m_powerNode:setVisible(false)
        self.ui.m_iconSpr:setSpriteFrame("shengyu_icon_zhanli.png")
        --self.ui.m_powerLab:setString(" LV."..level.."  "..params.nodeId.."city")
        local declareWars = HolyLandController:getInstance().m_declareWars
        local lordData = HolyLandController:getInstance():getLordData()
        local key = string.format("%d_%d", lordData.user.nodeId, params.assmebllNodeId)
        if declareWars[key] then
            self.ui.m_soliderLab:setString(declareWars[key].assembleArmy)
            self.ui.m_powerLab:setString(CC_CMDITOA(declareWars[key].totalPower))
            self.hasInit = TreasureFamManager
            self.m_endTime = declareWars[key].endTime
        end
    end
    
    self.ui.m_pLabeCamp:enableOutline(cc.c4b(0, 0, 0, 255),2)
    if params.assmebllNodeId then
        self:updateCarriage()
    elseif params.selfNodeId then
        self:updateCityIcon(params.selfNodeId)
    elseif params.attactNodeId then
        self:updateCityIcon(params.attactNodeId)
    end

    -- local numLabel = cc.Label:createWithSystemFont(itemNum, "Helvetica", 22, cc.size(0.0,0))
	-- numLabel:setColor(cc.c3b(77, 37, 0))
	-- numLabel:setAnchorPoint(cc.p(1, 0.5))
	-- numLabel:setPosition(cc.p(nodeSize.width/2 - 20, 0))
	-- self:addChild(numLabel)


    if subState > NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD and subState < NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE then
        --self.ui.m_HhintLab:setString(getLang("53107824"))
    end
    return true
end

function HolyLandTeamsView:registerGuide()
    LuaScriptGuideController:getInstance():addUI("SanBattle_Army_Formation_Btn", self.ui.m_btnFormation)
end 

function HolyLandTeamsView:updateCarriage()
   self.ui.m_cityIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "hanshuang_icon_che.png"))
end

function HolyLandTeamsView:updateCityIcon(nodeId)
    local image = HolyLandController:getInstance():getCitySpriteById(nodeId)
    if image then
        self.ui.m_cityIcon:setSpriteFrame(image)
        local sz = self.ui.m_cityIcon:getContentSize()
        local preferredWidth = 479 * 0.8
        local preferredHeight = 389 * 0.8
        local sx = preferredWidth / sz.width
        local sy = preferredHeight / sz.height
        self.ui.m_cityIcon:setScale(math.min(sx, sy))
    end
end

function HolyLandTeamsView:updateSelectText()
    local text = ""
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            text = string.format("%s %d", text, i)
        end
    end
    local des = text == "" and getLang("53107804") or getLang("53107874")..text
    self.ui.m_pLabelTTF10:setString(des)
    -- if text == "" then
    --     self.ui.m_pLabelTTF10:setColor(cc.c3b(213,43,43))
    -- else
    --     self.ui.m_pLabelTTF10:setColor(cc.c3b(246,232,154))
    -- end
end

function HolyLandTeamsView:flipSelectedState(index)
    self.selectedState[index] = not self.selectedState[index]
    if not self:canQueueSelect(index) then
        self.selectedState[index] = false
    end
    self:updateSelectText()
    gNotifierCenter:trigger("selected_state_changed", self.selectedState)
end

function HolyLandTeamsView:setSingleSelect(index)
    if self:canQueueSelect(index) then
        self.selectedState = {}
        self.selectedState[index] = true
        self:updateSelectText()
        -- self.m_tableView:reloadData()
        gNotifierCenter:trigger("selected_state_changed", self.selectedState)
    end
end

-- 检测是否取消集结
function HolyLandTeamsView:checkCancleAssemble()
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(self.selectedId)

    if armyInfo.armyState == NB_BATTLE_MARCH_STATE.PENDING then
        return true
    end
    return false
end

function HolyLandTeamsView:onClickBtnBack()
    self:call("closeSelf")
end 

function HolyLandTeamsView:onMarchCallBack()
    self:call("closeSelf")
end

function HolyLandTeamsView:updateSanctuaryArmy()
   if self.m_tableView then 
       self.m_tableView:reloadData()
   end 
   
--    self:updateTitle()
end 
--刷新UI的方法
function HolyLandTeamsView:onEnter()
    gNotifierCenter:listen("sanctuaryArmy.getAllArmy", self.updateArmy, self)
    registerScriptObserver(self, self.onMarchCallBack, "sanctuaryArmy.march")
    gNotifierCenter:listen("queue_info.updated", self.updateSanctuaryArmy, self)
    gNotifierCenter:listen("push.sanctuary.fight.state", self.onCommissionStateChanged, self)
    self:registerGuide()
  

    --self.m_tableView:reloadData()
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
    HolyLandController:getInstance():getCmdManager():requsetSanctuaryArmy()
end 

function HolyLandTeamsView:onExit()
    unregisterScriptObserver(self, "sanctuaryArmy.march")
   
    gNotifierCenter:ignore("sanctuaryArmy.getAllArmy", self.updateArmy, self)
    gNotifierCenter:ignore("queue_info.updated", self.updateSanctuaryArmy, self)
    gNotifierCenter:ignore("push.sanctuary.fight.state", self.onCommissionStateChanged, self)
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end 



function HolyLandTeamsView:onCommissionStateChanged()
    local sub_stage = HolyLandController:getInstance():getCurSubStage()
    if sub_stage ~= NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD and sub_stage ~= NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE then
        self.ui.m_btnFormation:setEnabled(false)
    end

    if sub_stage > NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD and sub_stage < NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE then
       -- self.ui.m_HhintLab:setString(getLang("53107824"))
    end
end

function HolyLandTeamsView:update()
    if not self.hasInit then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        return
    end
    local curTime = getTimeStamp()    
    if curTime >= self.m_endTime then
        -- 结束
        self.hasInit = false
        --
		HolyLandController:getInstance():getCmdManager():requsetSanctuaryArmy()
        --self:call("closeSelf")
        self.ui.m_timeLab:setString(getLang(self.m_timeDes,"00:00:00"))
        return
    elseif curTime < self.m_endTime then
        -- 剩余时间
        self.ui.m_timeLab:setString(getLang(self.m_timeDes,format_time(self.m_endTime - curTime)))
    end
end

function HolyLandTeamsView:updateArmy(params)
    local data = params
    if #params == 0  and self.m_tableView ~= nil then
        self.m_tableView:reloadData()
    end
    
end

-- 出征
function HolyLandTeamsView:onAttackClicked()
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            if not self:checkQueueStateForMarch(i) then
                return
            end
        end
    end

    local selectedId = ""
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            selectedId = string.format("%s;%d", selectedId, i)
        end
    end
    if string.isNilOrEmpty(selectedId) then
        CCCommonUtilsForLua:call("flyText", getLang("53107834"))
        return
    end
    selectedId = selectedId:sub(2)
    print("selectedId =", selectedId)
    HolyLandController:getInstance():getCmdManager():reqMarch(self.m_params.attactNodeId, self.m_params.marchOutType, selectedId)
    self:call("closeSelf")
end

-- 检查编队是否符合出征要求
function HolyLandTeamsView:checkQueueStateForMarch(index)
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(index)
    if not armyInfo then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107826"))
        return false
    end
    if armyInfo.armyState ~= NB_BATTLE_MARCH_STATE.NONE then
        if armyInfo.armyState == NB_BATTLE_MARCH_STATE.MARCH then
            CCCommonUtilsForLua:call("flyText",  getLang("53107827"))
        elseif armyInfo.armyState == NB_BATTLE_MARCH_STATE.HELP then
            CCCommonUtilsForLua:call("flyText",  getLang("53107828"))
        elseif armyInfo.armyState == NB_BATTLE_MARCH_STATE.PENDING then
            CCCommonUtilsForLua:call("flyText", getLang("53107829"))
        elseif armyInfo.armyState == NB_BATTLE_MARCH_STATE.HEALING then
            CCCommonUtilsForLua:call("flyText", getLang("53107830"))
        elseif armyInfo.armyState == NB_BATTLE_MARCH_STATE.FIGHT_WAIT or armyInfo.armyState == NB_BATTLE_MARCH_STATE.FIGHT then
            CCCommonUtilsForLua:call("flyText", getLang("53107831"))
        elseif armyInfo.armyState == NB_BATTLE_MARCH_STATE.BACK then
            CCCommonUtilsForLua:call("flyText", getLang("53107832"))
        else
            CCCommonUtilsForLua:call("flyText", getLang("53107833"))
        end
        return false
    end
    return true
end

-- 编队
function HolyLandTeamsView:onFormationClicked()
    local subState =  HolyLandController:getInstance():getCurSubStage()
    if subState ~= NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD and subState ~= NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE and subState ~= NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READY and subState ~=NB_BATTLE_SUB_STAGE.NB_SUB_STAGE_READYDING then
         CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107824"))
        return
    end
    if table.isNilOrEmpty(self.selectedState) then
      
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107804"))
        return 
    end
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            print("onFormationClicked lastSelectedId =", i)
            local view = Drequire("game.holyland.ui.HolyLandBattleMainView"):create(i)
            PopupViewController:addPopupView(view)
        end
    end
end

-- 集结
function HolyLandTeamsView:onAssembleClicked()
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            if not self:checkQueueStateForAssemble(i) then
                return
            end
        end
    end

    local hasSelect = false
    for i=1,HolyLandController.ArmyMax do
        if self.selectedState[i] then
            HolyLandController:getInstance():getCmdManager():reqJoinAssemble(self.m_params.assmebllNodeId, i)
            hasSelected = true
        end
    end

    if not hasSelected then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107834"))
        return
    end

    self:call("closeSelf")
end

-- 检查编队是否符合集结要求
function HolyLandTeamsView:checkQueueStateForAssemble(index)
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(index)
    if not armyInfo then
        CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107835"))
        return false
    end
    if armyInfo.armyState ~= NB_BATTLE_MARCH_STATE.NONE then
        if armyInfo.armyState == NB_BATTLE_MARCH_STATE.PENDING then
            CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107836"))
        else
            CCCommonUtilsForLua:call("flyHint", "", "",getLang("53107837"))
        end
        return false
    end
    return true
end

function HolyLandTeamsView:initTableView()
    local y = self.ui.m_btnNode:getPositionY()
    local offset = self.ui.m_bottom:getPositionY() - 75 - 130--计算按钮跟bottom最上方的距离 适配list的高度
    local h = offset > 450 and 450 or 370 
    if self.ui.m_bottom:getPositionY() - 75 - h < 130 then
        h = 250
    end
    --local y = self.ui.m_infoList:getParent():getPositionY()
    self.ui.m_infoList:setContentSize(cc.size(self.ui.m_infoList:getContentSize().width,h))
    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_infoList:addChild(self.m_tableView)
    end
    local yy = self.ui.m_bottom:getPositionY() - 75 - h
    if yy > 130 then
        self.ui.m_btnNode:setPositionY(yy)
    else
        self.ui.m_btnNode:setPositionY(150)
    end
   
end 

function HolyLandTeamsView:tableCellAtIndex(tab, idx)
	local luaIdx = idx + 1

    local cell = tab:dequeueCell()
    if not cell then
        cell = HolyLandTeamCell:create()
		local function setSelect(index)
            if self.singleSelect then
                self:setSingleSelect(index)
            else
                self:flipSelectedState(index)
            end
        end
        cell:setClickedCB(setSelect)
      
    end
    cell:setData(luaIdx, self.selectedState)
    return cell
end

function HolyLandTeamsView:canQueueSelect(index)
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(index)
    if not armyInfo then
        return self.m_params.selfNodeId ~= nil
    end
    return armyInfo.armyState == NB_BATTLE_MARCH_STATE.NONE
end

function HolyLandTeamsView:numberOfCellsInTableView(tab)
    return HolyLandController.ArmyMax
end

function HolyLandTeamsView:cellSizeForTable(tab, idx)
    return 640, 155
end


--------------------BattleDragonSelectCell-----------------------
function HolyLandTeamCell:create()
    local view = HolyLandTeamCell:new()
    utils.getExtendClass( "Template_ui" ):create(view,"HolyLandTeamCell.ccbi",0,nil,true,nil)
	if view:initView() then
		return  view
	end 
    
   return nil 
end 

function HolyLandTeamCell:setClickedCB(func)
    self.m_selectDelegate = func
end 

function HolyLandTeamCell:setViewSelect(select)
    self.ui.m_pSelectSprite:setVisible(select)
end

function HolyLandTeamCell:initView()
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

 
    self.m_isFirst = true
    return true
end 

function HolyLandTeamCell:onEnter()
    gNotifierCenter:listen("selected_state_changed", self.updateSelectedStatus, self)
    
    --倒计时
    local queueData = HolyLandController.getInstance():getSelfQueueByIndex(self.m_index)
    if not queueData then
        return
    end
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))

    self:updateTime(0)
end

function HolyLandTeamCell:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
    gNotifierCenter:ignore("selected_state_changed", self.updateSelectedStatus, self)
end

function HolyLandTeamCell:updateSelectedStatus(selectedStatus)
    self.ui.m_pSelectSprite:setVisible(selectedStatus[self.m_index])
end

function HolyLandTeamCell:updateTime(dt)
    local now = getTimeStamp()
    local queueData = HolyLandController.getInstance():getSelfQueueByIndex(self.m_index)
    if self.m_endTime and now <= tonumber(self.m_endTime) then
        self.ui.m_timeLab:setString(format_time(tonumber(self.m_endTime) - now))
        local totalTime = self.m_endTime - self.m_startTime
        local elapsedTime = now - self.m_startTime
        local percent = elapsedTime / totalTime
        local count = math.floor(lerpForScalar(0, self.m_armyInfo.maxHp, percent) + 0.5)
        self.ui.m_pLabelArmyNum:setString(count.."/"..self.m_armyInfo.maxHp)

        local power = queueData.armyPowerNew - (1 - percent) * self.onlyArmyPower
        self.ui.m_powerLab:setString(CC_CMDITOA(power))
    else
        self.ui.m_timeNode:setVisible(false)
        local powerWithoutArmy = self.m_armyInfo.armyPowerNew - self.onlyArmyPower
        local currPower = powerWithoutArmy + self.onlyArmyPower * self.m_armyInfo.curHp / self.m_armyInfo.maxHp
        self.ui.m_powerLab:setString(CC_CMDITOA(currPower))
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function HolyLandTeamCell:cleanUI()
   self.ui.m_pNodeHeroIcon:removeAllChildren()
   self.ui.m_pNodeDragonIcon:removeAllChildren()
   self.ui.m_pNodeBookIcon:removeAllChildren()
   
   self.ui.m_pLabelHeroName:setString(getLang("169041"))
   self.ui.m_pLabelDragonName:setString(getLang("169040"))
   self.ui.m_pLabelBookName:setString(getLang("52512479"))

   self.ui.m_pLabelArmyNum:setString("0")

   self.ui.m_pLabelMarchTime:setVisible(false)
   self.ui.m_pLabelMarchTime:setString("")
end 

function HolyLandTeamCell:setHero(heroId)
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if (heroInfo and heroId ~= "") then
        local picName = heroInfo.pic
        
        --【Awen】英雄换装
        if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(heroId), "heroId")
            -- LuaController::getInstance()->fireEventRef("onHeroSkinEvent", "isHeroEquipSkin", &dict);
            require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

            local status = 0
            if (dict:objectForKey("isEquip")) then
                status = dict:valueForKey("isEquip"):intValue()
            end
            if(status == 1 and dict:objectForKey("skinId")) then
                picName = picName..dict:valueForKey("skinId"):getCString()
            end
        end

        picName = picName..".png"
        if (CCLoadSprite:call("getSF", picName) == nil) then
            picName = "hero_head_1.png"
        end

        local pic = CCLoadSprite:call( "createSprite", picName)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 72, true)

        self.ui.m_pNodeHeroIcon:addChild(pic)

        local title = CCCommonUtilsForLua:getPropById(heroId, "title")
        title = _lang(title)
        self.ui.m_pLabelHeroName:setString(title)
    end 
end 

function HolyLandTeamCell:setDragon(dragonId)
    if string.isNilOrEmpty(dragonId) then return end
    local dragonInfo = DragonController:call("getInstance"):call("getDragonInfoByDragonBaseId",dragonId)
    if dragonInfo ~= nil then
        local picName = dragonInfo:call("getHeadPic")
        local pic = CCLoadSprite:call( "createSprite", picName)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 72, true)

        self.ui.m_pNodeDragonIcon:addChild(pic)
       
        self.ui.m_pLabelDragonName:setString(_lang(dragonInfo:call("getName")))
    end 
end 

function HolyLandTeamCell:setBook(bookId)
    if bookId ~= "" then 
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("set_book_name_pic"), "action")
        dict:setObject(CCString:create(bookId), "battleBookUuid")
        dict:setObject(self.ui.m_pNodeBookIcon, "bookNode")
        self.ui.m_pNodeBookIcon:setScale(0.7)
        BattleBookCtl.getInstance():todoBattleBook(dict)
        self.ui.m_pLabelBookName:setString(dict:objectForKey("bookName"):getCString())
    end
end 

function HolyLandTeamCell:setArmys(armys)

end

function HolyLandTeamCell:setData(index, selectStatus)
    self.m_index = index
    local armyInfo = HolyLandController.getInstance():getSelfQueueByIndex(index)
    self.m_armyInfo = armyInfo
    self:cleanUI()
    self.ui.m_marchNode:setVisible(false)
    self.ui.m_timeNode:setVisible(false)

    if self.m_isFirst == true and index == 1 then
        LuaScriptGuideController:getInstance():addUI("SanBattle_Army_Formation_1", self.ui.m_pSelectSprite)
        self.m_isFirst = false
    end

    self.ui.m_powerLab:setString("0")
    self.onlyArmyPower = 0 -- 这个仅仅是兵的战力,不包括英雄、龙和战绩书
    if armyInfo then 
        local heroId = armyInfo.general and armyInfo.general.generalId or ""
        self:setHero(heroId)

        local dragonId = armyInfo.dragon and armyInfo.dragon.dragonId or -1
        self:setDragon(dragonId)

        local bookId = armyInfo.tacticsBook and armyInfo.tacticsBook.tacticsBookId or ""
        self:setBook(bookId)
        
        self.onlyArmyPower = self:calcQueueArmyPower()
        if armyInfo.armyPowerNew then
            local powerWithoutArmy = armyInfo.armyPowerNew - self.onlyArmyPower
            local currPower = powerWithoutArmy + self.onlyArmyPower * armyInfo.curHp / armyInfo.maxHp
            self.ui.m_powerLab:setString(CC_CMDITOA(currPower))
        end
        if armyInfo.armyState == NB_BATTLE_MARCH_STATE.HEALING then
            self.ui.m_timeNode:setVisible(true)
            self.m_endTime = tonumber(armyInfo.endTime)/1000
            self.m_startTime = tonumber(armyInfo.startTime)/1000
        elseif armyInfo.armyState ~= NB_BATTLE_MARCH_STATE.HEALING and armyInfo.armyState ~= NB_BATTLE_MARCH_STATE.NONE then
            self.ui.m_marchNode:setVisible(true)
        end
        --if armyInfo.armyState ~= NB_BATTLE_MARCH_STATE.HEALING then
            self.ui.m_pLabelArmyNum:setString(armyInfo.curHp.."/"..armyInfo.maxHp)
        --end
   end 
 
   self.ui.m_pSelectSprite:setVisible(selectStatus[index])
end

function HolyLandTeamCell:calcQueueArmyPower()
    local totalPower = 0
    local soldiers = string.split(self.m_armyInfo.soldiers, "|")

    local model = HolyLandController.getInstance():getConfigModel()
    for k,v in pairs(soldiers) do
        local data = string.split(v, ";")
        local powerInfo = model:getPowerById(data[1])
        totalPower = totalPower + tonumber(powerInfo.power) * tonumber(data[2])
    end
    return math.floor(totalPower)
end

function HolyLandTeamCell:onTouchBegan(x, y) 
    if (isTouchInside(self.ui.m_bg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end

function HolyLandTeamCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    local subState =  HolyLandController:getInstance():getCurSubStage()

    if  subState > NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCEPERIOD and subState < NB_BATTLE_SUB_STAGE.NB_SUB_BATTLE_TRUCE  and self.m_armyInfo == nil then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53107928"))
        return
    end
    if self.m_selectDelegate then
        self.m_selectDelegate(self.m_index)
    end
end

return HolyLandTeamsView