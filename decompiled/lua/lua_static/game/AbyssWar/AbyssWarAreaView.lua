

local AbyssWarAreaView = class("AbyssWarAreaView", function( )
	return PopupBaseView:create()
end)


local ACTION_TYPE = {
    NONE = 0,
    FIGHT = 1,
    SWEEP = 2,
}


function showPowerSpine(node,josn,atlas,flag)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    local _spineJson = _rootPath .. josn..".json"
    local _spineAtlas = _rootPath .. atlas..".atlas"

    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", flag)
           node:addChild(animationObj)
           --animationObj:setPosition(p)
           return animationObj
        end
    end

   return nil
end

local AbyssWarPointInfoView = class("AbyssWarPointInfoView",cc.Layer)


function AbyssWarAreaView:create(areaId,type)

    local view = AbyssWarAreaView.new()
    Drequire("game.AbyssWar.AbyssWarAreaView_ui"):create(view, 0)

	if view:initView(areaId,type) == false then
		return nil
	end
  	return view

end


function AbyssWarAreaView:ctor()
  
end

function AbyssWarAreaView:initView(areaId,type)

	 self.areaId = areaId
	 self.areaType = type
	 

    self.areaAllConfig = AbyssWarController:getInstance():getAbyssWarModle():getAbyssWarAreaConfig()
    
    self.m_areaConfig = self.areaAllConfig[tostring(self.areaId)][tostring(self.areaType)]

	 self:call("setModelLayerDisplay", false)
     self:call("setSwallowsTouches", true)
	 self:call("setNeedCheckUpperAllAtOneceListenner", true)
     self:call("setViewSwallowTouch", false)
     registerTouchHandler(self)

    -- self.winSize = cc.Director:getInstance():getIFWinSize()
    -- self:setContentSize(self.winSize)

	self.isTouch = false

    self.actionType = ACTION_TYPE.NONE
     local name =  AbyssWarController:getInstance():getAreaInfo(self.areaId).name
     self:setTitleName(getLang(name))-- 9

     self.ui.m_labelTitle:setString(getLang(name))

    
   
    return true
end


function AbyssWarAreaView:onBtnBattleReport()
	local view = Drequire("game.AbyssWar.AbyssWarBattleReport"):create(areadId)
	PopupViewController:addPopupView(view)
end 

function AbyssWarAreaView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	if  isTouchInside(self.ui.m_pNodeInfo, x, y) then
		return false
	end

	
    return true 
end


function AbyssWarAreaView:onTouchMoved(x, y)
     if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

--这里要发消息给控制器
function AbyssWarAreaView:onTouchEnded(x, y)
   if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
end 


function AbyssWarAreaView:getAreaMap(index,finishIndex,callBack)
    
    finishIndex = finishIndex or index
    return Drequire("game.AbyssWar.AbyssWarAreaMap"):create(index,self.m_areaConfig,callBack,finishIndex)
end 
function AbyssWarAreaView:setMapPoint(index)


   local callBack = function(type,data)
       
   end
   local finishIndex = AbyssWarController:getInstance().currAreaInfo.index
  
   local area_map = self:getAreaMap(index,finishIndex,callBack)
   self.ui.m_pMapNode:addChild(area_map)

   self.currAreaMap = area_map
end 
function AbyssWarAreaView:setChangeSpine(node,flag)
    node:stopAllActions()
    node:removeAllChildren()
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"

    local name  =  "sk_AbyssWar_change" 
    local _spineJson = _rootPath .. name..".json"
    local _spineAtlas = _rootPath .. name..".atlas"

    if cc.FileUtils:getInstance():isFileExist(_spineAtlas) and cc.FileUtils:getInstance():isFileExist(_spineJson) then
        local animationObj = IFSkeletonAnimation:call("create", _spineJson, _spineAtlas)
        if animationObj then
           animationObj:setToSetupPose()
           animationObj:setAnimation(0, "animation", false)
           node:addChild(animationObj)
           return animationObj
        end
    end

   return nil
end

function AbyssWarAreaView:getUiPoint(currIndex)
   local divMod =function (n, m)
        if m == 0 then
            error("除数不能为 0")  -- 避免除以 0 错误
        end
        local r = n % m  -- 余数（符号与 m 一致）
        local q = (n - r) / m  -- 商（整数）
        return q, r  -- 返回商和余数
    end

    local q,r = divMod(currIndex,10)
    
    return  r 
   
end 




function AbyssWarAreaView:stopJump()
    
    self:stopAllActions()
    self.currAreaMap:stopJump()
    AbyssWarController:getInstance().isSweep = false 
    
    
    AbyssWarController:getInstance():updateFightData()
    
   local index =  tonumber(AbyssWarController:getInstance().currAreaInfo.index)
   local area_map = self:getAreaMap(index,index,callBack)
   self:setPointInfoView(self.areaId, AbyssWarController:getInstance().currAreaInfo)
   
  
   if self.m_currArea ~= self.currArea then
        self.ui.m_pMapNode:removeAllChildren()
        self.ui.m_pMapNode:addChild(area_map)
        self.currAreaMap = area_map
   end
    
    self.currAreaMap:updateMapPoint(index)
   
    if self.actionType == ACTION_TYPE.SWEEP then
        local data ={}
        data.reward =  self.sweepReward
        data.dsIndex = AbyssWarController:getInstance().dsIndex
        data.currIndex = AbyssWarController:getInstance().currAreaInfo.index
        
        local view = Drequire("game.AbyssWar.AbyssWarBattleMop"):create(data)
        PopupViewController:addPopupView(view)
    end

   self.actionType = ACTION_TYPE.NONE


end 

function AbyssWarAreaView:isJumpSweepActon() --这个方法是检测到跳过之后自动暂停
     if (not AbyssWarController:getInstance().isSweep) and self.actionType == ACTION_TYPE.SWEEP then 
            -- self:stopJump()
            return true
     end
    return false
end 

function AbyssWarAreaView:jumpAreas(currArea)
            
    local tmpFinishIndex = math.min(currArea * 10,self.finishIndex)
    local tmpCurrIndex =  self.m_currArea == currArea and self.currIndx or (currArea -1) * 10 + 1
    local actionArea = self.currAreaMap
    local onJump = function(index)
        
        local data = AbyssWarController:getInstance().currAreaInfo
        tmpIndx = tostring(index)
        self:setPointInfoView(self.areaId,data,tmpIndx)
        
    end

    local complete = function()

        currArea = currArea + 1
        if currArea > self.m_finishArea then
            
            self:stopJump()
            return 
        else 
                
            local tIndex =  (currArea -1) * 10 + 1
            local targetArea = self:getAreaMap(tIndex,nil,nil)
            self.ui.m_pMapNode:addChild(targetArea)
            local cellBack = function()
                self.currAreaMap:stopJump()
                self.currAreaMap:removeFromParent()
                self.currAreaMap = targetArea
                self:jumpAreas(currArea)
            end

            self:setChangeSpine(self.ui.m_pNodeChange,false)
            self:switchLayerWithAnimation(self.ui.m_pMapNode,self.currAreaMap,targetArea,cellBack)
            --切换地图
        end
    end
    actionArea:jumpMapPoint(tmpCurrIndex,tmpFinishIndex,onJump,complete, self.actionType)
end 
    
function AbyssWarAreaView:fightCallbackUpdate()
     self.actionType = ACTION_TYPE.FIGHT
     self:callbackUpdate()
end 
function AbyssWarAreaView:callbackUpdate()
      
    
     self.currIndx = tonumber(AbyssWarController:getInstance().currAreaInfo.index)
     self.finishIndex =  tonumber (AbyssWarController:getInstance().fightResult.index) 

     self.m_currArea = AbyssWarController:getInstance():getPointInArea(self.currIndx)
     self.m_finishArea =  AbyssWarController:getInstance():getPointInArea(self.finishIndex)
     
    
      
      local jumpArea = function()

            local onJump = function(index)
                
                    local data = AbyssWarController:getInstance().currAreaInfo
                    data.index = tostring(index)
                    self:setPointInfoView(self.areaId,data)

                   if self:isJumpSweepActon() then
                        return
                   end
                
            end

            local complete = function()
                self:stopJump()
            end
            self.currAreaMap:jumpMapPoint(self.currIndx,self.finishIndex,onJump,complete, self.actionType)
      end 
       
    
      if self.m_currArea == self.m_finishArea then
          jumpArea()
      else 
         self:jumpAreas(self.m_currArea)
      end
end 

function AbyssWarAreaView:updateMapPoint(tbl)
	
    self:setMapPoint(tonumber(AbyssWarController:getInstance().currAreaInfo.index))
	self:setPointInfoView(self.areaId,AbyssWarController:getInstance().currAreaInfo)
    local power = AbyssWarController:getInstance().currAreaInfo.power or 0
	self.ui.m_pLabelPower:setString(CC_CMDITOA(power))
  
end 

--扫荡
function AbyssWarAreaView:onSweep(tbl)
    self.sweepReward = tbl.rewardArray or {}
    self.actionType = ACTION_TYPE.SWEEP
    self:callbackUpdate()
end 


--扫光特效 
function AbyssWarAreaView:spinePowerAction()
end 

function AbyssWarAreaView:fightNumAction()
end 



function AbyssWarAreaView:onEnter()
       UIComponent:call("showPopupView", 5)
    
      

    gNotifierCenter:listen("AbyssWar_Area", self.updateMapPoint, self)
    gNotifierCenter:listen("AbyssWar_CallBackUpdate", self.fightCallbackUpdate, self)
    gNotifierCenter:listen("AbyssWar_sweep", self.onSweep, self)
  
	AbyssWarController:getInstance():requestAreaData(self.areaId,self.areaType)
    
   -- registerScriptObserver(self, self.spinePowerAction, "Msg_Abysswar_Challenge_Effect")
   -- registerScriptObserver(self, self.fightNumAction, "Msg_Abysswar_Soldier_Effect")

  
end 

function AbyssWarAreaView:onExit()
    self:stopAllActions()
     UIComponent:call("showPopupView", 0)

    --  unregisterScriptObserver(self, "Msg_Abysswar_Challenge_Effect")
    -- unregisterScriptObserver(self, "Msg_Abysswar_Soldier_Effect")
	gNotifierCenter:ignore("AbyssWar_Area", self.updateMapPoint, self)
    gNotifierCenter:ignore("AbyssWar_CallBackUpdate", self.fightCallbackUpdate, self)
    gNotifierCenter:ignore("AbyssWar_sweep", self.onSweep, self)
end 

function AbyssWarAreaView:onJump()
      AbyssWarController:getInstance().isSweep = false
      self:stopJump()
end 


function AbyssWarAreaView:onClickBtnBack()
    if   AbyssWarController:getInstance().isSweep and  self.actionType == ACTION_TYPE.SWEEP then
        AbyssWarController:getInstance().isSweep = false
        self:stopJump()
        
    else
       	PopupViewController:call("goBackPopupView")
    end
end 

function AbyssWarAreaView:setPointInfoView(areaId,params)

	if not self.pointInfoView then 
		self.pointInfoView = AbyssWarPointInfoView:create(self)
		self.ui.m_pNodeInfo:addChild(self.pointInfoView)
	end 
	
	self.pointInfoView:refreshView(areaId,params)
end 


function AbyssWarAreaView:switchLayerWithAnimation(parentNode, currentLayer, targetLayer,callBack)

    -- 2. 初始化目标 Layer 状态（确保初始隐藏，避免重叠）
   
	local currentPosX, currentPosY = currentLayer:getPosition()

	local tagPosX, tagPosY = targetLayer:getPosition()
    
	--local    animType =   "slideUp"
	
	local duration = 1
    -- 3. 获取屏幕尺寸（用于滑动类动画的位置计算）
    local view_size = cc.Director:getInstance():getWinSize() --
    local winSize = {width = 640,height = 1336}
    --
    --cc.Director:getInstance():getWinSize()
    
    local offestY = 0
    --( winSize.height - view_size.height)/2 --这个便宜量
  
    if offestY <0 then 
        offestY = 0
    end 
    --cc.Director:getInstance():getWinSize()
    local screenWidth = winSize.width
    local screenHeight = winSize.height
  
	
    -- 4. 定义退出动画（当前 Layer 消失）和进入动画（目标 Layer 显示）
    local exitAction = nil  -- 当前 Layer 的退出动画
    local enterAction = nil -- 目标 Layer 的进入动画

    -- 根据动画类型创建对应 Action
     
    local targetAnchorPoint = targetLayer:getPositionY()
    local currentAnchorPoint = currentLayer:getPositionY()

  local x,y = self.ui.m_pNodeTop:getPosition()
        -- 下滑切换：当前 Layer 下滑退出，目标 Layer 从上方下滑进入
    exitAction =  cc.MoveTo:create(duration, cc.p(currentPosX, -y-offestY))
    
    --     cc.MoveTo:create(duration, cc.p(currentPosX, -y)),  -- 滑出下屏幕
    --     cc.FadeOut:create(1)
    -- )
    
    targetLayer:setPosition(cc.p(tagPosX, y + offestY))  -- 初始在上方屏幕外
    enterAction = cc.MoveTo:create(duration,  cc.p(tagPosX, tagPosY))  
    --  cc.Sequence:create(
    --     cc.FadeIn:create(1),
    --     cc.MoveTo:create(duration,  cc.p(tagPosX, tagPosY))  -- 滑到屏幕中心
    -- )
 
    -- 5. 动画结束回调：隐藏当前 Layer，确保目标 Layer 状态正常
    local finishCallback = cc.CallFunc:create(function()
       
        if callBack then 
            callBack()
        end 
    end)

    -- 6. 执行动画（当前 Layer 执行退出动画，目标 Layer 执行进入动画，最后执行回调）
    currentLayer:runAction(cc.Sequence:create(exitAction, finishCallback))
    targetLayer:runAction(enterAction)
end


---------------------AbyssWarAreaInfoView---------------------------

function AbyssWarPointInfoView:create(parent)
	  
    local view = AbyssWarPointInfoView:new()
	utils.getExtendClass( "Template_ui" ):create(view,"AbyssWarPointInfoView.ccbi",0,nil,true,{"onShowEnemy","onFight","onButtonInfo","onJump"})
	if view:initView(parent) then
		return  view
	end 
	
	return nil 
end  

function AbyssWarPointInfoView:initView(parent)
	registerTouchHandler(self)
	self.parent = parent
	self.itemArray = {}
    self:initRewardTable()
    
    local des =  AbyssWarController:getInstance():getAreaInfo().desc or ""
    self.ui.m_pLabelTTF3:setString(getLang(des))
    self.ui.m_pLabelSweep:setString(getLang("52793119"))
    self.ui.m_pLabelJump:setString(getLang("683811"))
	return true     
end 



function AbyssWarPointInfoView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    
	if  isTouchInside(self.ui.m_pSpriteBg, x, y) then
		return true
	end
    return false 
end

function AbyssWarPointInfoView:onTouchMoved(x, y)
     if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        
    end
end

function AbyssWarPointInfoView:onTouchEnded(x, y)

    
end 

function AbyssWarPointInfoView:onShowEnemy() --怪物配置比例
   self.ui.m_pNodeInfoView:removeAllChildren()
   local data = {}
    
   for k,v in pairs(self.configData.soldier_weight) do 
       local  arm = {}
       arm.soldier = v.soldier
       arm.weight = v.weight /self.configData.weightMax
       data[#data+1] = arm
   end 

   local view = Drequire("game.AbyssWar.AbyssWarArmysView"):create(data)
   self.ui.m_pNodeInfoView:addChild(view)
end 

function AbyssWarPointInfoView:onFight() --去战斗
    self.ui.m_pNodeInfoView:removeAllChildren()
   if  self.button_state  == 0 then 
		local view = Drequire("game.AbyssWar.AbyssWarFormationView"):create()
		PopupViewController:addPopupView(view)
   elseif self.button_state  == 1 then
        AbyssWarController:getInstance():requestSweep()
   end 
end 

function AbyssWarPointInfoView:onJump() --跳转
    self.parent:onJump()
end 
function AbyssWarPointInfoView:onButtonInfo() --详情
	--self.parent:onJump()
    AbyssWarController:getInstance().isSweep = true
    self.parent:onSweep()
    
end 
function AbyssWarPointInfoView:initRewardTable()

    if not self.m_tableRewardView then 
        self.m_tableRewardView = cc.TableView:create(self.ui.m_pNodeRewardList:getContentSize())
        self.m_tableRewardView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableRewardView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableRewardView:setDelegate()
        self.m_tableRewardView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableRewardView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_pNodeRewardList:addChild(self.m_tableRewardView)
    end 
	
end 


function AbyssWarPointInfoView:cellSizeForTable(tab, idx)

	return 90,80
end 

function AbyssWarPointInfoView:tableCellAtIndex(tab, idx)

	if idx >= #self.itemArray then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.itemArray[luaIndex]

	local cell = tab:dequeueCell()

	if not cell then
		cell = Drequire("game.AbyssWar.AbyssWarRewardItemCell"):create() --默认为0
	end

	cell:refreshCell(itemData)

	return cell

end 

function AbyssWarPointInfoView:numberOfCellsInTableView()
    return #self.itemArray
end 


function AbyssWarPointInfoView:refreshView(areaId,params,tmpIndex)
    self.areaId = areaId
    self.currIndex =  tmpIndex or (params.index or 0)
     
    self:unscheduleTime()
    self.tagTime = tonumber(params.failure_flush or 0) /1000
    if tonumber(params.failure_times) > 0   then 
        self.ui.m_pLabelFIghtNum:setString(getLang("2910520")..params.failure_times)
    else 
       
        if  self.tagTime > 0 then
            self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:updateTime(dt)
                end, 1, false))
            self:updateTime(0)
        end
    end 
	

    
	self.button_state = tonumber(params.button_state or 0)    
    
    
    local dataPoolMgr = LuaScriptGuideController:getInstance().sys.dataPoolMgr
    local step =  dataPoolMgr:getData("dy_Guide_Abysswar_finish") or 0

    if step == 0  then 
        self.button_state = 0
    end 

	self.configData = AbyssWarController:getInstance():getPointInfo(self.areaId,tostring(self.currIndex))
	Dprint("self.configData",self.configData)
    
    self.isFirstReward = tonumber(params.reward_state or 0) == 0
    self.ui.m_pLabelButtonName:setString( self.button_state == 0    and getLang("52793118") or getLang("52793119"))--52793125=去战斗 52793124=已战斗
	self.rewardId  =  self.isFirstReward and  self.configData.first_loot or self.configData.loot
	
	self:setReward()
    
    self.ui.m_pNodeEnenyIcon:removeAllChildren()
    local icon = CCLoadSprite:createSprite("head_"..self.configData.enemy_icon..".png")
    self.ui.m_pNodeEnenyIcon:addChild(icon)

	self.ui.m_pLabelRewardName:setString(self.isFirstReward and getLang("52793113") or getLang("52793114"))
	self.ui.m_pLabelPointName:setString(AbyssWarController:getInstance():getPointName(tonumber(self.currIndex)))
     

    local currPoint =  AbyssWarController:getInstance():getPointInfo(AbyssWarController:getInstance():getCurrAreadIdAndType(),self.currIndex)
    local enemuyPower =  currPoint.power or 0 
    self.ui.m_pLabelEnemyPower:setString(CC_ITOA_2K(tonumber(enemuyPower)))
  --  self.ui.m_pLabelEnemyPower:setString(CC_ITOA_2K(tonumber(111111111111111111)))
    local width = self.ui.m_pLabelEnemyPower:getContentSize().width + self.ui.m_pSpritePower:getContentSize().width/2 + 10
     self.ui.m_pNodePower:setPositionX(-width/2)

    local  buttonEnable = not ((self.button_state == 0 and tonumber(params.failure_times) <= 0) or (params.maxIndex == self.currIndex and self.button_state == 1)) 
   
    self.ui.m_pButtonFight:setEnabled(buttonEnable) 

    self.ui.m_pNodeJump:setVisible(self.button_state == 1 and AbyssWarController:getInstance().isSweep)

    self.ui.m_pNodeButton:setVisible(not AbyssWarController:getInstance().isSweep)
    self.ui.m_pNodeSweep:setVisible(AbyssWarController:getInstance().isSweep)
    
end


function AbyssWarPointInfoView:unscheduleTime()
    if  self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end 

function AbyssWarPointInfoView:updateTime()
     if not  self.tagTime then return end
	 local leftTime =  self.tagTime -  getTimeStamp()
	if leftTime > 0 then
        self.ui.m_pLabelFIghtNum:setString(getLang("52793117")..CC_SECTOA(leftTime))
	else

        self.ui.m_pLabelFIghtNum:setString(getLang("52793117")..CC_SECTOA(leftTime))
         self:unscheduleTime()
        -- body
	end
end 

function AbyssWarPointInfoView:updateTable(rewardData)
	if not table.isNilOrEmpty(rewardData) then
        self.itemArray = rewardData
        self.m_tableRewardView:reloadData()
	end
end 
function AbyssWarPointInfoView:setReward()

	local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))

	local localRewardId = tostring(self.rewardId)
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if localRewardId and localRewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData",localRewardId)
                local rewardData = arrayToLuaTable(reward)
		        self:updateTable(rewardData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rewardData = arrayToLuaTable(reward)
		 self:updateTable(rewardData)
    end

end 

function AbyssWarPointInfoView:updateViewBySweep(tbl)
    
    self.ui.m_pNodeButton:setVisible(not AbyssWarController:getInstance().isSweep)
    self.ui.m_pNodeSweep:setVisible(AbyssWarController:getInstance().isSweep)
    
     self.ui.m_pSpriteSweep:stopAllActions()
    if  AbyssWarController:getInstance().isSweep then 
        self:sweepAction()
    end
   
    -- self.actionType = ACTION_TYPE.SWEEP
   
end 


function AbyssWarPointInfoView:sweepAction()
    self.ui.m_pSpriteSweep:stopAllActions()
    local rotateAction = cc.RotateBy:create(0.01, 1)
    local rotateAction1 = cc.RepeatForever:create(rotateAction)
    self.ui.m_pSpriteSweep:runAction(rotateAction1)
    
    
end 

function AbyssWarPointInfoView:addSpine()
  local ani = showPowerSpine(self.ui.m_pLabelFIghtNum,"sk_fightNum_effect","sk_fightNum_effect",false)
  if ani then
    ani:setScale(0.3)
    ani:setPosition(cc.p(50,12))
  end
end 
function AbyssWarPointInfoView:onEnter()
     gNotifierCenter:listen("AbyssWar_sweep", self.updateViewBySweep, self)
     registerScriptObserver(self, self.addSpine, "Msg_Abysswar_Challenge_Effect")
      
      LuaScriptGuideController:getInstance():addUI("Abysswar_Enemy_Btn", self.ui.m_pButtonEnemy)
      LuaScriptGuideController:getInstance():addUI("Abysswar_Battle_Btn", self.ui.m_pButtonFight)
      
       LuaScriptGuideController:getInstance():push("54073584")
   --registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
end 

function AbyssWarPointInfoView:onExit()
    self:unscheduleTime()
    gNotifierCenter:ignore("AbyssWar_sweep", self.updateViewBySweep, self)
    AbyssWarController:getInstance().isSweep = false
    registerScriptObserver(self,"Msg_Abysswar_Challenge_Effect")

   --  unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
end 

return AbyssWarAreaView