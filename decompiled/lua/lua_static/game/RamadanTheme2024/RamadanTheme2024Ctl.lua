--十周年斋月主题页
local LOCAL_RamadanTheme2024_GUIDE = "RamadanTheme2024_guide"--春节主题页是否播放过子活动引导
local LOCAL_RamadanTheme2024_DATE = "RamadanTheme2024_Date"--每日首次进入主题页时间
local LOCAL_RamadanTheme2024_SUB_DATE = "RamadanTheme2024_Sub_Date"--每日首次进入开启活动
local RamadanTheme2024Ctl = class("RamadanTheme2024Ctl")
local _RamadanTheme2024CtlInstance = nil
local RamadanTheme2024Config = Drequire("game.RamadanTheme2024.RamadanTheme2024Config")
function RamadanTheme2024Ctl.getInstance()
    if not _RamadanTheme2024CtlInstance then
        _RamadanTheme2024CtlInstance = RamadanTheme2024Ctl.new()
    end
    return _RamadanTheme2024CtlInstance
end
function RamadanTheme2024Ctl:ctor()
  
    self.data = {}
end
function RamadanTheme2024Ctl:getConfig()
    if not self.config then
        self.config = require("game.RamadanTheme2024.RamadanTheme2024Config"):create()
    end
    return  self.config
end

function RamadanTheme2024Ctl:reqUIData()
    local actId = self:getConfig():getActId()
    utils.requestServer( 'ramadan_festival_2024.getData', 
    {{"activityId",CCString:create(actId)}}, nil, function ( tbl )
        self:updateData(tbl)
       gNotifierCenter:trigger("msg_RamadanTheme2024_refresh")
    end ,nil) 
end
function RamadanTheme2024Ctl:getData()
    return  self.data
end
function RamadanTheme2024Ctl:updateData(tbl)
   -- dump(tbl,"RamadanTheme2024Ctl:updateData-----")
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
    local ret = self:getConfig():checkUseNewActCfg()
    if ret and tonumber(ret) == 1 then
        self:checkPassGridEvent(tbl)
    end
end

function RamadanTheme2024Ctl:checkPassGridEvent(tbl)
    local xmlData = luaXmlController:getGroupByKey("ramadan_theme2024_main_grid")
    local tab = {}
    for k,v in pairs(xmlData) do
        local key = "extraReward_"..v.gridId
        if tbl[key] then
            if tbl[key] and #tbl[key] > 0 then
                local tblKey = tbl[key]
                tab[v.gridId] = tbl[key]
                self.data.rewardPassArray = tab
            end
        end
    end
end

function RamadanTheme2024Ctl:reqDice(itemId)
    local actId = self:getConfig():getActId()
    local param = {{"count",CCInteger:create(1)},{"activityId",CCString:create(actId)}}
    if itemId then
        table.insert(param,{"itemId",CCString:create(itemId)})
    end
    local sendMsgID = 'spring_festival_2024.playDice'
    if self.config:checkUseNewActCfg() then
        sendMsgID = 'ramadan_festival_2024.playDice'
    end
    --utils.requestServer( 'spring_festival_2024.playDice', 
    utils.requestServer( sendMsgID, 
    param, nil, function ( tbl )
        if tbl.arrays then
            local data =  tbl.arrays[1]
            self:updateData(data)
        end
        if tbl.rewardArray then
            self.data.rewardArray = tbl.rewardArray
        end
       gNotifierCenter:trigger("msg_RamadanTheme2024_Dice")
    end ,nil) 
end 
--领奖
function RamadanTheme2024Ctl:reqEventReward(eventId)
    local actId = self:getConfig():getActId()
    local sendMsgID = 'spring_festival_2024.receiveTask'
    if self.config:checkUseNewActCfg() then
        sendMsgID = 'ramadan_festival_2024.receiveTask'
    end
    --utils.requestServer( 'spring_festival_2024.receiveTask', 
    utils.requestServer( sendMsgID, 
    {{"eventId",CCString:create(eventId)},{"activityId",CCString:create(actId)}}, nil, function ( tbl )
         self:updateData(tbl)
         if tbl.rewardArray then
            createTableFlyReward(tbl.rewardArray)
         end
         gNotifierCenter:trigger("msg_RamadanTheme2024_play_get_score")
         gNotifierCenter:trigger("msg_RamadanTheme2024_refresh")
    end ,nil) 
end 

--使用跳过道具
function RamadanTheme2024Ctl:reqEventUseSpecItem(eventId)
    local actId = self:getConfig():getActId()
    utils.requestServer( 'ramadan_festival_2024.itemComTask', 
    {{"eventId",CCString:create(eventId)},{"activityId",CCString:create(actId)}}, nil, function ( tbl )
        self:updateData(tbl)
         gNotifierCenter:trigger("msg_ramadanfestival2024_useSpecItem")
    end ,nil) 
end

--获得数据状态
function RamadanTheme2024Ctl:getConfigState(config)
    --0 未开始 1 进行中 2 已结束
    if not config then
        return -1
    end
	local now = getTimeStamp()
	local startTime = self:getTime(config.start)
	local endTime = config["end"] and self:getTime(config["end"])
  
	if now < startTime then
        --没开始
        return 0,startTime
    elseif now < endTime or endTime == nil then
        local ret = self:getConfig():checkUseNewActCfg()
        if ret and tonumber(ret) == 1 then
            local actId = config.activity_id
            if actId then
                if ActivityConditionSystem:getInstance():checkOpen("BPScore", actId) then
                    --1 进行中
                    return 1,endTime
                else
                    --没开始
                    return 0,startTime
                end
            else
                --1 进行中
                return 1,endTime
            end
        end
        --1 进行中
        return 1,endTime
    else
        --2 已结束
        return 2
    end
end
function RamadanTheme2024Ctl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end
function RamadanTheme2024Ctl:setLocalisPlayGuide(id,is)
    local key = LOCAL_RamadanTheme2024_GUIDE..PlayerInfoController:getUid()..id
    local value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value ~= is then
        cc.UserDefault:getInstance():setBoolForKey(key, is) 
    end
end
function RamadanTheme2024Ctl:getLocalisPlayGuide(id)
    if not id then 
        return true
    end 
    local key = LOCAL_RamadanTheme2024_GUIDE..PlayerInfoController:getUid()..id
    return cc.UserDefault:getInstance():getBoolForKey(key, false) 
end

--当天是否是首次进入主题页
function RamadanTheme2024Ctl:isDayFirstEnter()
    local key = LOCAL_RamadanTheme2024_DATE..PlayerInfoController:getUid()
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "")  
    if value ~= date then
        cc.UserDefault:getInstance():setStringForKey(key, date) 
        return true
    end
    return false
end
--记录当天首次进入子活动时间
function RamadanTheme2024Ctl:setLocalDayEnterSubActTime(actID)
    local key = LOCAL_RamadanTheme2024_SUB_DATE..PlayerInfoController:getUid()..actID
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "")  
    if value ~= date then
        cc.UserDefault:getInstance():setStringForKey(key, date) 
    end
end
--当天首次进入子活动
function RamadanTheme2024Ctl:getLocalIsDayEnterSubAct(actID)
    if not actID then
        return false
    end
    local key = LOCAL_RamadanTheme2024_SUB_DATE..PlayerInfoController:getUid()..actID
    local date = os.date("!%Y-%m-%d",getWorldTime())
    local value = cc.UserDefault:getInstance():getStringForKey(key, "") 
    return date ~= value
end
function RamadanTheme2024Ctl:getRestoreTime()
    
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
function RamadanTheme2024Ctl:getDiceItems()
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
--当主题页有可用活动道具/BP界面有待领取的奖励时，入口处红点提示
function RamadanTheme2024Ctl:getIconRedVisible()
    local  RamadanTheme2024BPCtl = require("game.RamadanTheme2024.RamadanTheme2024BPCtl").getInstance()
    local _,allNum = self:getDiceItems()
    local a= RamadanTheme2024BPCtl:getRedVisible() 
    local isVisible = RamadanTheme2024BPCtl:getRedVisible() or allNum > 0 or self.data.freeCount > 0
    return isVisible
end
----主UI ICON----
function RamadanTheme2024Ctl:checkIcon()
    if self:isOpen() then
       self:tryCreateIcon()
    end
end

function RamadanTheme2024Ctl:isOpen( ... )
    if isCrossServerNow() then return end
    if not CCCommonUtilsForLua:isFunOpenByKey("the_ramadan_main_festival") then 
        return 
    end
    local actId = self:getConfig():getActId()
    return ActivityController.getInstance():isActivityOpenWithTime(actId)
end

function RamadanTheme2024Ctl:getIconConfig()
   return { iconName = "game.RamadanTheme2024.RamadanTheme2024Icon", iconType = 6, order = 2 }
end
function RamadanTheme2024Ctl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function RamadanTheme2024Ctl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----

function RamadanTheme2024Ctl:showPopView()
    if not self:isOpen() then
       LuaController:flyHint("", "", getLang("52512583")) 
       return
    end
    if DynamicResourceController2:call("checkDynamicResource", "RamadanTheme2024_face") == false then 
        LuaController:flyHint("", "", getLang("E100091")) 
        return
    end
    local actExtCCBName = self.config:getActExCCBName()
    -- if actExtCCBName == "Anniversary10View" and DynamicResourceController2:call("checkDynamicResource", "Anni10Years_face") == false then 
    --     LuaController:flyHint("", "", getLang("E100091")) 
    --     return
    -- end
    local view = Drequire("game.RamadanTheme2024.RamadanTheme2024View"):create(actExtCCBName)
    PopupViewController:addPopupInView(view)
    local actId = self:getConfig():getActId()
    LogController:postEventLog("BI_THEMEPAGE2023_OPEN",{actId = actId, uid = PlayerInfoController:getUid(), time=getTimeStamp()})
end
function RamadanTheme2024Ctl:showEventView()
    local view = Drequire("game.RamadanTheme2024.RamadanTheme2024EventView"):create()
	if view then
		PopupViewController:addPopupView(view)
	end
end

function RamadanTheme2024Ctl:showEvent2View(data)
    local view = Drequire("game.SpringFestival2023.SpringFestivalSkyEvent2View"):create(data)
	if view then
		PopupViewController:addPopupView(view)
	end
end

function RamadanTheme2024Ctl:purge()
    _RamadanTheme2024CtlInstance = nil
end

return RamadanTheme2024Ctl
