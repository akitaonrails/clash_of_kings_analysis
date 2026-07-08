--周年倒计时 控制类
local SevenYearCountDownCtl = class("SevenYearCountDownCtl")
local _SevenYearCountInstance = nil

function SevenYearCountDownCtl.getInstance()
    if not _SevenYearCountInstance then
        _SevenYearCountInstance = SevenYearCountDownCtl.new()
    end

    return _SevenYearCountInstance
end

function SevenYearCountDownCtl:ctor()
   self.actId = "57620"
   self.actDataXml = {}
   self.unLockAct = {}
    --活动描述表

    local _xmlData = CCCommonUtilsForLua:getGroupByKey("sevenYear_countDown_activity")
    for k,v in pairs(_xmlData or {}) do
       --{actId ,desc,name,adPic}
       self.actDataXml[v.actId] = v
    end
end


--主界面信息
function SevenYearCountDownCtl:reqData(successCallBack)
    utils.requestServer( 'festivalview.data', 
            {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
              
               self:parseData(tbl)
               if successCallBack then
                  successCallBack()
               end
            end ,nil)

end
function SevenYearCountDownCtl:parseData(tbl)
   -- dump(tbl,"SevenYearCountDownCtl:parseData------",10)
    --活动开始时间
    if tbl.startTime then
        self.startTime = tonumber(tbl.startTime) / 1000
    end
    --分享阶段结束时间点
    if tbl.shareEnd then
        self.shareEnd = tonumber(tbl.shareEnd) / 1000
    end
    --倒计时界面结束时间点
    if tbl.activityEnd then
        self.activityEnd = tonumber(tbl.activityEnd) / 1000
    end
    --今日剩余可分享次数
    if tbl.shareNum then
        self.shareNum = tonumber(tbl.shareNum) 
    end
    if tbl.activityInfo then
        self.activityInfo = string.split(tbl.activityInfo,";")
    end
    --宝箱相关信息
    if tbl.activityArray then
       self.reward = {}
       self.unLockActId = {}
       for i,v in ipairs( tbl.activityArray) do
          --index(int) 宝箱id ，activityId(String) 活动id，rewardId(String) 奖励id，
          --isUnLock(boolean) 宝箱是否到时间解锁了，true解锁了 false 未解锁，
          --isReward(boolean) 宝箱是否领奖, true已领奖 false未领奖
           local data = {index = tonumber(v.index),activityId = v.activityId,rewardId = v.rewardId,isUnLock = v.isUnLock == "1",isReward = v.isReward == "1"}
           table.insert(  self.reward,data)
           if data.isUnLock then
              table.insert(self.unLockActId,data.activityId)
           end
       end
    end
   CCSafeNotificationCenter:postNotification("SevenYearCountDown_refresh")
end
--分享
function SevenYearCountDownCtl:reqShare(successCallBack)
    utils.requestServer( 'festivalview.share', 
            {{"activityId",CCString:create(self.actId)}}, nil, function ( tbl )
               if tbl.shareNum then
                  self.shareNum = tonumber(tbl.shareNum)
               end
               if not table.isNilOrEmpty(tbl.rewardArray) then
                createTableFlyReward(tbl.rewardArray)
               end
               if successCallBack then
                  successCallBack()
               end
            end ,nil)
end
--领奖
function SevenYearCountDownCtl:reqReward(index,successCallBack)
    utils.requestServer( 'festivalview.reward', 
            {{"activityId",CCString:create(self.actId)},{"index",CCInteger:create(index)}}, nil, function ( tbl )
                if not table.isNilOrEmpty(tbl.rewardArray) then
                    createTableFlyReward(tbl.rewardArray)
                end
                index = index + 1
               if  self.reward[index] then
                   self.reward[index].isReward = true
               end
                if successCallBack then
                  successCallBack()
                end
               CCSafeNotificationCenter:postNotification("SevenYearCountDown_refresh")
             end ,nil)
end
function SevenYearCountDownCtl:getCurDay()
    if getTimeStamp() >= self.activityEnd then
        return -1
    end
    local day = (getTimeStamp() - self.shareEnd)/(24*60*60)
	local curDay = math.floor(day) + 1
    return curDay
end
function SevenYearCountDownCtl:clearLocalStr()
end
----主UI ICON----
function SevenYearCountDownCtl:checkIcon()
    --测试
    if self:isOpen() then
      self:tryCreateIcon()
      --前三天每日登录需要弹一次海报界面
      self:reqData(function()
         self:popPostView()
      end)
     
   end
end
--shoutab
function SevenYearCountDownCtl:popPostView()
    -- 城堡等级>=17
    local cityLv = FunBuildController:call("getMainCityLv")
    if cityLv < 17 then return end
    local now = getTimeStamp()
    if now < self.startTime then
        --活动未开始
        return 
    end 
    if now < self.shareEnd then
        --海报界面3天 每日登录只谈一次
        local day = (getTimeStamp() - self.startTime)/(24*60*60)
        local curDay = math.floor(day) + 1
        local localStr = table.concat({"isPopPostView",curDay,PlayerInfoController:getUid()})
        local ispop = cc.UserDefault:getInstance():getBoolForKey(localStr , false)
        if not ispop then
           local view = Drequire("game.SevenYearCountDown.SevenYearCountDownPost"):create()
           PopupViewController:addPopupView(view)
           cc.UserDefault:getInstance():setBoolForKey(localStr , true)
        end
    end
end

function SevenYearCountDownCtl:isOpen( ... )
   if isCrossServerNow() then return end
    --if DynamicResourceController2:call("checkDynamicResource", "TenKingdoms_face") == false then return end
    if CCCommonUtilsForLua:isFunOpenByKey("year_countdown") == false then return end

    local actObj = ActivityController:call("getActObj", self.actId) 
    if actObj then
        local now = getWorldTime()
        local startTime = actObj:getProperty("startTime")
        local endTime = actObj:getProperty("endTime")
        if startTime < now and now < endTime then
           return true
        end
    end
    return false
end

function SevenYearCountDownCtl:getIconConfig()
   return { iconName = "game.SevenYearCountDown.SevenYearCountDownIcon", iconType = 6, order = 2 }
end



function SevenYearCountDownCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SevenYearCountDownCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function SevenYearCountDownCtl:showPopView()
    --前3天海报界面  ，
    --海报倒计时结束周年导航界面
    --周年导航结束，显示汇总导航界面

    local now = getTimeStamp()
    if now < self.startTime then
        --活动未开始
        return 
    end 
    if now < self.shareEnd then
        --海报界面3天
        local view = Drequire("game.SevenYearCountDown.SevenYearCountDownPost"):create()
        PopupViewController:addPopupView(view)
    elseif now < self.activityEnd then
        --预告界面7天
        local view = Drequire("game.SevenYearCountDown.SevenYearCountDownGuide"):create()
        PopupViewController:addPopupInView(view)
    else
        --导航汇总界面
        local view = Drequire("game.SevenYearCountDown.SevenYearCountDownActPage"):create()
        PopupViewController:addPopupInView(view)
    end
    
end




function SevenYearCountDownCtl:purge()
    _SevenYearCountInstance = nil
end

return SevenYearCountDownCtl
