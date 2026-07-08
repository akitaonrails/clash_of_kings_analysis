--每日登录有礼界面
local superClass = require("game.controller.KpiActMgr")
local LoginGiftActCtr = class("LoginGiftActCtr",superClass)

local _instance = nil
function LoginGiftActCtr.getInstance()
    if _instance == nil then
        _instance = LoginGiftActCtr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function LoginGiftActCtr:reset(  )
    superClass.reset(self)
end
function LoginGiftActCtr:ctor()
    superClass.ctor(self,"57672"," 57672_face","new_server_daily_login")
end
-- 请求打开界面数据
function LoginGiftActCtr:reqData()
    utils.requestServer('new_server_daily_login.data', {}, nil, function ( tbl )
         self:parseData(tbl)
    end )
end
function LoginGiftActCtr:parseData(tbl)
   -- dump(tbl,"LoginGiftActCtr:parseData------",10)
    if tbl.buyExchnageId then
        self.giftId =  tbl.buyExchnageId
    end
    if tbl.buyTime then
        self.buyTime = tonumber(tbl.buyTime)/1000
    end
    if  tbl.dataObjs then
        self.daysData = {}
        for k,v in pairs(tbl.dataObjs) do
            self.daysData[tonumber(k)] = v
        end
    end
    self:postRedCount()
    CCSafeNotificationCenter:postNotification("LoginGiftAct_refresh")
end
function LoginGiftActCtr:reqRewardData(day)
    utils.requestServer('new_server_daily_login.receive', {{"receiveId",CCString:create(day)}}, nil, function ( tbl )
         if not table.isNilOrEmpty(tbl.rewards) then
            createTableFlyReward(tbl.rewards)
         end
         if self.daysData[day] then
            self.daysData[day].isReceive = "1"
         end
         self:postRedCount()
         CCSafeNotificationCenter:postNotification("LoginGiftAct_refresh")
    end )
end
--------------------------------------------------------
--活动是否开启
function LoginGiftActCtr:isOpen()
    if isCrossServerNow() then return false end
    if  not CCCommonUtilsForLua:isFunOpenByKey("new_server_daily_login_open") then return false end
    local obj = ActivityController:call("getActObj", self.m_actId)
    if obj then
        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        self.startTime = sT
        self.endTime = eT
        local nowtime = getWorldTime()
        if nowtime >= sT  and nowtime < eT then
           return true
        end
    end
    return false
end

function LoginGiftActCtr:showPopView(  )
    if self:isOpen() then
        local view =Drequire("game.activity.LoginGiftAct.LoginGiftActView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end
end
--是否已经购买
function LoginGiftActCtr:isBuy()
    return self.buyTime and self.buyTime > 0
end
--是否能领奖
function LoginGiftActCtr:isCanReward(v)
     return  v.isReceive == "0" and self:getCDEndTime(v.day)and self:getCDEndTime(v.day) <= getTimeStamp()
end
--领奖倒计时
function LoginGiftActCtr:getCDEndTime(day)
    day = tonumber(day)
    if day < 0 or day > 3 then 
        return 
    end
    if not self.buyTime or  self.buyTime == 0 then
        return 
    end
    if not self.CDEndTime then
        self.CDEndTime = {}
    end
    if self.CDEndTime[day] then
        return self.CDEndTime[day]
    end
    --获得当天零点时间
    local time = os.date("!*t",self.buyTime) 
	time.hour = 0
	time.min = 0
	time.sec = 0
    local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
     --os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
    local todayTime = os.time(time) + zone
    self.CDEndTime[day] = todayTime + (day-1)*3600*24
    return  self.CDEndTime[day]
end
--小红点计算
function LoginGiftActCtr:getRedDotCount(  )
    if not self:isOpen() then
        return 0
    end
    if not self.daysData and not self.isRequest then
        self.isRequest = true
        self:reqData()
    end
    local count = 0
    if not table.isNilOrEmpty(self.daysData) then
        for i,v in ipairs(self.daysData) do
            if self:isCanReward(v) then
                count = count + 1
            end
        end
    end
    return count
end


function LoginGiftActCtr:postRedCount()
    local ctlType = self:getActControlType()
    local count = self:getRedDotCount()
    if count > 0 then
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    else
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
    end
end

return LoginGiftActCtr
