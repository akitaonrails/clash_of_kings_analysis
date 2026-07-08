--合服活动2022
local MergeServer2022Ctr = class("MergeServer2022Ctr")
local _MergeServer2022CtrInstance = nil
function MergeServer2022Ctr.getInstance()
    if  _MergeServer2022CtrInstance == nil then
        _MergeServer2022CtrInstance = MergeServer2022Ctr.new()
    end
    return _MergeServer2022CtrInstance
end
function MergeServer2022Ctr:ctor()
    self.actId = "57687"
end

function MergeServer2022Ctr:checkIcon()
    if not self:checkOpen() then
        return
    end
    self:tryCreateIcon(1)
    if table.isNilOrEmpty(self.mergeReward ) then
        self:reqRewardUI()
    end
end
--合服领奖界面
function MergeServer2022Ctr:reqRewardUI()
    utils.requestServer( 'new_bp.getData2', 
    {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
        self.mergeReward = tbl
        local  isEnd = self:getMergeReward()
        if not isEnd then
            self:tryCreateIcon(2)
        end
        self:getEvent('msg_MergeServer2022Ctr_reward'):emit()
    end ,nil)
end
--合服领奖
function MergeServer2022Ctr:reqReward()
    utils.requestServer( 'new_bp.receive', 
        {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
        --dump(tbl,"MergeServer2022Ctr:reqData----")
        if not table.isNilOrEmpty(tbl.rewards) then
            createTableFlyReward(tbl.rewards)
        end 
        self.mergeReward.receiveCount = tonumber(self.mergeReward.receiveCount) + 1
        self.mergeReward.dayReceive = "1"
        --检查领取是否消失
        local  isEnd = self:getMergeReward()
        if isEnd then
            self:tryDestroyIcon(2)
        end

    end ,nil)
end
function MergeServer2022Ctr:getMergeReward()
    local mergeReward = self.mergeReward
    local receiveCount = tonumber(mergeReward.receiveCount)
    local maxCount = tonumber(mergeReward.maxCount)
    local receiveTime = tonumber(mergeReward.receiveTime)/1000
    local dayReceive = mergeReward.dayReceive == "1"
    local endtime = receiveTime + 24*3600  
    local isCanReward = true
    local endtime = 0
    local isEnd = false
    if receiveCount <= maxCount and  not dayReceive then
        isCanReward = getTimeStamp() >=  receiveTime + 24*3600 
        if not isCanReward then
            endtime = receiveTime + 24*3600 
        end
    else
        isEnd = true
    end
    return isEnd,isCanReward ,endtime
end

function MergeServer2022Ctr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

--入口icon------------------------------------------------


function MergeServer2022Ctr:getIconConfig(type)
    local iconName = type == 1 and "game.activity.MergeServer2022.MergeServer2022Icon" or 
    "game.activity.MergeServer2022.MergeServer2022RewardIcon"
    return { iconName = iconName, iconType = 6, order = 4}
 end

function MergeServer2022Ctr:tryCreateIcon(type)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(type), eventType = "create"})
end

function MergeServer2022Ctr:tryDestroyIcon(type)
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(type), eventType = "destroy"})
end


function MergeServer2022Ctr:checkOpen()
    if isCrossServerNow() then return false end
    if not CCCommonUtilsForLua:isFunOpenByKey("combined_service_bp")  then 
       return false 
    end
    if not ActivityController.getInstance():isActivityOpenWithTime(self.actId) then
        return false
    end
    return true
end

function MergeServer2022Ctr:showPopview(type)
    if not self:checkOpen() then
        return
    end
   if type == 1 then
      local view = Drequire("game.activity.MergeServer2022.MergeServer2022View"):create()
      PopupViewController:addPopupInView(view)
   else
      local view = Drequire("game.activity.MergeServer2022.MergeServer2022Reward"):create()
      PopupViewController:addPopupInView(view)
   end
end
function MergeServer2022Ctr:purge()
    _MergeServer2022CtrInstance = nil
end
return MergeServer2022Ctr
