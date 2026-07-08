--集结功能

local FactionAdventureTaskView = class('FactionAdventureTaskView', function()
    return PopupBaseView:create()
end)
local ccud = cc.UserDefault:getInstance()

-- local FactionAdventureTaskView = class('FactionAdventureTaskView', function()
--     return CCLayer:create()
-- end)


function FactionAdventureTaskView:create(params)

    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    CCLoadSprite:call("loadDynamicResourceByName", "adventureTask_face")
    
    local view = FactionAdventureTaskView.new()
    Drequire("game.NewWorld.FactionAdventureTaskView_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function FactionAdventureTaskView:initView(params)
    
    self:call("setModelLayerOpacity", 0)
    self.ui.m_pLabelTittle:setString(getLang("52660401")) -- 奇遇诏令
    self.ui.m_pLabelTTF7:setString(getLang("52660403")) -- 任务奖励
    self.ui.m_pLabelTTF11:setString(getLang("52660404")) -- 本轮所有参与纷争的领主可获得
  
    
    self.config =  params.config
    
    
    local name  =  getLang(self.config.taskName)
    self.ui.m_pLabelName:setString(getLang("52660402",name)) --王国任务：{0}
    
    self.ui.m_pNodeImg:removeAllChildren()
    
    local  picName = string.find(self.config.taskImage,".png") and self.config.taskImage or  self.config.taskImage..".png"
    local pic = CCLoadSprite:createSprite(picName)

      self.ui.m_pNodeImg:addChild(pic)
      self.ui.m_pLabelDes1:setString(getLang(self.config.ImageDes))
       

      local param = params.triggerParam
      if self.config.taskDes == "52660411" or self.config.taskDes == "52660412"  then 
        param = "#"..params.triggerParam
      end

      if self.config.complete_condition == "1" then 
        local num = tonumber(param) + tonumber(params.target)
        self.ui.m_pLabelDes2:setString(getLang(self.config.taskDes,num))
      else 
        self.ui.m_pLabelDes2:setString(getLang(self.config.taskDes,param,params.target))
      end 
      
      self.ui.m_pSpriteFinsh:setVisible(params.status == "1")
     
  
     self.endTime  =   math.ceil(tonumber(params.endTime or 0)  / 1000)  
     

     self.rewardId = params.reward or self.config.reward

  
    self:touchLayerRegister()
    return true
end



function FactionAdventureTaskView:openSchedule()

    local nowTime = getTimeStamp()
    if not self.v_scheduleId and self.endTime > nowTime  then
        self.m_leftTime = self.endTime - nowTime
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
        self:updateTime(1)
    end
end 
 
function FactionAdventureTaskView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function FactionAdventureTaskView:onCloseBtn( ... )
    
    self:closeAction()
end

function FactionAdventureTaskView:onEnter()
    registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
    self:setReward(self.rewardId)
    self:openSchedule()
end 


function FactionAdventureTaskView:onExit()
    unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
    self:closeSchedule()
end 


function FactionAdventureTaskView:updateTime(dt)

	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - 1

        local time = CC_SECTOA(self.m_leftTime)
		self.ui.m_pLabelTime:setString(time)
	end
	if self.m_leftTime <= 0 then
        self.ui.m_pLabelTime:setString(getLang("4249604"))
	end
end 

function FactionAdventureTaskView:setReward(rewardId)

    --GlobalData:call("requestRewardData", rewardId)
    local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        for _,rewardInfo in pairs(rewardData) do
            rewardInfo["scale"] = 0.72
            rewardInfo["iconWidth"] = 100
            rewardInfo["posy"] = 89
        end
		self.ui:setTableViewDataSource("m_rewardList", rewardData)
	else
		GlobalData:call("requestRewardData", rewardId)
	end
end

function FactionAdventureTaskView:refreshData()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        for _,rewardInfo in pairs(rewardData) do
            rewardInfo["scale"] = 0.72
            rewardInfo["iconWidth"] = 100
            rewardInfo["posy"] = 89
        end
		self.ui:setTableViewDataSource("m_rewardList", rewardData)
    end 
end 

function FactionAdventureTaskView:closeAction()

    local savekey = "Adventure_"..utils.getSelfUid().."_".. self.config.id 
      
    local  isView =  ccud:getBoolForKey(savekey,false)
    
    if not isView then  
        local scaleTo = cc.ScaleTo:create(0.5,0)
        local callFunc = cc.CallFunc:create(function ( ... )
                -- body
                 self:stopAllActions()
                 self:call("closeSelf")
                 gNotifierCenter:trigger("closeAdventureView") --购买记录
        end) 
        local sequence = cc.Sequence:create(scaleTo,callFunc)
        self.ui.m_pNodeRoot:runAction(sequence)
    else 
        self:call("closeSelf")
    end 
    
   
    --self:runAction(sequence)
end 

function FactionAdventureTaskView:touchLayerRegister()
    -- body
    local function touchHandle(eventType, x, y )
		return true 
	end
	self.ui.m_pLayerTouch:registerScriptTouchHandler(touchHandle)
	self.ui.m_pLayerTouch:setTouchEnabled(true)
	self.ui.m_pLayerTouch:setSwallowsTouches(true)
end


return FactionAdventureTaskView