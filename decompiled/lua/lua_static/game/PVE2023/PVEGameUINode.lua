--pve 主ui
local PVEGameUINode = class("PVEGameUINode", cc.Layer)
local PVEGameUIEXP = class("PVEGameUIEXP", cc.Node)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local HP_BAR_WIDTH = 380
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PveTaskMgrIns = PveTaskMgr.getInstance()
function PVEGameUINode:ctor(size)
    self.size = size
    self.redPro = 0
    self.greenPro = 0
end
function PVEGameUINode:create(size)
    local view = PVEGameUINode.new(size)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES2Monster_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES2Monster2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS10_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVEMonsterIcon")
    CCLoadSprite:call("loadDynamicResourceByName", "PVEMonsterPic")
    CCLoadSprite:call("loadDynamicResourceByName", "PVEBuildIcon")
    CCLoadSprite:call("loadDynamicResourceByName", "PVEBuildPic")
    CCLoadSprite:call("loadDynamicResourceByName", "PveBattleReport_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PveAlliance_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES3_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4_2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "PVES4Monster_face")
    Drequire("game.PVE2023.PVEGameUINode_ui"):create(view, 0, size)
    if view:initNode() then
        return view
    end
end
function PVEGameUINode:initNode()
    self.ui.m_nodeUp:setVisible(CCCommonUtilsForLua:call("checkBeIphoneX"))
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_nodeDown:setPositionY(Cocos_iPhoneXBottomSpace)
        self.ui.m_nodeLog:setPositionY(  self.ui.m_nodeLog:getPositionY() + Cocos_iPhoneXBottomSpace)
    end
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
	touchLayer:setSwallowsTouches(true)

    tolua.cast(self.ui.m_clipRed, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_clipGreen, "cc.ClippingRectangleNode")
    self.pveReportMgr = PveReportMgr.getInstance()
    gNotifierCenter:listen(PveBattleReportEvents.ON_BATTLE_REPORT_DATA_BACK, self.setLog, self)
    gNotifierCenter:listen(PveTaskEvents.ON_TASK_RED_DOT_REFRESH, self.refreshTaskRedDot, self)
    gNotifierCenter:listen("PVEUserData_Update", self.refreshNode, self)
    gNotifierCenter:listen(PveBattleReportEvents.ON_DAILY_RECORD_DATA_BACK, self.setDailyRecordLog, self)
    self:initTxtAniConfig()
    self:setHpBarPro(self.ui.m_clipGreen, 0)
    self:setHpBarPro(self.ui.m_clipRed, 0)
    self:refreshNode()
    self:updateMarchNode()
    self.ui.m_searchBase:setVisible(false)
    return true
end

function PVEGameUINode:refreshNode(aniTbl)
    --兵种图标
    local picSpr = PVEDataCtl:getArmyTagIconById(PVEDataCtl:getArmyId())
    local sf1 = utils.getSafeSpriteFrame(picSpr, "blankFrame.png")
    self.ui.m_sprArmy:setSpriteFrame(sf1)
    self.ui.m_sprArmy:setScale(25 / self.ui.m_sprArmy:getContentSize().width)
    --头像
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local info_pic = playerInfo:getProperty("pic")
    local info_picVer = playerInfo:getProperty("picVer")
    local info_uid = playerInfo:getProperty("puid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local name = playerInfo:getProperty("name")
    local level = PVEDataCtl:getLevel()
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 70)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    self.ui.m_lbName:setString(name)
    self.ui.m_lbLv:setString(atoi(level))

    if not table.isNilOrEmpty(aniTbl) then
        for k, v in pairs(self.txtAniConfig) do
            local needAni = false
            for key, value in ipairs(aniTbl) do
                if value.key == k and value.add > 0 then
                    needAni = true
                    self:createTxtFlyAni(value.add, v, value.origin)
                end
            end
            if not needAni then
                v.cb()
            end
        end
    else
        --hp
        self:setHPBar()
        --exp
        self:setExp()
        --战力
        self.ui.m_lbZhanli:setString(CC_CMDITOA(atoi(PVEDataCtl:getPower())))
        --体力
        local nowAction = atoi(PVEDataCtl:getActionForce())
        local maxAction = atoi(PVEDataCtl:getMaxActionForceWithEffect())
        self.ui.m_lbTili:setString(nowAction .. "/" .. maxAction)
        self.ui.m_sprTili:setScaleX(math.min(1, nowAction/maxAction))
    end
    
    --日志
    self:setLog()
    self:setDailyRecordLog()
    self:setExploerPer()
end

function PVEGameUINode:adaptLogTxt(txt)
    if LuaController:call("getStringLength", txt) > 30 then
        txt = CCCommonUtilsForLua:call("subStrByUtf8", txt, 0, 30)
        txt = txt .. "..."
    end
    self.ui.m_lbLog:setString(txt)
end

function PVEGameUINode:setLog(data)
    local function show()
        local report_query = self.pveReportMgr:getBattleReportQuery()
        local curLog, logChangeTime = report_query:getLastReportLog()
        logChangeTime = atoi(logChangeTime)
        if not self.m_logChangeTime or logChangeTime > self.m_logChangeTime then
            -- self.ui.m_lbLog:setString(curLog)
            self:adaptLogTxt(curLog)
            self.m_logChangeTime = logChangeTime
            self.m_logTab = 1
        end
        if logChangeTime == self.m_logChangeTime then
            self.ui.m_newMailRedDot:setVisible(report_query:checkReceiveNewReport())
        end
    end
    if data and data.flushTime and  tonumber(data.flushTime)/1000 > getTimeStamp() then
        --延时刷新
        local delayTime =   tonumber(data.flushTime)/1000 - getTimeStamp()
        runTimeDelayFunc(self,show,delayTime)
        return
    end
    show()
end
function PVEGameUINode:setDailyRecordLog()
    local dailyRecordQuery = self.pveReportMgr:getDailyRecordQuery()
    local logData = dailyRecordQuery:getShowInGameUIData()
    local logChangeTime = atoi(logData.time)
    if not self.m_logChangeTime or logChangeTime > self.m_logChangeTime then
        local logType = atoi(logData.logType)
        local Handlers = self.pveReportMgr:getDailyRecordHandler()
        if Handlers and Handlers[logType] then
            local _,logTxt = Handlers[logType](logData)
            -- self.ui.m_lbLog:setString(logTxt)
            self:adaptLogTxt(logTxt)
            self.m_logChangeTime = logChangeTime
            self.m_logTab = 2
        end
    end
    if logChangeTime == self.m_logChangeTime then
        self.ui.m_newMailRedDot:setVisible(dailyRecordQuery:checkReceiveNewDailyRecord())
    end
end
--经验条,固定分成10份
function PVEGameUINode:setExp()
    local MAX_NUM = 10
    local curExp = PVEDataCtl:getExp()
    local maxExp = PVEDataCtl:getMaxExp()
    local perExp = maxExp / MAX_NUM
    local curNum = math.ceil(curExp / perExp)
    if not self.sprExp then
        self.sprExp = {}
    end
    for i = 1, curNum do
        if not self.sprExp[i] then
            local sprExp = CCLoadSprite:createSprite("PVE_EXP.png")
            sprExp:setSpriteWrapType(2)
            sprExp:setWrappingRect(cc.rect(0, 0, 63, 5))
            sprExp:setAnchorPoint(0, 0.5)
            self.ui.m_nodeEXP:addChild(sprExp)
            self.sprExp[i] = sprExp
            sprExp:setPositionX(64 * (i - 1))
        end
        self.sprExp[i]:setScaleX(1)
        self.sprExp[i]:setVisible(true)
    end
    local pro = curExp % perExp == 0 and 1 or (curExp % perExp) / perExp
    if self.sprExp[curNum] then
        self.sprExp[curNum]:setScaleX(pro)
    end
    if curNum >= MAX_NUM then
        return
    end
    for i = curNum + 1, MAX_NUM do
        if self.sprExp[i] then
            self.sprExp[i]:setVisible(false)
        end
    end
    self.ui.m_expBar:setScaleX(curExp/maxExp)
end

--血条
function PVEGameUINode:setHPBar()
    local curToops = PVEDataCtl:getCurToops()
    local hurtToops = PVEDataCtl:getHurtToops()
    local maxToops = PVEDataCtl:getMaxToops()

    local greenPro = curToops / maxToops
    local redPro = (curToops + hurtToops) / maxToops
    local bloodStr = ""
    if curToops == maxToops then
        bloodStr = curToops
    elseif hurtToops == maxToops then
        bloodStr = hurtToops
    else
        bloodStr = curToops.."/"..hurtToops
    end
    self.ui.m_lbBlood:setString(bloodStr)
    if self.greenPro ~= greenPro  then
       self:playBarAction(self.greenPro,greenPro,self.ui.m_clipGreen)
       self.greenPro = greenPro
    end
    if self.redPro ~= redPro then
       self:playBarAction(self.redPro,redPro,self.ui.m_clipRed)
       self.redPro = redPro
    end
   
end
function PVEGameUINode:setHpBarPro(bar,pro)
    local rect = bar:getClippingRegion()
    rect.width = HP_BAR_WIDTH * pro
    bar:setClippingRegion(rect)
end
function PVEGameUINode:playBarAction(startPro,endPro,bar)
	local time = math.abs( endPro - startPro ) * 1
	local action =   cc.ActionFloat:create(time,startPro,endPro,function ( pro )
          self:setHpBarPro(bar,pro)
	end)
	bar:stopAllActions()
	bar:runAction(action)
end
function PVEGameUINode:flyToHPBar(starWorldPos)
    if not starWorldPos then
        local realSize = cc.Director:getInstance():getIFWinSize()
        starWorldPos = cc.p(realSize.width/2,realSize.height/2)
    end
    if not self.hpPar then
        local node = cc.Node:create()
        for i = 1, 3 do
        	local path = string.format("Loading_%d", i)
        	local particle = ParticleController:call("createParticle", path)
            
        	node:addChild(particle)
        end
        self.hpPar = node
        self.ui.m_nodePro:addChild(node)
    end
    local startPos = self.ui.m_nodePro:convertToNodeSpace(starWorldPos) 
    self.hpPar:setVisible(true)
    self.hpPar:setPosition(startPos)
    
    local dis = cc.pGetDistance(cc.p(0, 0), startPos) 
    local time = dis/1000
    local moveto = cc.MoveTo:create(time, cc.p(0,0))
    local callFunc = cc.CallFunc:create(function ( ... )
        self.hpPar:setVisible(false)
        
    end)
    self.hpPar:stopAllActions()
    self.hpPar:runAction(cc.Sequence:create(moveto,callFunc))
end

function PVEGameUINode:setExploerPer(tbl)
    if not self.progressBar then
        self.progressBar = cc.ProgressTimer:create(CCLoadSprite:createSprite("PVE_ditushoujijindu.png"))
        self.progressBar:setType(kCCProgressTimerTypeRadial)
        self.progressBar:setPercentage(PVEDataCtl:getFogOpenPercent())
        self.progressBar:setScale(0.5)
        self.progressBar:setRotation(180)
        self.ui.m_nodeFogPer:addChild(self.progressBar)
        self.ui.m_lblFogPer:setString(PVEDataCtl:getFogOpenPercent() .. "%")
    else
        self.progressBar:setPercentage(PVEDataCtl:getFogOpenPercent())
        self.ui.m_lblFogPer:setString(PVEDataCtl:getFogOpenPercent() .. "%")
    end

    -- if tbl then
    --  if tbl.type == 1 then -- 自己解锁
    --     self:flyOpenFog()
    --  else
    --     self:flyOpenPar()
    --  end
    -- end
end

function PVEGameUINode:flyOpenFog()
    local instance = PVEMapController:call("getInstance")
    local selfIndex = instance:call("getSelfPointId")
    local parent = instance:call("getMapLayerPlayerPoint")
    local _targetPos =  instance:call("getViewPtByIndex",selfIndex)
    local _targetPos2 = parent:convertToWorldSpace(_targetPos);
    local showPos = self.ui.m_nodeFogAni1:convertToNodeSpace(_targetPos2)
    showPos = cc.p(showPos.x-60, showPos.y+140)
    local nodeAni = cc.Node:create()
    local sprAni = utils.getSafeSprite("PveFog_07.png", "blankFrame.png")
    nodeAni:addChild(sprAni)
    nodeAni:setPosition(cc.p(showPos.x, showPos.y))
    self.ui.m_nodeFogAni1:removeAllChildren()
    self.ui.m_nodeFogAni1:addChild(nodeAni)
    local scaleTo = cc.ScaleTo:create(0.5, 0.5)
    local moveTo = cc.MoveTo:create(0.5, cc.p(0, 0))
    local cb1 = function ()
        self:flyOpenPar()
        nodeAni:removeFromParent()
    end
    local cf1 = cc.CallFunc:create(cb1)

    local seq = {scaleTo, moveTo, cf1}
    nodeAni:runAction(cc.Sequence:create(unpack(seq)))
end

function PVEGameUINode:flyOpenPar()
    self.ui.m_nodeFogAni2:removeAllChildren()
    local cb1 = function ()
        local par1 = ParticleController:call("createParticle", "VIPGlow_3")
        self.ui.m_nodeFogAni2:addChild(par1)
    end
    local cf1 = cc.CallFunc:create(cb1)

    local cb2 = function ()
        self.ui.m_nodeFogAni2:removeAllChildren()
    end
    local cf2 = cc.CallFunc:create(cb2)

    local delay = cc.DelayTime:create(2.0)

    local seq = {cf1, delay, cf2}
    self.ui.m_nodeFogAni2:runAction(cc.Sequence:create(unpack(seq)))
end

function PVEGameUINode:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function PVEGameUINode:scheduleUpdate()
    local function updateFunc(dt)
        if tolua.isnull(self) == false then
            self:updateMarchNode()
        end
    end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateFunc, 0.2, false)
end

function PVEGameUINode:updateMarchNode()
    local instance = PVEMapController:call("getInstance")
    local myMarchSType = instance:call("getMyMarchType")--行军状态
    self.myMarchSType = myMarchSType
    local marchArriveTime = instance:call("getMyMarchArriveTime")
    local fightEndTime = instance:call("getMyMarchFightEndTime")
    local returnArriveTime = instance:call("getMyMarchReturnArrivalTime")
    local offsetTime = instance:call("getMyMarchOffsetTime")
    local currentTime = WorldController:call("getInstance"):call("getTime") + offsetTime
    local moveLeftTime = marchArriveTime - currentTime
    local fightLeftTime = fightEndTime - currentTime
    local returnLeftTime = returnArriveTime - currentTime
    local mType = instance:call("getMyMarchMType") --行军类型
    self.mType =  mType
    self.targetIndex = instance:call("getMyMarchTargetIndex")
    
    --myMarchType 0 出征、行军
    --myMarchType 1 占领、停留 战斗中
    --myMarchType 2 返回
    --myMarchType 3 初始化，空闲
    --myMarchType -1 没有行军状态
    local icon = "PVE_icon4"
    local leftTime = 0
    local dialog = ""
    if myMarchSType == PVEMapConst.MarchState.MARCH_STATE_START or myMarchSType == PVEMapConst.MarchState.MARCH_STATE_RETURN then
        --出征 或 返回
        --是否是集结
        local isTeam = mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE or mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE_JOIN
        icon = isTeam and "PVE_icon3" or "PVE_icon2"
        leftTime =  myMarchSType == 0 and moveLeftTime/1000 or returnLeftTime/1000
        dialog = leftTime <= 0 and myMarchSType == PVEMapConst.MarchState.MARCH_STATE_START and "52630564" or ""
    elseif myMarchSType == PVEMapConst.MarchState.MARCH_STATE_OCCUPY then
        leftTime = fightLeftTime/1000
        local isFight =  mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE or 
                       mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE_JOIN or
                       mType == PVEMapConst.MarchType.PVE_WORLD_FIGHT
        if isFight then
            --战斗
            icon = "PVE_icon5"
        end
        if  mType == PVEMapConst.MarchType.PVE_HEAL then
            --治疗
            icon = "PVE_icon6"
            dialog = leftTime > 0 and "" or "52630716" --已完成
        else
            if not isFight then
                dialog = "52630716"
            end
        end
        
    elseif myMarchSType == PVEMapConst.MarchState.MARCH_STATE_IDLE or myMarchSType == PVEMapConst.MarchState.MARCH_STATE_NONE then
        --52630023空闲中
        icon = "PVE_icon4"
        dialog = "52630023"
    end
    self.leftTime = leftTime
    self.ui.m_marchIcon:setSpriteFrame(CCLoadSprite:call("getSF", icon..".png"))
    local text = dialog ~= "" and getLang(dialog) or ""
    if leftTime > 0 then
        text = CC_SECTOA(leftTime)
    end
    self.ui.m_leftTime:setString(text)
    self.ui.m_marchIcon:removeAllChildren()
    if dialog == "52630716" and leftTime <=0 then -- 已完成
        for i = 0, 2 do
            local resName = string.format("QueueGlow_%d", i)
            local particle = ParticleController:call("createParticle", resName)
            if particle then
                particle:setPosition(ccp(40, 40)) 
                self.ui.m_marchIcon:addChild(particle)
            end
        end
    end
end
function PVEGameUINode:touchMarch()
    local instance = PVEMapController:call("getInstance")
    local selfIndex = instance:call("getSelfPointId")
    local point =  instance:call("getTilePtByIndex",selfIndex)
    instance:call("gotoTilePoint", point, false)
    
    if self.myMarchSType == PVEMapConst.MarchState.MARCH_STATE_START or self.myMarchSType == PVEMapConst.MarchState.MARCH_STATE_RETURN then
        --移动中需要 镜头跟随
        instance:call("setIsFollowMarch", true) 
    elseif self.myMarchSType == PVEMapConst.MarchState.MARCH_STATE_OCCUPY then
        local isFight =  self.mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE or 
                        self.mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE_JOIN or
                        self.mType == PVEMapConst.MarchType.PVE_WORLD_FIGHT
        if   (self.mType == PVEMapConst.MarchType.PVE_HEAL and self.leftTime  <= 0 )
            or (not isFight and self.leftTime  <= 0) then
            --治疗完成
             point =  instance:call("getTilePtByIndex",self.targetIndex)
            instance:call("openTileViewByPoint", point)                           
        end
    end
    LogController:sendBiEvent("PVEGameUITouch", {tag = "March"})
end
--跳转角色界面
function PVEGameUINode:onBtnClickRole()
    local childTable = self.ui.m_viewLayer:getChildren()
    if table.isNilOrEmpty(childTable) then
        local v_sz = self.ui.m_viewLayer:getContentSize()
        local content_node = Drequire("game.PVE2023.PVERole.PVERoleInfoView"):create(v_sz)
        self.ui.m_viewLayer:addChild(content_node)
        LogController:sendBiEvent("PVEGameUITouch", {tag = "Role"})
    end
end
--跳转装备界面
function PVEGameUINode:onBtnClickEquip()
    local v_sz = self.ui.m_viewLayer:getContentSize()
    local content_node = Drequire("game.PveEquipment.View.PveEquipmentBagView"):create(v_sz)
    self.ui.m_viewLayer:addChild(content_node)
    LogController:sendBiEvent("PVEGameUITouch", {tag = "Equip"})
end
--跳转背包界面
function PVEGameUINode:onBtnClickBag()
    local v_sz = self.ui.m_viewLayer:getContentSize()
    local content_node = Drequire("game.PVE2023.PveBag.PveBagView"):create(v_sz)
    self.ui.m_viewLayer:addChild(content_node)
    LogController:sendBiEvent("PVEGameUITouch", {tag = "Bag"})
end
--跳转联盟界面
function PVEGameUINode:onBtnClickAlliance()
    local v_sz = self.ui.m_viewLayer:getContentSize()
    local content_node = Drequire("game.PVE2023.PveAlliance.View.PveAllianceView"):create(v_sz)
    self.ui.m_viewLayer:addChild(content_node)
    LogController:sendBiEvent("PVEGameUITouch", {tag = "Kingdom"})
end
--跳转任务界面
function PVEGameUINode:onBtnClickTask()
    PveTaskMgrIns:showTaskView()
    LogController:sendBiEvent("PVEGameUITouch", {tag = "Task"})
end

--跳转缩略图
function PVEGameUINode:onBtnClickMiniMap()
    local view = Drequire("game.PVE2023.PVEMapPoint.PVEMiniMapView"):create()
    PopupViewController:addPopupInView(view)
    LogController:sendBiEvent("PVEGameUITouch", {tag = "MiniMap"})
end

-- 跳转搜索地图
function PVEGameUINode:onBtnClickSearch(pSender, event)
    local view = Drequire("game.PVE2023.PveSearch.View.PveSearchView"):create()
    PopupViewController:addPopupView(view)
end

function PVEGameUINode:onEnter()
    self:scheduleUpdate()
    gNotifierCenter:listen("PVE_HP_BAR_FLY_ACTION", self.flyToHPBar, self)
    gNotifierCenter:listen("PVERoleInfoView:updateView", self.setRoleInfo, self)
    gNotifierCenter:listen("PVEUpdateOpenFog", self.setExploerPer, self)
    registerScriptObserver(self, self.updateBagLimitItem, "msg_limit_time_tools_disppear")
end

function PVEGameUINode:onExit()
    self:unscheduleUpdate()
    gNotifierCenter:ignore("PVE_HP_BAR_FLY_ACTION", self.flyToHPBar, self)
    gNotifierCenter:ignore("PVEUpdateOpenFog", self.setExploerPer, self)
    unregisterScriptObserver(self, "msg_limit_time_tools_disppear")
end

function PVEGameUINode:onBtnClickLog(pSender, event)
    if utils.delayClickBtn(pSender, 0.1) then
        return
    end
    self.pveReportMgr:showBattleReportView(self.m_logTab)
    LogController:sendBiEvent("PVEGameUITouch", {tag = "Log"})
end

function PVEGameUINode:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function PVEGameUINode:onTouchBegan(x, y)
    if PopupViewController:call("getCurrViewCount") > 0 then
        return false
    end
    self:clearTipsNode()
    if touchInside(self.ui.m_touchHp, x, y) 
    or touchInside(self.ui.m_touchPower, x, y) 
    or touchInside(self.ui.m_touchAction, x, y)
    or touchInside(self.ui.m_touchExp, x, y)    
    or touchInside(self.ui.m_marchFrame, x, y)then
        return true
    end

    return false
end

function PVEGameUINode:onTouchMoved(x, y)

end

function PVEGameUINode:onTouchEnded(x, y)
    local data = {}
    if touchInside(self.ui.m_touchHp, x, y) then
        data = {
            title = "52630011",
            content = "52630012",
            extData = {
                {2, "52630013", PVEDataCtl:getMaxToops()},
                {2, "52630014", PVEDataCtl:getCurToops()},
                {2, "52630015", PVEDataCtl:getHurtToops()},
            }
        }
        
    elseif touchInside(self.ui.m_touchPower, x, y) then
        data = {
            title = "52630021",
            content = "52630022",
        }
    -- elseif touchInside(self.ui.m_touchAction, x, y) then
    --     data = {
    --         title = "52630007",
    --         content = "52630008",
    --         extData = {
    --             {2, "52630009", PVEDataCtl:getMaxActionForceWithEffect()},
    --             {2, "52630010", PVEMapCtl:getPVEConfig():getSettingConfig("action_force").k4},
    --             {2, "52630007", PVEDataCtl:getActionForce()},
    --         }
    --     }
    elseif touchInside(self.ui.m_touchExp, x, y) 
    or touchInside(self.ui.m_touchAction, x, y) then
        local MAX_NUM = 10
        local curExp = PVEDataCtl:getExp()
        local maxExp = PVEDataCtl:getMaxExp()
        local needExp = curExp >= maxExp and "∞" or maxExp
        data = {
            title = "52630016",
            content = "52630017",
            extData = {
                {2, "52630018", PVEDataCtl:getLevel()},
                {2, "52630019", needExp, true},
                {2, "52630020", curExp},
                {1, "52630007"},
                {3, "52630008"},
                {2, "52630009", PVEDataCtl:getMaxActionForceWithEffect()},
                -- {2, "52630010", PVEMapCtl:getPVEConfig():getSettingConfig("action_force").k4},
                {2, "52630043", PVEDataCtl:getActionForce()},
                {4, "52631510", PVEDataCtl:getNextForeTime()},
            }
        }
    elseif  touchInside(self.ui.m_marchFrame, x, y) then
        self:touchMarch()
        return
    end

    self:createTipsNode(x, y, data)
end

function PVEGameUINode:clearTipsNode()
    if self.tipsNode then
        self.tipsNode:removeFromParent()
        self.tipsNode=nil 
    end
end

function PVEGameUINode:createTipsNode(x, y, data)
    if not self.tipsNode then
        self.tipsNode = Drequire("game.PVE2023.PVERole.PVETouchTipsView"):create(data)
        self.ui.m_viewLayer:addChild(self.tipsNode)
        local newPos = self.ui.m_viewLayer:convertToNodeSpace(cc.p(x, y))
        local winsize = cc.Director:getInstance():getIFWinSize()
        local contentSize = self.tipsNode:getContentSize()
        local posX = newPos.x
        local posY = newPos.y - 25
        local offsetX = 0
        if posX < contentSize.width * 0.5 + 10 then
            offsetX = posX - (contentSize.width * 0.5 + 10)
            posX = contentSize.width * 0.5 + 10
        elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
            offsetX = posX - (winsize.width - (contentSize.width * 0.5 + 10))
            posX = winsize.width - (contentSize.width * 0.5 + 10)
        end
        self.tipsNode:setOffsetX(offsetX)
        self.tipsNode:setPosition(ccp(posX, posY))
        self.tipsNode:setVisible(true)
    end
end

function PVEGameUINode:initTxtAniConfig()
    local nodeTbl = {self.ui.m_touchExp,
                    self.ui.m_lbZhanli,
                    self.ui.m_nodePro,
                    self.ui.m_touchAction}

    local posTbl = {}
    for k, v in ipairs(nodeTbl)do
        local _targetPos = cc.p(nodeTbl[k]:getPosition())
        local _targetPos2 = nodeTbl[k]:getParent():convertToWorldSpace(_targetPos);
        posTbl[k] = self.ui.m_nodeTxtAni:convertToNodeSpace(_targetPos2)
    end

    self.txtAniConfig = {
        exp = {
            pos = posTbl[1], 
            numPic = "pve_blue_num_",
            icon = "pve_num_ani_bg_01",
            cb = function (origin, num)
                self:setExp()
            end
        },
        power = {
            pos = posTbl[2], 
            numPic = "pve_blue_yellow_",
            icon = "pve_zhanli_icon",
            cb = function (origin, num)
                self.ui.m_lbZhanli:setString(CC_CMDITOA(atoi(PVEDataCtl:getPower())))
            end,
            actionList = 1,
        },
        hp = {
            pos = posTbl[3], 
            numPic = "pve_blue_green_",
            icon = "pve_num_ani_bg_02",
            cb = function (origin, num)
                self:setHPBar()
                if origin == PVEMapConst.TROOP_CHANGE.TROOPS_ORIGIN_3 then
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630547", num))
                end
            end
        },
        action = {
            pos = posTbl[4], 
            numPic = "pve_blue_green_",
            icon = "PVE_tili",
            cb = function (origin, num)
                local nowAction = atoi(PVEDataCtl:getActionForce())
                local maxAction = atoi(PVEDataCtl:getMaxActionForceWithEffect())
                self.ui.m_lbTili:setString(nowAction .. "/" .. maxAction)
                self.ui.m_sprTili:setScaleX(math.min(1, nowAction/maxAction))
            end
        },
    }
end

function PVEGameUINode:createTxtFlyAni(num, aniConfig, origin)
    local numNode = self:createNumNode(num, aniConfig)
    self.ui.m_nodeTxtAni:addChild(numNode)
    local scaleTo = cc.ScaleTo:create(0.5, 1.5)
    local moveTo = cc.MoveTo:create(0.5, aniConfig.pos)
    local cb1 = function ()
        numNode:setVisible(false)
    end
    local cf1 = cc.CallFunc:create(cb1)
    local cb2 = function ()
        numNode:removeFromParent()
        aniConfig.cb(origin, num)
    end
    local cf2 = cc.CallFunc:create(cb2)

    local seq = {scaleTo, moveTo}
    if aniConfig.actionList == 1 then
        table.insert(seq, cf1)
        local actionList = self:getPowerAddAniList(num)
        table.append(seq,actionList)
    end
    table.insert(seq, cf2)
    numNode:runAction(cc.Sequence:create(unpack(seq)))
end

function PVEGameUINode:createNumNode(num, aniConfig)
    local node = cc.Node:create()
    local sprBg = utils.getSafeSprite("pve_num_ani_bg_03.png", "blankFrame.png")
    node:addChild(sprBg)
    local sprIcon = utils.getSafeSprite(aniConfig.icon .. ".png", "blankFrame.png")
    sprIcon:setScale(0.8)
    node:addChild(sprIcon)
    local numTbl = {}

    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    table.insert(numTbl, "add")

    for k=#numTbl, 1, -1 do
        local picName = string.format("%s%s.png", aniConfig.numPic, numTbl[k])
        local spr = utils.getSafeSprite(picName, picName)
        spr:setScale(0.5)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    sprIcon:setPositionX(-(#numTbl+1)*20/2-15)
    return node
end

function PVEGameUINode:getPowerAddAniList(num)
    local circleTime = 10 
    local actionList = {}
    local fN = atoi(PVEDataCtl:getPower())
    local oN = fN - num
    if num > 0 then
        local bN = math.floor(num/(circleTime+1))
        table.insert(actionList, cc.DelayTime:create(0.1))
        for k=1, circleTime do
            local callBack = function ()
                local str = k == circleTime and fN or oN + bN*k
                self.ui.m_lbZhanli:setString(CC_CMDITOA(str))
            end
            local callfunc = cc.CallFunc:create(callBack)
            table.insert(actionList, callfunc)
            table.insert(actionList, cc.DelayTime:create(0.1))
        end
    end
    return actionList
end

function PVEGameUINode:setRoleInfo(tbl)
    self.ui.m_sprRoleRedPot:setVisible(atoi(tbl.talent) > 0)
    self.ui.m_lblRoleRedPot:setString(atoi(tbl.talent))
end

function PVEGameUINode:refreshTaskRedDot()
    local taskQuery = PveTaskMgrIns:getTaskQuery()
    self.ui.m_taskRedDot:setVisible(taskQuery:checkRedDot())
end
function PVEGameUINode:updateBagLimitItem(ref)
    if not ref then
        return
    end
    --比对是否有限时道具消失
    local itemId = ref:getValue()
    --前后端当前时间无法精确一至，延迟2秒发送
    local function delayReq()
        require("game.PVE2023.PveBag.PVEBagCtl").getInstance():reqExpire(itemId)
    end
    runTimeDelayFunc(self, delayReq, 2)
end
return PVEGameUINode
