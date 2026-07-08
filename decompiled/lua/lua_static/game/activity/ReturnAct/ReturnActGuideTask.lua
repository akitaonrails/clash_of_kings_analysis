--回归活动引导任务
local ReturnActGuideTask = class('ReturnActGuideTask', PopupBaseView)
local returnActCtl = require("game.activity.ReturnAct.ReturnActCtl").getInstance()

function ReturnActGuideTask:create(isLoginPop)
    local view = ReturnActGuideTask.new(isLoginPop)
    CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
    Drequire("game.activity.ReturnAct.ReturnActGuideTask_ui"):create(view, 0,nil)
    if view:initView() then
        return view
    end
end

function ReturnActGuideTask:ctor(isLoginPop)
    self.isLoginPop = isLoginPop
end
function ReturnActGuideTask:initView()
    returnActCtl:setGuidePic(1,self.ui.m_nodeGuide)
    self:refreshUI()
    return true
end
function ReturnActGuideTask:refreshUI()
    self:registerTouch()
   
    self.ui.m_node1:setVisible(not returnActCtl.isGuideTaskFinish)
    self.ui.m_node2:setVisible(returnActCtl.isGuideTaskFinish)
    self.rewardId = returnActCtl.guideTaskReward
    
    self:getRewardBack()
end
function ReturnActGuideTask:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(false)
end

function ReturnActGuideTask:onTouchBegan( x,y )
    if not touchInside( self.ui.m_layerTouch, x, y) then
        return true
    end
    return false

end
function ReturnActGuideTask:onTouchEnded(x,y)
  
    if not  touchInside( self.ui.m_layerTouch, x, y) then
       self:onClickBtnQuit()
    end
end
function ReturnActGuideTask:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
        local rewardData = arrayToLuaTable(reward)
		if not table.isNilOrEmpty(rewardData) then
            self.ui:setTableViewDataSource("m_listTableView",rewardData)
        end
    end
end
function ReturnActGuideTask:onClickBtnGo()
    self:onClickBtnQuit()
    local goType =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info",  returnActCtl.guideTaskId, "task_go_type")
    local go =  CCCommonUtilsForLua:call("getPropByIdGroup",  "group_task_task_info",  returnActCtl.guideTaskId, "task_go")
    --前往永夜城"4","9990009"
    CCCommonUtilsForLua.jumpToTarget(goType,go)
end

function ReturnActGuideTask:onClickBtnQuit()
    PopupViewController:call("removePopupView", self)
    if self.isLoginPop then
        returnActCtl:getEvent('ReturnActIcon_palyAni'):emit()
    end
end

function ReturnActGuideTask:onEnter() 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function ReturnActGuideTask:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
  
end
return ReturnActGuideTask
