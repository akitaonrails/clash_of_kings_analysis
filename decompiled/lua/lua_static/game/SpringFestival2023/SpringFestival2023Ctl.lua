--2023 春节主题页
local LOCAL_SPRING_FESTIVAL_2023_GUIDE = "SpringFestival2023_guide"--春节主题页是否播放过子活动引导
local LOCAL_SPRING_FESTIVAL_2023_DATE = "SpringFestival2023_Date"--每日首次进入主题页时间
local LOCAL_SPRING_FESTIVAL_2023_SUB_DATE = "SpringFestival2023_Sub_Date"--每日首次进入开启活动
local SpringFestival2023Ctl = class("SpringFestival2023Ctl")
local _SpringFestival2023CtlInstance = nil
local SpringFestival2023Config = Drequire("game.SpringFestival2023.SpringFestival2023Config")
function SpringFestival2023Ctl.getInstance()
    if not _SpringFestival2023CtlInstance then
        _SpringFestival2023CtlInstance = SpringFestival2023Ctl.new()
    end
    return _SpringFestival2023CtlInstance
end
function SpringFestival2023Ctl:ctor()
  
    self.data = {}
    --gNotifierCenter:listen("msg_send_checkBPScore_ret", self.handleCheckBPScoreRet, self)
end
function SpringFestival2023Ctl:getConfig()
    if not self.config then
        self.config = require("game.SpringFestival2023.SpringFestival2023Config"):create()
    end
    return  self.config
end

function SpringFestival2023Ctl:reqUIData()
    local actId = self:getConfig():getActId()
    utils.requestServer( 'spring_festival_2024.getData', 
    {{"activityId",CCString:create(actId)}}, nil, function ( tbl )
        self:updateData(tbl)
       gNotifierCenter:trigger("msg_SpringFestival2023_refresh")
    end ,nil) 
end
function SpringFestival2023Ctl:getData()
    return  self.data
end
function SpringFestival2023Ctl:updateData(tbl)
    dump(tbl,"SpringFestival2023Ctl:updateData-----")
    local data =  self.data
    if tbl.eventId then
        --正在进行的事件id
        data.eventId = tbl.eventId
    end
    if tbl.freeCount then
        --免费次数
        local freeCount = tonumber(tbl.freeCount or 0)
        freeCount =  math.max( freeCount,0)
        data.freeCount = freeCount
    end
    if tbl.nowGrid then
        --当前所在格子
        data.nowGrid = tonumber(tbl.nowGrid or 0)
    end
    if tbl.restoreTime then
        --是上次消耗骰子的时间戳
        data.restoreTime = tonumber(tbl.restoreTime or 0)/1000
    end
    if tbl.taskObj then
        --正在进行的任务
        data.taskObj = tbl.taskObj
    end
    if  tbl.rollNum then
         --摇骰子数
        data.rollNum = tonumber(tbl.rollNum)
    end
    if tbl.score then
        --积分
        data.getScore = tonumber(tbl.score) - (data.score or 0)
        data.score = tonumber(tbl.score)
        
    end
    if tbl.multMark then
        data.mulMark = tonumber(tbl.multMark)
    end
    -- 每日当前积分
    if tbl.dailyScore then
        data.dailyScore = tonumber(tbl.dailyScore)
    end
    -- 每日目标积分
    if tbl.dailyTargetScore then
        data.dailyTargetScore = tonumber(tbl.dailyTargetScore)
    end
    -- 每日奖励
    if tbl.daily_rewardId then
        data.daily_rewardId = tbl.daily_rewardId
    end
    -- 每日领奖状态 0 未领 1已领
    if tbl.dailyRewardState then
        data.dailyRewardState = tbl.dailyRewardState
    end
    self:checkPassGridEvent(tbl)
    -- local ret = self:getConfig():checkUseNewActCfg()
    -- if ret and tonumber(ret) == 1 then
    --     self:checkPassGridEvent(tbl)
    -- end
end

function SpringFestival2023Ctl:checkPassGridEvent(tbl)
    local xmlData = luaXmlController:getGroupByKey("spring_festival_main_grid")
    local tab = {}
    for k,v in pairs(xmlData) do
        local key = "extraReward_"..v.gridId
        if tbl[key] then
            print(#tbl[key] ," my log len = ")
            print("my log ===============")
            if tbl[key] and #tbl[key] > 0 then
                local tblKey = tbl[key]
                tab[v.gridId] = tbl[key]
                self.data.rewardPassArray = tab
                --self.data.rewardArray = tbl[key]
                --self.data.passRewardIndex = v.gridId
            end
        end
    end
end

function SpringFestival2023Ctl:reqDice(itemId)
    local actId = self:getConfig():getActId()
    local param = {{"count",CCInteger:create(1)},{"activityId",CCString:create(actId)}}
    if itemId then
        table.insert(param,{"itemId",CCString:create(itemId)})
    end
    utils.requestServer( 'spring_festival_2024.playDice', 
    param, nil, function ( tbl )
        if tbl.arrays then
            local data =  tbl.arrays[1]
            self:updateData(data)
        end
        if tbl.rewardArray then
            self.data.rewardArray = tbl.rewardArray
        end
        if tbl.extraReward then
            self.data.extraReward = tbl.extraReward
        end
       gNotifierCenter:trigger("msg_SpringFestival2023_Dice")
    end ,nil) 
end 
--领奖
function SpringFestival2023Ctl:reqEventReward(eventId)
    local actId = self:getConfig():getActId()
    utils.requestServer( 'spring_festival_2024.receiveTask', 
    {{"eventId",CCString:create(eventId)},{"activityId",CCString:create(actId)}}, nil, function ( tbl )
         self:updateData(tbl)
         if tbl.rewardArray then
            createTableFlyReward(tbl.rewardArray)
         end
         gNotifierCenter:trigger("msg_SpringFestival2023_play_get_score")
         gNotifierCenter:trigger("msg_SpringFestival2023_refresh")
    end ,nil) 
end 

-- 每日奖励领奖
function SpringFestival2023Ctl:reqDailyReward(callBack)
    local actId = self:getConfig():getActId()
    utils.requestServer( 'spring_festival_2024.receiveReward', 
    {{"activityId",CCString:create(actId)}}, nil, function ( tbl )
         self:updateData(tbl)
         if tbl.rewards then
            createTableFlyReward(tbl.rewards)
         end
         if callBack then
            callBack()
         end
         gNotifierCenter:trigger("msg_SpringFestival2023_refresh")
    end ,nil) 
end

--使用跳过道具
function SpringFestival2023Ctl:reqEventUseSpecItem(eventId)
    local actId = self:getConfig():getActId()
    utils.requestServer( 'spring_festival_2024.itemComTask', 
    {{"eventId",CCString:create(eventId)},{"activityId",CCString:create(actId)}}, nil, function ( tbl )
        self:updateData(tbl)
         gNotifierCenter:trigger("msg_SpringFestival2023_useSpecItem")
    end ,nil) 
end

--获得数据状态
function SpringFestival2023Ctl:getConfigState(config)
    --0 未开始 1 进行中 2 已结束
	local now = getTimeStamp()
	local startTime = self:getTime(config.start)
	local endTime = config["end"] and self:getTime(config["end"])
  
	if now < startTime then
        --没开始
        return 0,startTime
    elseif now < endTime or endTime == nil then
        --1 进行中
        return 1,endTime
    else
        --2 已结束
        return 2
    end
end
function SpringFestival2023Ctl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end
function SpringFestival2023Ctl:setLocalisPlayGuide(id,is)
    local key = LOCAL_SPRING_FESTIVAL_2023_GUIDE..PlayerInfoController:getUid()..id
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
    end
end
function SpringFestival2023Ctl:getLocalisPlayGuide(id)
    local key = LOCAL_SPRING_FESTIVAL_2023_GUIDE..PlayerInfoController:getUid()..id
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end

--当天是否是首次进入主题页
function SpringFestival2023Ctl:isDayFirstEnter()
    local key = LOCAL_SPRING_FESTIVAL_2023_DATE..PlayerInfoController:getUid()
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "")  
    if value ~= date then
        cc.UserDefault:getInstance():setStringForKey(key, date) 
        return true
    end
    return false
end
--记录当天首次进入子活动时间
function SpringFestival2023Ctl:setLocalDayEnterSubActTime(actID)
    local key = LOCAL_SPRING_FESTIVAL_2023_SUB_DATE..PlayerInfoController:getUid()..actID
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "")  
    if value ~= date then
        cc.UserDefault:getInstance():setStringForKey(key, date) 
    end
end
--当天首次进入子活动
function SpringFestival2023Ctl:getLocalIsDayEnterSubAct(actID)
    local key = LOCAL_SPRING_FESTIVAL_2023_SUB_DATE..PlayerInfoController:getUid()..actID
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "") 
    return date ~= value
end
function SpringFestival2023Ctl:getRestoreTime()
    
    local lastTime = self.data.restoreTime
    if lastTime == 0 then
        return 0
    end
    local actId = self:getConfig():getActId()
    --每日最大存储上限数量
    local para1 = self:getConfig():getDayMaxDice()
    local nowDiceNum = self.data.freeCount
    if nowDiceNum >= para1 then
        return 0
    end
    local now = getTimeStamp()
    --para2自动恢复1个活动道具的时间 秒
    local para2 = self:getConfig():getRestoreDiceTime()
    local time = math.max(0,now - self.data.restoreTime)
    local getNum = math.ceil(time/para2)
    local restoreTime = now + getNum * para2
    return restoreTime
end
--获得固定步数骰子数据
function SpringFestival2023Ctl:getDiceItems()
    local itemIds = self:getConfig():getDiceItemId()
	local itemData = {}
	local allNum = 0
	for i,itemId in ipairs(itemIds) do
		local data = {type = 0,itemId = itemId,num = getToolCount(itemId)}
		table.insert(itemData,data)
		allNum = allNum + data.num
	end
	return itemData,allNum
end

-- 获取是否可以领取每日奖励
function SpringFestival2023Ctl:getIsCanGetDailyReward()
    if self.data and self.data.dailyScore then
        local status = self.data.dailyRewardState == "1" and true or false -- 今天是否已经领取过
        if self.data.dailyScore >= self.data.dailyTargetScore and not status then
            return true
        end
    end
    return false
end

--当主题页有可用活动道具/BP界面有待领取的奖励时，入口处红点提示
function SpringFestival2023Ctl:getIconRedVisible()
    local  SpringFestival2023BPCtl = require("game.SpringFestival2023.SpringFestival2023BPCtl").getInstance()
    local _,allNum = self:getDiceItems()
    local dailyBox = self:getIsCanGetDailyReward()
    local isVisible = SpringFestival2023BPCtl:getRedVisible() or allNum > 0 or self.data.freeCount > 0 or dailyBox
    return isVisible
end
----主UI ICON----
function SpringFestival2023Ctl:checkIcon()
    if self:isOpen() then
       self:tryCreateIcon()
    end
end

function SpringFestival2023Ctl:isOpen( ... )
    if isCrossServerNow() then return end
    if not isFunOpenByKey("the_spring_festival_2024") then
        return
    end
    local actId = self:getConfig():getActId()
    return ActivityController.getInstance():isActivityOpenWithTime(actId)
   
end

function SpringFestival2023Ctl:getIconConfig()
   return { iconName = "game.SpringFestival2023.SpringFestival2023Icon", iconType = 6, order = 2 }
end
function SpringFestival2023Ctl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SpringFestival2023Ctl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function SpringFestival2023Ctl:showPopView()
    if not self:isOpen() then
       LuaController:flyHint("", "", getLang("52512583")) 
       return
    end
    if DynamicResourceController2:call("checkDynamicResource", "SpringFestival2023_face") == false then 
        LuaController:flyHint("", "", getLang("E100091")) 
        return
    end
    local actExtCCBName = self.config:getActExCCBName()
    local view = Drequire("game.SpringFestival2023.SpringFestival2023View"):create(actExtCCBName)
    PopupViewController:addPopupInView(view)
    LogController:postEventLog("BI_THEMEPAGE2023_OPEN",{actId = self:getConfig():getActId()})
end
function SpringFestival2023Ctl:showEventView()
    local view = Drequire("game.SpringFestival2023.SpringFestival2023EventView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function SpringFestival2023Ctl:showEvent2View()
    local view = Drequire("game.SpringFestival2023.SpringFestivalSkyEvent2View"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function SpringFestival2023Ctl:purge()
    _SpringFestival2023CtlInstance = nil
end

function SpringFestival2023Ctl:getBPScore()
    if self.data.score then
        return tonumber(self.data.score)
    end
    return score
end

function SpringFestival2023Ctl:checkBPScore(id)
    
end

function SpringFestival2023Ctl:checkActCanOpenByBPScore()
    gNotifierCenter:trigger("msg_BPScore_check")
end

return SpringFestival2023Ctl
