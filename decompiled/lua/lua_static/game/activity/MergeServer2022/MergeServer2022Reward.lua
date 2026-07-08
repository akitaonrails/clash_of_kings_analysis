--合服活动2022 奖励界面
local MergeServer2022Reward = class('MergeServer2022Reward', PopupBaseView)
local MergeServer2022Ctr = require("game.activity.MergeServer2022.MergeServer2022Ctr").getInstance()

function MergeServer2022Reward:create()
    local view = MergeServer2022Reward.new()
    CCLoadSprite:call("loadDynamicResourceByName", "activity_news")
    Drequire("game.activity.MergeServer2022.MergeServer2022Reward_ui"):create(view, 0,nil)
    if view:initView() then
        return view
    end
end

function MergeServer2022Reward:ctor()
   
end
function MergeServer2022Reward:initView()
    self:registerTouch()
    self.rewardId = MergeServer2022Ctr.mergeReward.rewardId
    self:getRewardBack()
    local _,isCanReward,endTime= MergeServer2022Ctr:getMergeReward()
    self.ui.m_btnReward:setEnabled(isCanReward)
    if endTime > 0 then
       utils.attachCDForLabel( self.ui.m_lbTime, endTime,{{func = function ()
            local _,isCanReward,endTime= MergeServer2022Ctr:getMergeReward()
            self.ui.m_btnReward:setEnabled(isCanReward)
            
		end}})
	end
    return true
end


function MergeServer2022Reward:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        end
     end
    
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(false)
end

function MergeServer2022Reward:onTouchBegan( x,y )
    if not touchInside( self.ui.m_layerTouch, x, y) then
        self:onClickClose()
        return true
    end
    return false

end

function MergeServer2022Reward:getRewardBack(ref)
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
function MergeServer2022Reward:onClickBtnReward()
    self.ui.m_btnReward:setEnabled(false)
    MergeServer2022Ctr:reqReward()
end

function MergeServer2022Reward:onClickClose()
    PopupViewController:call("removePopupView", self)
 
end

function MergeServer2022Reward:onEnter() 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function MergeServer2022Reward:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
  
end
return MergeServer2022Reward
